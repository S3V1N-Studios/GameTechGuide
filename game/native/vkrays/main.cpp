// One offscreen Vulkan dispatch produces both panels and the verification
// counters. Requires Vulkan 1.2, KHR_acceleration_structure and KHR_ray_query.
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

constexpr uint32_t width = 576, height = 280;
namespace fs = std::filesystem;

void check(VkResult r, const char *call) {
  if (r != VK_SUCCESS)
    throw std::runtime_error(std::string(call) + " failed with " +
                             std::to_string(r));
}
#define VK_OK(call) check((call), #call)

struct Vertex {
  float x, y, z, rgb;
};
std::vector<Vertex> vertices;
void band(float x, float y, float z, float bottom, float top, float h,
          int color, int sides = 8) {
  auto point = [&](int i, float r, float elev) {
    float a = 6.2831853f * (i + .5f) / sides;
    return Vertex{x + r * std::cos(a), y + elev, z + r * std::sin(a),
                  float(color)};
  };
  for (int k = 0; k < sides; ++k) {
    auto a = point(k, bottom, 0), b = point(k + 1, bottom, 0);
    auto c = point(k + 1, top, h), d = point(k, top, h);
    vertices.insert(vertices.end(), {a, b, c});
    if (top > 0)
      vertices.insert(vertices.end(), {a, c, d, d, c, point(k, 0, h)});
  }
}
void scene(bool mirror) {
  if (!mirror)
    band(0, -.3f, 0, 16, 16, .3f, 0xffda91, 4);
  band(0, 0, 0, 6, 5.5f, .43f, 0x45718a, 9);
  band(0, .43f, 0, 5.53f, 5.53f, .19f, 0x8bdd93, 9);
  // Cream and vermilion lighthouse. All secondary hits refer to this geometry.
  for (int i = 0; i < 4; ++i)
    band(-1, .62f + .71f * i, 1, .87f - .06f * i, .81f - .06f * i, .71f,
         i % 2 ? 0xff5132 : 0xfffbea);
  band(-1, 3.46f, 1, .82f, .82f, .15f, 0x153e53);
  band(-1, 3.61f, 1, .56f, .56f, .45f, 0xffdf5b);
  band(-1, 4.06f, 1, .88f, 0, .62f, 0xe33d28);
  for (float x : {-4.3f, -3.2f, 1.1f, 2.3f, 3.6f}) {
    float z = 1.8f * std::sin(x * 2.f), h = 1.3f + .55f * std::cos(3 * x);
    band(x, .62f, z, .16f, .16f, .87f, 0x904827, 5);
    band(x, 1.1f, z, .8f, 0, h, 0x087968, 6);
    band(x, 1.1f + h * .4f, z, .64f, 0, h * .9f, 0x179c79, 6);
  }
  for (float x : {1.5f, 2.6f}) {
    band(x, .62f, 3.1f, .61f, .61f, .76f, 0xe0872e, 4);
    band(x, 1.38f, 3.1f, .63f, .63f, .12f, 0xffc658, 4);
  }
}
struct Buffer {
  VkBuffer handle;
  VkDeviceMemory memory;
  VkDeviceAddress address;
  void *host;
};
struct Lab {
  VkInstance instance{};
  VkDevice device{};
  VkPhysicalDevice gpu{};
  VkPhysicalDeviceMemoryProperties memory{};
  VkQueue queue{};
  VkCommandPool pool{};
  VkCommandBuffer cmd{};
  VkDescriptorSetLayout layout{};
  VkDescriptorPool descriptors{};
  VkPipelineLayout pipelineLayout{};
  VkPipeline pipeline{};
  VkShaderModule shader{};
  PFN_vkCreateAccelerationStructureKHR createAS{};
  PFN_vkDestroyAccelerationStructureKHR destroyAS{};
  PFN_vkGetAccelerationStructureDeviceAddressKHR asAddress{};
  PFN_vkGetAccelerationStructureBuildSizesKHR sizes{};
  PFN_vkCmdBuildAccelerationStructuresKHR build{};
  std::vector<Buffer> buffers;
  std::vector<VkAccelerationStructureKHR> structures;
  uint32_t alignment{};

  void start() {
    VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
    app.apiVersion = VK_API_VERSION_1_2;
    VkInstanceCreateInfo init{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
    init.pApplicationInfo = &app;
    VK_OK(vkCreateInstance(&init, nullptr, &instance));
    uint32_t count = 0;
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, nullptr));
    std::vector<VkPhysicalDevice> candidates(count);
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, candidates.data()));
    uint32_t family = 0;
    VkPhysicalDeviceBufferDeviceAddressFeatures addr{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_BUFFER_DEVICE_ADDRESS_FEATURES};
    VkPhysicalDeviceAccelerationStructureFeaturesKHR accel{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_FEATURES_KHR,
        &addr};
    VkPhysicalDeviceRayQueryFeaturesKHR query{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_QUERY_FEATURES_KHR, &accel};
    for (auto dev : candidates) {
      VkPhysicalDeviceAccelerationStructurePropertiesKHR props{
          VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_PROPERTIES_KHR};
      VkPhysicalDeviceProperties2 info{
          VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &props};
      vkGetPhysicalDeviceProperties2(dev, &info);
      if (info.properties.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
          info.properties.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)
        continue;
      VkPhysicalDeviceFeatures2 features{
          VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2, &query};
      vkGetPhysicalDeviceFeatures2(dev, &features);
      if (!query.rayQuery || !accel.accelerationStructure ||
          !addr.bufferDeviceAddress)
        continue;
      vkGetPhysicalDeviceQueueFamilyProperties(dev, &count, nullptr);
      std::vector<VkQueueFamilyProperties> families(count);
      vkGetPhysicalDeviceQueueFamilyProperties(dev, &count, families.data());
      for (uint32_t i = 0; i < count; i++)
        if (families[i].queueFlags & VK_QUEUE_COMPUTE_BIT) {
          family = i;
          gpu = dev;
          break;
        }
      if (gpu) {
        alignment = props.minAccelerationStructureScratchOffsetAlignment;
        std::cout << "Vulkan ray queries on " << info.properties.deviceName
                  << "\n";
        break;
      }
    }
    if (!gpu || !alignment)
      throw std::runtime_error("Physical Vulkan ray query device required");
    vkGetPhysicalDeviceMemoryProperties(gpu, &memory);
    const char *extensions[] = {"VK_KHR_acceleration_structure",
                                "VK_KHR_ray_query",
                                "VK_KHR_deferred_host_operations"};
    float priority = .5f;
    VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
    q.queueFamilyIndex = family;
    q.queueCount = 1;
    q.pQueuePriorities = &priority;
    VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO, &query};
    di.queueCreateInfoCount = 1;
    di.pQueueCreateInfos = &q;
    di.enabledExtensionCount = 3;
    di.ppEnabledExtensionNames = extensions;
    VK_OK(vkCreateDevice(gpu, &di, nullptr, &device));
    vkGetDeviceQueue(device, family, 0, &queue);
#define LOAD(var, fn)                                                          \
  var = reinterpret_cast<PFN_##fn>(vkGetDeviceProcAddr(device, #fn));          \
  if (!var)                                                                    \
  throw std::runtime_error(#fn " unavailable")
    LOAD(createAS, vkCreateAccelerationStructureKHR);
    LOAD(destroyAS, vkDestroyAccelerationStructureKHR);
    LOAD(asAddress, vkGetAccelerationStructureDeviceAddressKHR);
    LOAD(sizes, vkGetAccelerationStructureBuildSizesKHR);
    LOAD(build, vkCmdBuildAccelerationStructuresKHR);
#undef LOAD
    VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pi.queueFamilyIndex = family;
    VK_OK(vkCreateCommandPool(device, &pi, nullptr, &pool));
    VkCommandBufferAllocateInfo ai{
        VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
    ai.commandPool = pool;
    ai.commandBufferCount = 1;
    VK_OK(vkAllocateCommandBuffers(device, &ai, &cmd));
    VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
    VK_OK(vkBeginCommandBuffer(cmd, &begin));
  }
  Buffer allocate(VkDeviceSize size, VkBufferUsageFlags usage,
                  bool host = false) {
    auto &b = buffers.emplace_back();
    VkBufferCreateInfo ci{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
    ci.size = size;
    ci.usage = usage | VK_BUFFER_USAGE_SHADER_DEVICE_ADDRESS_BIT;
    VK_OK(vkCreateBuffer(device, &ci, nullptr, &b.handle));
    VkMemoryRequirements req;
    vkGetBufferMemoryRequirements(device, b.handle, &req);
    VkMemoryAllocateFlagsInfo flags{
        VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_FLAGS_INFO};
    flags.flags = VK_MEMORY_ALLOCATE_DEVICE_ADDRESS_BIT;
    VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, &flags};
    info.allocationSize = req.size;
    VkMemoryPropertyFlags want = host ? VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
                                            VK_MEMORY_PROPERTY_HOST_COHERENT_BIT
                                      : VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
    uint32_t type = 0;
    for (; type < memory.memoryTypeCount; type++)
      if ((req.memoryTypeBits & (1u << type)) &&
          (memory.memoryTypes[type].propertyFlags & want) == want)
        break;
    if (type == memory.memoryTypeCount)
      throw std::runtime_error("No compatible memory type");
    info.memoryTypeIndex = type;
    VK_OK(vkAllocateMemory(device, &info, nullptr, &b.memory));
    VK_OK(vkBindBufferMemory(device, b.handle, b.memory, 0));
    VkBufferDeviceAddressInfo bi{VK_STRUCTURE_TYPE_BUFFER_DEVICE_ADDRESS_INFO};
    bi.buffer = b.handle;
    b.address = vkGetBufferDeviceAddress(device, &bi);
    if (host)
      VK_OK(vkMapMemory(device, b.memory, 0, size, 0, &b.host));
    return b;
  }
  VkAccelerationStructureKHR
  hierarchy(VkAccelerationStructureGeometryKHR geometry, uint32_t count) {
    VkAccelerationStructureBuildGeometryInfoKHR info{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_GEOMETRY_INFO_KHR};
    info.type = geometry.geometryType == VK_GEOMETRY_TYPE_TRIANGLES_KHR
                    ? VK_ACCELERATION_STRUCTURE_TYPE_BOTTOM_LEVEL_KHR
                    : VK_ACCELERATION_STRUCTURE_TYPE_TOP_LEVEL_KHR;
    info.mode = VK_BUILD_ACCELERATION_STRUCTURE_MODE_BUILD_KHR;
    info.geometryCount = 1;
    info.pGeometries = &geometry;
    VkAccelerationStructureBuildSizesInfoKHR result{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_BUILD_SIZES_INFO_KHR};
    sizes(device, VK_ACCELERATION_STRUCTURE_BUILD_TYPE_DEVICE_KHR, &info,
          &count, &result);
    VkAccelerationStructureCreateInfoKHR ci{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_CREATE_INFO_KHR};
    ci.type = info.type;
    ci.size = result.accelerationStructureSize;
    ci.buffer = allocate(ci.size,
                         VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_STORAGE_BIT_KHR)
                    .handle;
    VK_OK(createAS(device, &ci, nullptr, &info.dstAccelerationStructure));
    structures.push_back(info.dstAccelerationStructure);
    auto tmp = allocate(result.buildScratchSize + alignment,
                        VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
    info.scratchData.deviceAddress =
        (tmp.address + alignment - 1) & ~(VkDeviceAddress(alignment) - 1);
    VkAccelerationStructureBuildRangeInfoKHR range{count, 0, 0, 0};
    auto ranges = &range;
    build(cmd, 1, &info, &ranges);
    VkMemoryBarrier barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
    barrier.srcAccessMask = VK_ACCESS_ACCELERATION_STRUCTURE_WRITE_BIT_KHR;
    barrier.dstAccessMask = VK_ACCESS_ACCELERATION_STRUCTURE_READ_BIT_KHR;
    vkCmdPipelineBarrier(
        cmd, VK_PIPELINE_STAGE_ACCELERATION_STRUCTURE_BUILD_BIT_KHR,
        VK_PIPELINE_STAGE_ACCELERATION_STRUCTURE_BUILD_BIT_KHR |
            VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,
        0, 1, &barrier, 0, nullptr, 0, nullptr);
    return info.dstAccelerationStructure;
  }
  void render(const fs::path &dest, unsigned example) {
    constexpr auto input =
        VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_BUILD_INPUT_READ_ONLY_BIT_KHR;
    constexpr auto storage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
    uint32_t triangles = vertices.size() / 3;
    auto mesh =
        allocate(vertices.size() * sizeof(Vertex), input | storage, true);
    memcpy(mesh.host, vertices.data(), vertices.size() * sizeof(Vertex));
    VkAccelerationStructureGeometryKHR g{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR};
    g.geometryType = VK_GEOMETRY_TYPE_TRIANGLES_KHR;
    g.flags = VK_GEOMETRY_OPAQUE_BIT_KHR;
    auto &t = g.geometry.triangles;
    t.sType =
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_TRIANGLES_DATA_KHR;
    t.vertexFormat = VK_FORMAT_R32G32B32_SFLOAT;
    t.vertexData.deviceAddress = mesh.address;
    t.vertexStride = sizeof(Vertex);
    t.maxVertex = vertices.size() - 1;
    t.indexType = VK_INDEX_TYPE_NONE_KHR;
    VkAccelerationStructureDeviceAddressInfoKHR address{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_DEVICE_ADDRESS_INFO_KHR};
    address.accelerationStructure = hierarchy(g, triangles);
    VkAccelerationStructureInstanceKHR copy{};
    for (int i = 0; i < 3; ++i)
      copy.transform.matrix[i][i] = 1;
    copy.mask = 255;
    copy.accelerationStructureReference = asAddress(device, &address);
    if (!copy.accelerationStructureReference)
      throw std::runtime_error("Null BLAS address");
    auto inst = allocate(sizeof(copy), input, true);
    memcpy(inst.host, &copy, sizeof(copy));
    VkAccelerationStructureGeometryKHR top{
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_KHR};
    top.geometryType = VK_GEOMETRY_TYPE_INSTANCES_KHR;
    top.geometry.instances.sType =
        VK_STRUCTURE_TYPE_ACCELERATION_STRUCTURE_GEOMETRY_INSTANCES_DATA_KHR;
    top.geometry.instances.data.deviceAddress = inst.address;
    auto coast = hierarchy(top, 1);

    constexpr uint32_t bytes = width * height * 4;
    auto pair = allocate(2 * bytes, storage, true);
    auto tally = allocate(3 * sizeof(uint32_t), storage, true);
    memset(tally.host, 0, 3 * sizeof(uint32_t));
    VkDescriptorSetLayoutBinding bindings[4]{};
    auto accel = VK_DESCRIPTOR_TYPE_ACCELERATION_STRUCTURE_KHR;
    for (unsigned n = 0; n < 4; ++n)
      bindings[n] = {n, n ? VK_DESCRIPTOR_TYPE_STORAGE_BUFFER : accel, 1,
                     VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
    VkDescriptorSetLayoutCreateInfo li{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
    li.bindingCount = 4;
    li.pBindings = bindings;
    VK_OK(vkCreateDescriptorSetLayout(device, &li, nullptr, &layout));
    VkDescriptorPoolSize entries[] = {{accel, 1},
                                      {VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 3}};
    VkDescriptorPoolCreateInfo dpi{
        VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    dpi.maxSets = 1;
    dpi.poolSizeCount = 2;
    dpi.pPoolSizes = entries;
    VK_OK(vkCreateDescriptorPool(device, &dpi, nullptr, &descriptors));
    VkDescriptorSetAllocateInfo dai{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
    dai.descriptorPool = descriptors;
    dai.descriptorSetCount = 1;
    dai.pSetLayouts = &layout;
    VkDescriptorSet ds;
    VK_OK(vkAllocateDescriptorSets(device, &dai, &ds));
    VkDescriptorBufferInfo data[] = {{mesh.handle, 0, VK_WHOLE_SIZE},
                                     {pair.handle, 0, VK_WHOLE_SIZE},
                                     {tally.handle, 0, VK_WHOLE_SIZE}};
    VkWriteDescriptorSetAccelerationStructureKHR ash{
        VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET_ACCELERATION_STRUCTURE_KHR};
    ash.accelerationStructureCount = 1;
    ash.pAccelerationStructures = &coast;
    VkWriteDescriptorSet update[4]{};
    for (unsigned n = 0; n < 4; ++n) {
      auto &w = update[n];
      w.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
      w.dstSet = ds;
      w.dstBinding = n;
      w.descriptorType = bindings[n].descriptorType;
      w.descriptorCount = 1;
      if (n == 0)
        w.pNext = &ash;
      else
        w.pBufferInfo = &data[n - 1];
    }
    vkUpdateDescriptorSets(device, 4, update, 0, nullptr);
    std::ifstream file("lighthouse.comp.spv", std::ios::ate | std::ios::binary);
    auto len = file.tellg();
    if (len <= 0 || len % 4)
      throw std::runtime_error("Missing SPIR-V");
    std::vector<uint32_t> code(len / 4);
    file.seekg(0);
    if (!file.read(reinterpret_cast<char *>(code.data()), len))
      throw std::runtime_error("Incomplete shader");
    VkShaderModuleCreateInfo sm{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
    sm.codeSize = len;
    sm.pCode = code.data();
    VK_OK(vkCreateShaderModule(device, &sm, nullptr, &shader));
    uint32_t params[] = {triangles, example};
    VkPushConstantRange pc{VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(params)};
    VkPipelineLayoutCreateInfo pli{
        VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
    pli.setLayoutCount = 1;
    pli.pSetLayouts = &layout;
    pli.pushConstantRangeCount = 1;
    pli.pPushConstantRanges = &pc;
    VK_OK(vkCreatePipelineLayout(device, &pli, nullptr, &pipelineLayout));
    VkComputePipelineCreateInfo cp{
        VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
    cp.layout = pipelineLayout;
    cp.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    cp.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
    cp.stage.module = shader;
    cp.stage.pName = "main";
    VK_OK(vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &cp, nullptr,
                                   &pipeline));
    vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
    vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipelineLayout,
                            0, 1, &ds, 0, nullptr);
    vkCmdPushConstants(cmd, pipelineLayout, VK_SHADER_STAGE_COMPUTE_BIT, 0,
                       sizeof(params), params);
    vkCmdDispatch(cmd, width / 8, height / 8, 1);
    VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
    host.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT;
    host.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
    vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,
                         VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &host, 0, nullptr, 0,
                         nullptr);
    VK_OK(vkEndCommandBuffer(cmd));
    VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
    submit.commandBufferCount = 1;
    submit.pCommandBuffers = &cmd;
    VK_OK(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
    VK_OK(vkQueueWaitIdle(queue));
    auto n = static_cast<const uint32_t *>(tally.host);
    std::cout << triangles << " triangles, " << n[0] << " queries, " << n[1]
              << " hits, " << n[2] << " differing visibility or distances\n";
    // Shared triangle edges may differ by a few pixels at grazing angles.
    if (n[0] < 1000 || n[1] < 1000 || n[1] >= n[0] || n[2] > n[0] / 1000)
      throw std::runtime_error("Ray-query result outside reference tolerance");
    if (!std::ofstream(dest / "rays.rgba", std::ios::binary)
             .write(static_cast<const char *>(pair.host), 2 * bytes))
      throw std::runtime_error("Failed to write pixels");
    if (!(std::ofstream(dest / "hits.txt") << n[0] << " " << n[1] << "\n"))
      throw std::runtime_error("Failed to write ray counts");
  }
  ~Lab() {
    if (device) {
      vkDestroyPipeline(device, pipeline, nullptr);
      vkDestroyShaderModule(device, shader, nullptr);
      vkDestroyPipelineLayout(device, pipelineLayout, nullptr);
      vkDestroyDescriptorPool(device, descriptors, nullptr);
      vkDestroyDescriptorSetLayout(device, layout, nullptr);
      vkDestroyCommandPool(device, pool, nullptr);
      for (auto i = structures.rbegin(); i != structures.rend(); ++i)
        destroyAS(device, *i, nullptr);
      for (auto b : buffers) {
        if (b.host)
          vkUnmapMemory(device, b.memory);
        vkDestroyBuffer(device, b.handle, nullptr);
        vkFreeMemory(device, b.memory, nullptr);
      }
      vkDestroyDevice(device, nullptr);
    }
    vkDestroyInstance(instance, nullptr);
  }
};
int main(int argc, char **argv) try {
  if (argc != 3 ||
      (std::string(argv[2]) != "79" && std::string(argv[2]) != "80"))
    throw std::runtime_error("usage: demo output_dir 79|80");
  unsigned id = std::stoul(argv[2]);
  scene(id == 79);
  Lab lab;
  lab.start();
  lab.render(argv[1], id);
  return 0;
} catch (const std::exception &e) {
  std::cerr << e.what() << "\n";
  return 1;
}
