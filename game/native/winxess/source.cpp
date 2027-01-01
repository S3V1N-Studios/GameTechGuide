// Offscreen Vulkan input pass for XeSS-SR. Each tram.bin record contains
// two float32 projection offsets, RGBA16F linear color, RG16F motion from
// current to previous, and conventional R32F device depth. Rows are tight.
// The Windows SDK consumes every tick. a.rgba only contains displayed frames.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <vulkan/vulkan.h>

namespace {
namespace fs = std::filesystem;
constexpr int W = 576, H = 288, warmup = 120, frames = 24;
constexpr int ticks = warmup + 5 * (frames - 1) + 1;
constexpr size_t displayBytes = W * H * 4;

struct State {
  float jitter[2];
  int width, height, tick, save, enlarge;
};
static_assert(sizeof(State) == 28 && sizeof(float) == 4);
static_assert(__BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__);

void require(bool valid, const std::string &message) {
  if (!valid)
    throw std::runtime_error(message);
}
void check(VkResult status, const char *fn) {
  if (status != VK_SUCCESS)
    throw std::runtime_error(std::string(fn) + " returned Vulkan result " +
                             std::to_string(status));
}
#define VK_OK(call) check((call), #call)

struct Buffer {
  VkBuffer buffer{};
  VkDeviceMemory memory{};
};

struct Renderer {
  VkInstance instance{};
  VkPhysicalDevice adapter{};
  VkDevice device{};
  VkQueue queue{};
  VkCommandPool pool{};
  VkCommandBuffer cmd{};
  VkDescriptorSetLayout setLayout{};
  VkDescriptorPool descriptors{};
  VkDescriptorSet set{};
  VkPipelineLayout layout{};
  VkPipeline pipeline{};
  Buffer local, copy;
  void *mapping{};

  Renderer() = default;
  Renderer(const Renderer &) = delete;
  Renderer &operator=(const Renderer &) = delete;
  ~Renderer() {
    if (device) {
      vkDestroyCommandPool(device, pool, nullptr);
      vkDestroyPipeline(device, pipeline, nullptr);
      vkDestroyPipelineLayout(device, layout, nullptr);
      vkDestroyDescriptorPool(device, descriptors, nullptr);
      vkDestroyDescriptorSetLayout(device, setLayout, nullptr);
      if (mapping)
        vkUnmapMemory(device, copy.memory);
      for (auto &b : {copy, local}) {
        vkDestroyBuffer(device, b.buffer, nullptr);
        vkFreeMemory(device, b.memory, nullptr);
      }
      vkDestroyDevice(device, nullptr);
    }
    if (instance)
      vkDestroyInstance(instance, nullptr);
  }

  void start() {
    VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
    app.pApplicationName = "Beacon Run XeSS input";
    app.apiVersion = VK_API_VERSION_1_2;
    VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
    ci.pApplicationInfo = &app;
    VK_OK(vkCreateInstance(&ci, nullptr, &instance));
    uint32_t count = 0;
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, nullptr));
    std::vector<VkPhysicalDevice> cards(count);
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, cards.data()));
    uint32_t family = 0;
    for (auto card : cards) {
      VkPhysicalDeviceProperties props{};
      vkGetPhysicalDeviceProperties(card, &props);
      if (props.apiVersion < VK_API_VERSION_1_2 ||
          (props.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
           props.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU))
        continue;
      vkGetPhysicalDeviceQueueFamilyProperties(card, &count, nullptr);
      std::vector<VkQueueFamilyProperties> families(count);
      vkGetPhysicalDeviceQueueFamilyProperties(card, &count, families.data());
      for (uint32_t i = 0; i < count; ++i) {
        if (!(families[i].queueFlags & VK_QUEUE_COMPUTE_BIT))
          continue;
        adapter = card;
        family = i;
        std::cout << "Tram input GPU " << props.deviceName << '\n';
        break;
      }
      if (adapter)
        break;
    }
    require(adapter,
            "A physical Vulkan 1.2 GPU with compute support is required");
    float priority = 1.f;
    VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
    qi.queueFamilyIndex = family;
    qi.queueCount = 1;
    qi.pQueuePriorities = &priority;
    VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
    di.pQueueCreateInfos = &qi;
    di.queueCreateInfoCount = 1;
    VK_OK(vkCreateDevice(adapter, &di, nullptr, &device));
    vkGetDeviceQueue(device, family, 0, &queue);
    VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pi.queueFamilyIndex = family;
    pi.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    VK_OK(vkCreateCommandPool(device, &pi, nullptr, &pool));
    VkCommandBufferAllocateInfo ai{
        VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
    ai.commandPool = pool;
    ai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    ai.commandBufferCount = 1;
    VK_OK(vkAllocateCommandBuffers(device, &ai, &cmd));
  }

  void buffer(Buffer &b, size_t bytes, VkBufferUsageFlags usage,
              VkMemoryPropertyFlags flags) {
    VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
    bi.size = bytes;
    bi.usage = usage;
    VK_OK(vkCreateBuffer(device, &bi, nullptr, &b.buffer));
    VkMemoryRequirements req;
    vkGetBufferMemoryRequirements(device, b.buffer, &req);
    VkPhysicalDeviceMemoryProperties heaps;
    vkGetPhysicalDeviceMemoryProperties(adapter, &heaps);
    for (uint32_t i = 0; i < heaps.memoryTypeCount; ++i) {
      if (!(req.memoryTypeBits & (1u << i)) ||
          (heaps.memoryTypes[i].propertyFlags & flags) != flags)
        continue;
      VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
      info.memoryTypeIndex = i;
      info.allocationSize = req.size;
      VK_OK(vkAllocateMemory(device, &info, nullptr, &b.memory));
      VK_OK(vkBindBufferMemory(device, b.buffer, b.memory, 0));
      return;
    }
    throw std::runtime_error("No suitable Vulkan memory for source images");
  }

  void initialize(size_t count) {
    start();
    // 16 bytes of input planes plus 8 bytes of centered samples per input
    // pixel.
    buffer(local, count * 24 + displayBytes,
           VK_BUFFER_USAGE_STORAGE_BUFFER_BIT |
               VK_BUFFER_USAGE_TRANSFER_SRC_BIT,
           VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    buffer(copy, count * 16 + displayBytes, VK_BUFFER_USAGE_TRANSFER_DST_BIT,
           VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
               VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    VK_OK(vkMapMemory(device, copy.memory, 0, VK_WHOLE_SIZE, 0, &mapping));
    constexpr auto type = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
    VkDescriptorSetLayoutBinding binding{0, type, 1,
                                         VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
    VkDescriptorSetLayoutCreateInfo si{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
    si.bindingCount = 1;
    si.pBindings = &binding;
    VK_OK(vkCreateDescriptorSetLayout(device, &si, nullptr, &setLayout));
    VkDescriptorPoolSize size{type, 1};
    VkDescriptorPoolCreateInfo pi{
        VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    pi.maxSets = pi.poolSizeCount = 1;
    pi.pPoolSizes = &size;
    VK_OK(vkCreateDescriptorPool(device, &pi, nullptr, &descriptors));
    VkDescriptorSetAllocateInfo ai{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
    ai.descriptorPool = descriptors;
    ai.descriptorSetCount = 1;
    ai.pSetLayouts = &setLayout;
    VK_OK(vkAllocateDescriptorSets(device, &ai, &set));
    VkDescriptorBufferInfo info{local.buffer, 0, VK_WHOLE_SIZE};
    VkWriteDescriptorSet write{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
    write.descriptorType = type;
    write.dstSet = set;
    write.descriptorCount = 1;
    write.pBufferInfo = &info;
    vkUpdateDescriptorSets(device, 1, &write, 0, nullptr);
    VkPushConstantRange range{VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(State)};
    VkPipelineLayoutCreateInfo li{
        VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
    li.setLayoutCount = 1;
    li.pSetLayouts = &setLayout;
    li.pushConstantRangeCount = 1;
    li.pPushConstantRanges = &range;
    VK_OK(vkCreatePipelineLayout(device, &li, nullptr, &layout));

    std::ifstream file("source.comp.spv", std::ios::binary | std::ios::ate);
    auto bytes = file.tellg();
    require(bytes > 0 && bytes % 4 == 0,
            "Missing or malformed source.comp.spv");
    std::vector<uint32_t> words(bytes / 4);
    file.seekg(0);
    require(bool(file.read(reinterpret_cast<char *>(words.data()), bytes)),
            "Truncated source.comp.spv");
    VkShaderModuleCreateInfo mi{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
    mi.pCode = words.data();
    mi.codeSize = bytes;
    VkShaderModule module{};
    VK_OK(vkCreateShaderModule(device, &mi, nullptr, &module));
    VkComputePipelineCreateInfo comp{
        VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
    comp.layout = layout;
    comp.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    comp.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
    comp.stage.module = module;
    comp.stage.pName = "main";
    auto result = vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &comp,
                                           nullptr, &pipeline);
    vkDestroyShaderModule(device, module, nullptr);
    VK_OK(result);
  }

  void barrier(VkPipelineStageFlags from, VkAccessFlags src,
               VkPipelineStageFlags to, VkAccessFlags dst) {
    VkMemoryBarrier memory{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
    memory.srcAccessMask = src;
    memory.dstAccessMask = dst;
    vkCmdPipelineBarrier(cmd, from, to, 0, 1, &memory, 0, nullptr, 0, nullptr);
  }

  const uint32_t *draw(State state) {
    VK_OK(vkResetCommandBuffer(cmd, 0));
    VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
    begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    VK_OK(vkBeginCommandBuffer(cmd, &begin));
    vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
    vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, layout, 0, 1,
                            &set, 0, nullptr);
    auto dispatch = [&](int w, int h) {
      vkCmdPushConstants(cmd, layout, VK_SHADER_STAGE_COMPUTE_BIT, 0,
                         sizeof(state), &state);
      vkCmdDispatch(cmd, (w + 7) / 8, (h + 7) / 8, 1);
    };
    dispatch(state.width, state.height);
    if (state.save) {
      barrier(VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_ACCESS_SHADER_WRITE_BIT,
              VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_ACCESS_SHADER_READ_BIT);
      state.enlarge = 1;
      dispatch(W, H);
    }
    barrier(VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_ACCESS_SHADER_WRITE_BIT,
            VK_PIPELINE_STAGE_TRANSFER_BIT, VK_ACCESS_TRANSFER_READ_BIT);
    VkDeviceSize n = state.width * state.height;
    VkBufferCopy regions[] = {{0, 0, 16 * n}, {24 * n, 16 * n, displayBytes}};
    vkCmdCopyBuffer(cmd, local.buffer, copy.buffer, state.save ? 2 : 1,
                    regions);
    barrier(VK_PIPELINE_STAGE_TRANSFER_BIT, VK_ACCESS_TRANSFER_WRITE_BIT,
            VK_PIPELINE_STAGE_HOST_BIT, VK_ACCESS_HOST_READ_BIT);
    VK_OK(vkEndCommandBuffer(cmd));
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
    submit.commandBufferCount = 1;
    submit.pCommandBuffers = &cmd;
    VK_OK(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
    VK_OK(vkQueueWaitIdle(queue));
    return static_cast<const uint32_t *>(mapping);
  }
};

float halton(int i, int base) {
  float f = 1, value = 0;
  while (i) {
    f /= base;
    value += f * (i % base);
    i /= base;
  }
  return value - .5f;
}

// Verify the sign's horizontal motion against its known path, the background's
// zero motion, and the depth ordering. Decode half precision only for this
// test.
float halfValue(uint16_t bits) {
  int exponent = (bits >> 10) & 31;
  int mantissa = bits & 1023;
  float v = exponent ? std::ldexp(float(1024 + mantissa), exponent - 25)
                     : std::ldexp(float(mantissa), -24);
  return bits & 0x8000 ? -v : v;
}

void verify(const uint32_t *data, State state) {
  const int count = state.width * state.height;
  const auto *motion = data + 2 * count;
  const auto *depth = motion + count;
  const int sign =
      (128 * state.height / H) * state.width + 284 * state.width / W;
  auto position = [&](int tick) {
    return 13. * std::sin((tick / 5. + .25) * 6.283185307179586 / 24.);
  };
  double expected =
      (position(state.tick - 1) - position(state.tick)) * state.width / W;
  require(std::abs(halfValue(motion[sign]) - expected) < .001 && motion[0] == 0,
          "Incorrect motion direction, scale or camera offset");
  require(depth[sign] < depth[0], "Sign must lie in front of the sky");
  // Binary16 1.0 = 0x3c00, 2.0 = 0x4000. The scene must contain highlights.
  bool aboveWhite = false;
  for (int i = 0; i < count; ++i) {
    const auto rg = data[2 * i], ba = data[2 * i + 1];
    aboveWhite |= (rg & 0xffff) > 0x3c00 || (rg >> 16) > 0x3c00 || (ba & 0xffff) > 0x3c00;
    if ((rg & 0xffff) > 0x4000 || (rg >> 16) > 0x4000 ||
        (ba & 0xffff) > 0x4000 || (ba >> 16) != 0x3c00 ||
        (motion[i] & 0xffff0000u) || !(depth[i] > 0 && depth[i] < 0x3f800000u))
      throw std::runtime_error("Invalid source color, velocity or depth");
  }
  require(aboveWhite, "Missing linear scene highlights");
  if (state.save) {
    const auto *rgba = depth + count;
    for (int i = 0; i < W * H; ++i)
      if ((rgba[i] >> 24) != 255)
        throw std::runtime_error("Incomplete bilinear frame");
  }
}
} // namespace

int main(int argc, char **argv) try {
  require((argc == 3 || argc == 5) && std::string(argv[2]) == "217",
          "Expected source OUTPUT_DIRECTORY 217 [width height]");
  const fs::path out = argv[1];
  int w = argc == 5 ? std::stoi(argv[3]) : W / 2,
      h = argc == 5 ? std::stoi(argv[4]) : H / 2;
  require(w >= W / 4 && h >= H / 4 && w <= W && h <= H,
          "Unexpected source dimensions");
  size_t count = w * h;
  Renderer renderer;
  renderer.initialize(count);
  std::ofstream inputs(out / "tram.bin", std::ios::binary),
      baseline(out / "a.rgba", std::ios::binary);
  inputs.exceptions(std::ios::failbit | std::ios::badbit);
  baseline.exceptions(std::ios::failbit | std::ios::badbit);
  int saved = 0;
  for (int tick = 0; tick < ticks; ++tick) {
    int phase = tick % 32 + 1;
    State state{{halton(phase, 2), halton(phase, 3)},       w, h, tick,
                tick >= warmup && (tick - warmup) % 5 == 0, 0};
    const auto *data = renderer.draw(state);
    verify(data, state);
    inputs.write(reinterpret_cast<const char *>(state.jitter),
                 sizeof(state.jitter));
    inputs.write(reinterpret_cast<const char *>(data), 16 * count);
    if (state.save) {
      baseline.write(reinterpret_cast<const char *>(data + 4 * count),
                     displayBytes);
      ++saved;
    }
  }
  inputs.close();
  baseline.close();
  require(saved == frames &&
              fs::file_size(out / "tram.bin") == ticks * (8 + 16 * count) &&
              fs::file_size(out / "a.rgba") == frames * displayBytes,
          "Incomplete XeSS source stream");
  std::cout << ticks << " verified " << w << 'x' << h
            << " Vulkan input frames at 60 Hz, " << saved
            << " bilinear frames at " << W << 'x' << H << " after " << warmup
            << " warmup ticks\n";
  return 0;
} catch (const std::exception &e) {
  std::cerr << e.what() << '\n';
  return 1;
}
