#pragma once
#include "device.hpp"

struct Frame {
  float jitter[2];
  int tick, id;
};
constexpr uint32_t W = 576, H = 288;
constexpr size_t bytes = W * H * 4;
constexpr VkImageSubresourceRange colorRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1,
                                                0, 1};

enum Slot : int {
  Color,
  Depth,
  Motion,
  Diffuse,
  Specular,
  Normals,
  Hit,
  Plain,
  Reconstructed,
  Pair,
  Count
};

struct Surface {
  VkImage image{};
  VkDeviceMemory memory{};
  VkImageView view{};
  NVSDK_NGX_Resource_VK resource{};
  VkImageLayout layout = VK_IMAGE_LAYOUT_UNDEFINED;
};

class Images {
  Device &gpu;
  VkDevice dev;
  std::array<Surface, Count> images{};
  VkBuffer copy{};
  VkDeviceMemory host{};
  void *mapping{};
  VkDescriptorSetLayout layout{};
  VkDescriptorPool pool{};
  VkDescriptorSet set{};
  VkPipelineLayout pipeLayout{};
  VkPipeline scene{}, present{};

  VkDeviceMemory allocate(const VkMemoryRequirements &req,
                          VkMemoryPropertyFlags flags) {
    VkDeviceMemory m{};
    VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
    info.memoryTypeIndex = gpu.memory(req.memoryTypeBits, flags);
    info.allocationSize = req.size;
    VK_OK(vkAllocateMemory(dev, &info, nullptr, &m));
    return m;
  }
  void create(Slot slot, uint32_t w, uint32_t h, VkFormat format) {
    Surface &s = images[slot];
    VkImageCreateInfo ci{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
    ci.imageType = VK_IMAGE_TYPE_2D;
    ci.extent = {w, h, 1};
    ci.format = format;
    ci.mipLevels = ci.arrayLayers = 1;
    ci.samples = VK_SAMPLE_COUNT_1_BIT;
    ci.usage = VK_IMAGE_USAGE_STORAGE_BIT | VK_IMAGE_USAGE_SAMPLED_BIT;
    if (slot == Pair)
      ci.usage |= VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
    if (slot == Reconstructed)
      ci.usage |= VK_IMAGE_USAGE_TRANSFER_DST_BIT;
    VK_OK(vkCreateImage(dev, &ci, nullptr, &s.image));
    VkMemoryRequirements req{};
    vkGetImageMemoryRequirements(dev, s.image, &req);
    s.memory = allocate(req, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    VK_OK(vkBindImageMemory(dev, s.image, s.memory, 0));
    VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
    vi.image = s.image;
    vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
    vi.format = format;
    vi.subresourceRange = colorRange;
    VK_OK(vkCreateImageView(dev, &vi, nullptr, &s.view));
    s.resource = NVSDK_NGX_Create_ImageView_Resource_VK(
        s.view, s.image, colorRange, format, w, h, slot == Reconstructed);
  }
  VkPipeline makePipeline(const char *path) {
    std::ifstream f(path, std::ios::binary | std::ios::ate);
    auto size = f.tellg();
    require(size > 0 && size % 4 == 0,
            std::string("Missing or invalid shader: ") + path);
    std::vector<uint32_t> code(size / 4);
    f.seekg(0);
    require(bool(f.read(reinterpret_cast<char *>(code.data()), size)),
            "Incomplete SPIR-V read");
    VkShaderModuleCreateInfo mi{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
    mi.codeSize = size;
    mi.pCode = code.data();
    VkShaderModule module{};
    VK_OK(vkCreateShaderModule(dev, &mi, nullptr, &module));
    VkComputePipelineCreateInfo p{
        VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
    p.layout = pipeLayout;
    p.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    p.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
    p.stage.module = module;
    p.stage.pName = "main";
    VkPipeline result{};
    auto status =
        vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &p, nullptr, &result);
    vkDestroyShaderModule(dev, module, nullptr);
    VK_OK(status);
    return result;
  }
  void transition(Slot slot, VkImageLayout to, VkAccessFlags access) {
    auto &s = images[slot];
    VkImageMemoryBarrier b{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
    b.oldLayout = s.layout;
    b.newLayout = to;
    b.srcAccessMask =
        s.layout == VK_IMAGE_LAYOUT_UNDEFINED
            ? 0
            : VK_ACCESS_MEMORY_WRITE_BIT | VK_ACCESS_MEMORY_READ_BIT;
    b.dstAccessMask = access;
    b.srcQueueFamilyIndex = b.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    b.image = s.image;
    b.subresourceRange = colorRange;
    vkCmdPipelineBarrier(gpu.cmd, VK_PIPELINE_STAGE_ALL_COMMANDS_BIT,
                         VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, 0, 0, nullptr, 0,
                         nullptr, 1, &b);
    s.layout = to;
  }
  void bind(VkPipeline pipeline) {
    vkCmdBindPipeline(gpu.cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
    vkCmdBindDescriptorSets(gpu.cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeLayout,
                            0, 1, &set, 0, nullptr);
  }

public:
  const uint32_t width, height;
  Images(Device &d, bool upscale)
      : gpu(d), dev(d.dev), width(upscale ? W / 2 : W),
        height(upscale ? H / 2 : H) {}
  Images(const Images &) = delete;
  Images &operator=(const Images &) = delete;
  void initialize() {
    constexpr auto rgb = VK_FORMAT_R16G16B16A16_SFLOAT;
    for (auto i : {Color, Diffuse, Specular, Normals, Plain})
      create(i, width, height, rgb);
    for (auto i : {Depth, Hit})
      create(i, width, height, VK_FORMAT_R32_SFLOAT);
    create(Motion, width, height, VK_FORMAT_R16G16_SFLOAT);
    create(Reconstructed, W, H, rgb);
    create(Pair, W, H * 2, VK_FORMAT_R8G8B8A8_UNORM);
    VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
    bi.size = bytes * 2;
    bi.usage = VK_BUFFER_USAGE_TRANSFER_DST_BIT;
    VK_OK(vkCreateBuffer(dev, &bi, nullptr, &copy));
    VkMemoryRequirements req{};
    vkGetBufferMemoryRequirements(dev, copy, &req);
    host = allocate(req, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT |
                             VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    VK_OK(vkBindBufferMemory(dev, copy, host, 0));
    VK_OK(vkMapMemory(dev, host, 0, VK_WHOLE_SIZE, 0, &mapping));

    VkDescriptorSetLayoutBinding entries[Count]{};
    for (uint32_t i = 0; i < Count; i++)
      entries[i] = {i, VK_DESCRIPTOR_TYPE_STORAGE_IMAGE, 1,
                    VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
    VkDescriptorSetLayoutCreateInfo sl{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
    sl.bindingCount = Count;
    sl.pBindings = entries;
    VK_OK(vkCreateDescriptorSetLayout(dev, &sl, nullptr, &layout));
    VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_IMAGE, Count};
    VkDescriptorPoolCreateInfo pi{
        VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    pi.maxSets = 1;
    pi.poolSizeCount = 1;
    pi.pPoolSizes = &size;
    VK_OK(vkCreateDescriptorPool(dev, &pi, nullptr, &pool));
    VkDescriptorSetAllocateInfo alloc{
        VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
    alloc.descriptorPool = pool;
    alloc.descriptorSetCount = 1;
    alloc.pSetLayouts = &layout;
    VK_OK(vkAllocateDescriptorSets(dev, &alloc, &set));
    for (uint32_t i = 0; i < Count; i++) {
      VkDescriptorImageInfo info{VK_NULL_HANDLE, images[i].view,
                                 VK_IMAGE_LAYOUT_GENERAL};
      VkWriteDescriptorSet w{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
      w.dstSet = set;
      w.dstBinding = i;
      w.descriptorCount = 1;
      w.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_IMAGE;
      w.pImageInfo = &info;
      vkUpdateDescriptorSets(dev, 1, &w, 0, nullptr);
    }
    VkPushConstantRange range{VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(Frame)};
    VkPipelineLayoutCreateInfo l{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
    l.setLayoutCount = 1;
    l.pSetLayouts = &layout;
    l.pushConstantRangeCount = 1;
    l.pPushConstantRanges = &range;
    VK_OK(vkCreatePipelineLayout(dev, &l, nullptr, &pipeLayout));
    scene = makePipeline("scene.comp.spv");
    present = makePipeline("present.comp.spv");
  }

  auto input(Slot i) { return &images[i].resource; }
  const uint8_t *pixels() const {
    return static_cast<const uint8_t *>(mapping);
  }

  void draw(const Frame &frame) {
    for (int i = 0; i <= Plain; ++i)
      transition(Slot(i), VK_IMAGE_LAYOUT_GENERAL, VK_ACCESS_SHADER_WRITE_BIT);
    bind(scene);
    vkCmdPushConstants(gpu.cmd, pipeLayout, VK_SHADER_STAGE_COMPUTE_BIT, 0,
                       sizeof(frame), &frame);
    vkCmdDispatch(gpu.cmd, (width + 7) / 8, (height + 7) / 8, 1);
    for (int i = 0; i <= Hit; ++i)
      transition(Slot(i), VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL,
                 VK_ACCESS_SHADER_READ_BIT);
    // Poison the destination for every evaluation. A skipped pixel must
    // fail the capture rather than carry over from the preceding tick.
    transition(Reconstructed, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
               VK_ACCESS_TRANSFER_WRITE_BIT);
    float nan = std::numeric_limits<float>::quiet_NaN();
    VkClearColorValue clear{{nan, nan, nan, nan}};
    vkCmdClearColorImage(gpu.cmd, images[Reconstructed].image,
                         VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, &clear, 1,
                         &colorRange);
    // NGX can clear the output by transfer before writing it in a shader.
    transition(Reconstructed, VK_IMAGE_LAYOUT_GENERAL,
               VK_ACCESS_SHADER_READ_BIT | VK_ACCESS_SHADER_WRITE_BIT |
                   VK_ACCESS_TRANSFER_WRITE_BIT);
  }

  void readback() {
    for (auto slot : {Reconstructed, Plain})
      transition(slot, VK_IMAGE_LAYOUT_GENERAL, VK_ACCESS_SHADER_READ_BIT);
    transition(Pair, VK_IMAGE_LAYOUT_GENERAL, VK_ACCESS_SHADER_WRITE_BIT);
    bind(present);
    vkCmdDispatch(gpu.cmd, (W + 7) / 8, (H + 7) / 8, 1);
    transition(Pair, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
               VK_ACCESS_TRANSFER_READ_BIT);
    VkBufferImageCopy region{};
    region.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
    region.imageExtent = {W, 2 * H, 1};
    vkCmdCopyImageToBuffer(gpu.cmd, images[Pair].image,
                           VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, copy, 1,
                           &region);
    VkMemoryBarrier done{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
    done.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
    done.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
    vkCmdPipelineBarrier(gpu.cmd, VK_PIPELINE_STAGE_TRANSFER_BIT,
                         VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &done, 0, nullptr, 0,
                         nullptr);
  }

  ~Images() {
    vkDeviceWaitIdle(dev);
    if (mapping)
      vkUnmapMemory(dev, host);
    vkDestroyPipeline(dev, present, nullptr);
    vkDestroyPipeline(dev, scene, nullptr);
    vkDestroyPipelineLayout(dev, pipeLayout, nullptr);
    vkDestroyDescriptorPool(dev, pool, nullptr);
    vkDestroyDescriptorSetLayout(dev, layout, nullptr);
    vkDestroyBuffer(dev, copy, nullptr);
    vkFreeMemory(dev, host, nullptr);
    for (auto &s : images) {
      vkDestroyImageView(dev, s.view, nullptr);
      vkDestroyImage(dev, s.image, nullptr);
      vkFreeMemory(dev, s.memory, nullptr);
    }
  }
};
