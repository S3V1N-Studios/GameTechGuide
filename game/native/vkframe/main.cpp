// A single offscreen Vulkan frame. The only difference at draw five is the
// descriptor set. inspect_frame.py independently inspects the recorded calls.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <dlfcn.h>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <renderdoc_app.h>
#include <stdexcept>
#include <vector>
#include <vulkan/vulkan.h>

namespace fs = std::filesystem;
constexpr int W = 576, H = 224, TW = W / 3, TH = H / 2;
constexpr size_t tileBytes = TW * TH * 4, imageBytes = W * H * 4;
constexpr auto format = VK_FORMAT_R8G8B8A8_UNORM;
using Bytes = std::vector<unsigned char>;

static void require(bool ok, const std::string &description) {
    if (!ok) throw std::runtime_error(description);
}
#define VK_CHECK(call)                                                                                 \
    do {                                                                                               \
        VkResult r = (call);                                                                           \
        require(r == VK_SUCCESS, std::string(#call) + " gave VkResult " + std::to_string(r));          \
    } while (false)

static Bytes material(bool checker) {
    // Two independently addressable texture resources. Wood has sawn boards,
    // a diagonal brace, painted chevrons and bolted steel corner plates.
    Bytes pixels(tileBytes);
    for (int y = 0; y < TH; ++y)
        for (int x = 0; x < TW; ++x) {
            const int u = std::min(x, TW - 1 - x), v = std::min(y, TH - 1 - y);
            int col = 0x0d1f32, light = 0;
            if (u >= 4 && v >= 4) {
                const int edge = std::min(u, v);
                const bool rail = edge < 17;
                const int grain = int(6 * sin(.15 * x + .47 * y) + 4 * cos(.11 * x - 1.8 * y));
                const int brace = std::abs(y - 95 + (x - 16) / 2);
                const int board = (y - 17) % 20;
                col = rail ? 0xbf6c36 : 0x9b4a28;
                light = grain + 13 - y / 4;
                if (!rail) {
                    light += ((y - 17) / 20) % 2 ? 9 : -7;
                    if (board < 2) col = 0x54261c;
                    if (board == 2) light += 37;
                    if (brace < 11) col = 0x55261d;
                    if (brace < 8) col = 0xc6793d;
                    if (brace == 7) light += 26;
                    if (edge < 21) light -= 33;
                    // Shipping mark on the upper left, two arrows pointing up.
                    int dx = std::abs(x - 39);
                    if (dx < 16 && y >= 27 && y < 49 &&
                        ((y - 27 >= dx / 2 && y - 27 < dx / 2 + 5) ||
                         (y - 37 >= dx / 2 && y - 37 < dx / 2 + 5)))
                        col = 0xffdf91;
                }
                if (edge == 4 || edge == 16) col = 0x522a21;
                if (y == 5 || x == 5 || y == TH - 16) light += 58;
                if (u <= 20 && v <= 20) {
                    col = 0x365068;
                    if (u == 5 || v == 5) col = 0x8aadb6;
                    const int d = (u - 12) * (u - 12) + (v - 12) * (v - 12);
                    if (d < 23) col = 0x152336;
                    if (d < 13) col = 0xa7c5c4;
                    if (d < 8 && y < TH / 2) col = 0xf6e6b3;
                }
                if (checker) {
                    col = ((x / 16) ^ (y / 16)) & 1 ? 0xf43a9b : 0x341938;
                    light = 0;
                }
            }
            const int off = 4 * (y * TW + x);
            for (int c = 0; c < 3; ++c)
                pixels[off + c] = std::clamp(((col >> (16 - 8 * c)) & 255) + light, 0, 255);
            pixels[off + 3] = 255;
        }
    return pixels;
}

struct Image {
    VkImage handle{};
    VkImageView view{};
    VkDeviceMemory memory{};
};

struct Wall {
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkDevice device{};
    VkQueue queue{};
    VkCommandPool pool{};
    VkCommandBuffer cmd{};
    VkRenderPass pass{};
    VkFramebuffer frame{};
    VkPipelineLayout layout{};
    VkDescriptorSetLayout setsLayout{};
    VkDescriptorPool descriptors{};
    VkDescriptorSet sets[2]{};
    VkSampler sampler{};
    VkShaderModule vs{}, fsModule{};
    VkPipeline pipeline{};
    VkBuffer staging{};
    VkDeviceMemory mapped{};
    Image target, textures[2];
    RENDERDOC_API_1_4_0 *rd{};

    ~Wall() {
        if (device) {
            vkDestroyCommandPool(device, pool, nullptr);
            vkDestroyPipeline(device, pipeline, nullptr);
            vkDestroyShaderModule(device, vs, nullptr);
            vkDestroyShaderModule(device, fsModule, nullptr);
            vkDestroyPipelineLayout(device, layout, nullptr);
            vkDestroyFramebuffer(device, frame, nullptr);
            vkDestroyRenderPass(device, pass, nullptr);
            vkDestroyDescriptorPool(device, descriptors, nullptr);
            vkDestroyDescriptorSetLayout(device, setsLayout, nullptr);
            vkDestroySampler(device, sampler, nullptr);
            for (auto image : {target, textures[0], textures[1]}) {
                vkDestroyImageView(device, image.view, nullptr);
                vkDestroyImage(device, image.handle, nullptr);
                vkFreeMemory(device, image.memory, nullptr);
            }
            vkDestroyBuffer(device, staging, nullptr);
            vkFreeMemory(device, mapped, nullptr);
            vkDestroyDevice(device, nullptr);
        }
        if (instance) vkDestroyInstance(instance, nullptr);
    }

    void init() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon dock";
        app.apiVersion = VK_API_VERSION_1_2;
        const char *layer = "VK_LAYER_RENDERDOC_Capture";
        VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        ci.pApplicationInfo = &app;
        ci.enabledLayerCount = 1;
        ci.ppEnabledLayerNames = &layer;
        VK_CHECK(vkCreateInstance(&ci, nullptr, &instance));
        void *lib = dlopen("librenderdoc.so", RTLD_NOW | RTLD_NOLOAD);
        require(lib, "RenderDoc capture layer not loaded");
        auto getApi = reinterpret_cast<pRENDERDOC_GetAPI>(dlsym(lib, "RENDERDOC_GetAPI"));
        require(getApi && getApi(eRENDERDOC_API_Version_1_4_0, reinterpret_cast<void **>(&rd)) == 1,
                "Cannot obtain RenderDoc application API");
        rd->MaskOverlayBits(0, 0);
        uint32_t n = 0, family = 0;
        VK_CHECK(vkEnumeratePhysicalDevices(instance, &n, nullptr));
        std::vector<VkPhysicalDevice> devices(n);
        VK_CHECK(vkEnumeratePhysicalDevices(instance, &n, devices.data()));
        for (auto candidate : devices) {
            VkPhysicalDeviceProperties props{};
            vkGetPhysicalDeviceProperties(candidate, &props);
            if (props.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
                props.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)
                continue;
            if (props.apiVersion < VK_API_VERSION_1_2) continue;
            uint32_t count = 0;
            vkGetPhysicalDeviceQueueFamilyProperties(candidate, &count, nullptr);
            std::vector<VkQueueFamilyProperties> queues(count);
            vkGetPhysicalDeviceQueueFamilyProperties(candidate, &count, queues.data());
            for (uint32_t i = 0; i < count; ++i)
                if (queues[i].queueFlags & VK_QUEUE_GRAPHICS_BIT) {
                    family = i;
                    gpu = candidate;
                    std::cout << "Vulkan 1.2 capture on " << props.deviceName << std::endl;
                    break;
                }
            if (gpu) break;
        }
        require(gpu, "Physical Vulkan 1.2 graphics device required");
        float priority = 1;
        VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        q.queueFamilyIndex = family;
        q.queueCount = 1;
        q.pQueuePriorities = &priority;
        VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        di.queueCreateInfoCount = 1;
        di.pQueueCreateInfos = &q;
        VK_CHECK(vkCreateDevice(gpu, &di, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        VkCommandPoolCreateInfo cp{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        cp.queueFamilyIndex = family;
        VK_CHECK(vkCreateCommandPool(device, &cp, nullptr, &pool));
        VkCommandBufferAllocateInfo cb{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        cb.commandPool = pool;
        cb.commandBufferCount = 1;
        cb.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
        VK_CHECK(vkAllocateCommandBuffers(device, &cb, &cmd));
    }

    void allocate(VkMemoryRequirements req, VkMemoryPropertyFlags flags, VkDeviceMemory &memory) {
        VkPhysicalDeviceMemoryProperties props{};
        vkGetPhysicalDeviceMemoryProperties(gpu, &props);
        for (uint32_t i = 0; i < props.memoryTypeCount; ++i) {
            if (!(req.memoryTypeBits & (1u << i)) ||
                (props.memoryTypes[i].propertyFlags & flags) != flags)
                continue;
            VkMemoryAllocateInfo a{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
            a.allocationSize = req.size;
            a.memoryTypeIndex = i;
            VK_CHECK(vkAllocateMemory(device, &a, nullptr, &memory));
            return;
        }
        throw std::runtime_error("No suitable Vulkan memory");
    }

    void image(Image &out, uint32_t w, uint32_t h, VkImageUsageFlags usage) {
        VkImageCreateInfo ci{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        ci.imageType = VK_IMAGE_TYPE_2D;
        ci.format = format;
        ci.extent = {w, h, 1};
        ci.mipLevels = ci.arrayLayers = 1;
        ci.samples = VK_SAMPLE_COUNT_1_BIT;
        ci.tiling = VK_IMAGE_TILING_OPTIMAL;
        ci.usage = usage;
        VK_CHECK(vkCreateImage(device, &ci, nullptr, &out.handle));
        VkMemoryRequirements req{};
        vkGetImageMemoryRequirements(device, out.handle, &req);
        allocate(req, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT, out.memory);
        VK_CHECK(vkBindImageMemory(device, out.handle, out.memory, 0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image = out.handle;
        vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
        vi.format = format;
        vi.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        VK_CHECK(vkCreateImageView(device, &vi, nullptr, &out.view));
    }

    void resources() {
        image(target, W, H, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT);
        for (auto &tex : textures)
            image(tex, TW, TH, VK_IMAGE_USAGE_SAMPLED_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT);
        VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        bi.size = imageBytes + 2 * tileBytes;
        bi.usage = VK_BUFFER_USAGE_TRANSFER_SRC_BIT | VK_BUFFER_USAGE_TRANSFER_DST_BIT;
        VK_CHECK(vkCreateBuffer(device, &bi, nullptr, &staging));
        VkMemoryRequirements req{};
        vkGetBufferMemoryRequirements(device, staging, &req);
        allocate(req, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT,
                 mapped);
        VK_CHECK(vkBindBufferMemory(device, staging, mapped, 0));
        void *ptr;
        VK_CHECK(vkMapMemory(device, mapped, 0, VK_WHOLE_SIZE, 0, &ptr));
        for (int i = 0; i < 2; ++i)
            memcpy(static_cast<char *>(ptr) + tileBytes * i, material(i != 0).data(), tileBytes);
        vkUnmapMemory(device, mapped);

        VkSamplerCreateInfo si{VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO};
        si.maxLod = 0;
        VK_CHECK(vkCreateSampler(device, &si, nullptr, &sampler));
        const auto type = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
        VkDescriptorSetLayoutBinding binding{0, type, 1, VK_SHADER_STAGE_FRAGMENT_BIT, nullptr};
        VkDescriptorSetLayoutCreateInfo sl{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        sl.bindingCount = 1;
        sl.pBindings = &binding;
        VK_CHECK(vkCreateDescriptorSetLayout(device, &sl, nullptr, &setsLayout));
        VkDescriptorPoolSize size{type, 2};
        VkDescriptorPoolCreateInfo dp{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        dp.poolSizeCount = 1;
        dp.pPoolSizes = &size;
        dp.maxSets = 2;
        VK_CHECK(vkCreateDescriptorPool(device, &dp, nullptr, &descriptors));
        VkDescriptorSetLayout layouts[]{setsLayout, setsLayout};
        VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        ai.descriptorPool = descriptors;
        ai.descriptorSetCount = 2;
        ai.pSetLayouts = layouts;
        VK_CHECK(vkAllocateDescriptorSets(device, &ai, sets));
        for (int i = 0; i < 2; ++i) {
            VkDescriptorImageInfo ii{sampler, textures[i].view,
                                     VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL};
            VkWriteDescriptorSet write{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
            write.dstSet = sets[i];
            write.descriptorType = type;
            write.descriptorCount = 1;
            write.pImageInfo = &ii;
            vkUpdateDescriptorSets(device, 1, &write, 0, nullptr);
        }
    }

    void shader(const char *name, VkShaderModule &out) {
        std::ifstream file(name, std::ios::binary | std::ios::ate);
        const auto bytes = file.tellg();
        require(bytes > 0 && bytes % 4 == 0, std::string("Invalid SPIR-V file ") + name);
        std::vector<uint32_t> words(size_t(bytes) / 4);
        file.seekg(0);
        require(bool(file.read(reinterpret_cast<char *>(words.data()), bytes)), "SPIR-V read failed");
        VkShaderModuleCreateInfo info{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        info.codeSize = bytes;
        info.pCode = words.data();
        VK_CHECK(vkCreateShaderModule(device, &info, nullptr, &out));
    }

    void prepare() {
        VkAttachmentDescription color{};
        color.format = format;
        color.samples = VK_SAMPLE_COUNT_1_BIT;
        color.loadOp = VK_ATTACHMENT_LOAD_OP_CLEAR;
        color.storeOp = VK_ATTACHMENT_STORE_OP_STORE;
        color.stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
        color.stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
        color.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
        color.finalLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
        VkAttachmentReference ref{0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
        VkSubpassDescription sub{};
        sub.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
        sub.colorAttachmentCount = 1;
        sub.pColorAttachments = &ref;
        VkSubpassDependency dep{0,
                                VK_SUBPASS_EXTERNAL,
                                VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT,
                                VK_PIPELINE_STAGE_TRANSFER_BIT,
                                VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT,
                                VK_ACCESS_TRANSFER_READ_BIT,
                                0};
        VkRenderPassCreateInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO};
        rp.attachmentCount = rp.subpassCount = rp.dependencyCount = 1;
        rp.pAttachments = &color;
        rp.pSubpasses = &sub;
        rp.pDependencies = &dep;
        VK_CHECK(vkCreateRenderPass(device, &rp, nullptr, &pass));
        VkFramebufferCreateInfo fb{VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
        fb.renderPass = pass;
        fb.attachmentCount = 1;
        fb.pAttachments = &target.view;
        fb.width = W;
        fb.height = H;
        fb.layers = 1;
        VK_CHECK(vkCreateFramebuffer(device, &fb, nullptr, &frame));
        shader("wall.vert.spv", vs);
        shader("wall.frag.spv", fsModule);
        VkPipelineShaderStageCreateInfo stages[] = {
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, nullptr, 0,
             VK_SHADER_STAGE_VERTEX_BIT, vs, "main", nullptr},
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, nullptr, 0,
             VK_SHADER_STAGE_FRAGMENT_BIT, fsModule, "main", nullptr}};
        VkPipelineLayoutCreateInfo li{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        li.setLayoutCount = 1;
        li.pSetLayouts = &setsLayout;
        VK_CHECK(vkCreatePipelineLayout(device, &li, nullptr, &layout));
        VkPipelineVertexInputStateCreateInfo input{
            VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
        VkPipelineInputAssemblyStateCreateInfo assembly{
            VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO};
        assembly.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;
        VkPipelineRasterizationStateCreateInfo raster{
            VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO};
        raster.lineWidth = 1.0f;
        VkPipelineMultisampleStateCreateInfo samples{
            VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO};
        samples.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;
        VkPipelineColorBlendAttachmentState mask{};
        mask.colorWriteMask = 15;
        VkPipelineColorBlendStateCreateInfo blend{
            VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO};
        blend.attachmentCount = 1;
        blend.pAttachments = &mask;
        VkPipelineViewportStateCreateInfo viewport{
            VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO};
        viewport.viewportCount = viewport.scissorCount = 1;
        VkDynamicState states[]{VK_DYNAMIC_STATE_VIEWPORT, VK_DYNAMIC_STATE_SCISSOR};
        VkPipelineDynamicStateCreateInfo dynamic{VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO};
        dynamic.dynamicStateCount = 2;
        dynamic.pDynamicStates = states;
        VkGraphicsPipelineCreateInfo info{VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO};
        info.stageCount = 2;
        info.pStages = stages;
        info.pVertexInputState = &input;
        info.pInputAssemblyState = &assembly;
        info.pViewportState = &viewport;
        info.pRasterizationState = &raster;
        info.pMultisampleState = &samples;
        info.pColorBlendState = &blend;
        info.pDynamicState = &dynamic;
        info.layout = layout;
        info.renderPass = pass;
        VK_CHECK(vkCreateGraphicsPipelines(device, VK_NULL_HANDLE, 1, &info, nullptr, &pipeline));
    }

    void upload(int i) {
        VkImageMemoryBarrier tr{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
        tr.image = textures[i].handle;
        tr.srcQueueFamilyIndex = tr.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
        tr.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        tr.oldLayout = VK_IMAGE_LAYOUT_UNDEFINED;
        tr.newLayout = VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL;
        tr.dstAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, 0,
                             0, nullptr, 0, nullptr, 1, &tr);
        VkBufferImageCopy region{};
        region.bufferOffset = i * tileBytes;
        region.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        region.imageExtent = {TW, TH, 1};
        vkCmdCopyBufferToImage(cmd, staging, tr.image, tr.newLayout, 1, &region);
        tr.oldLayout = tr.newLayout;
        tr.newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
        tr.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        tr.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
                             0, 0, nullptr, 0, nullptr, 1, &tr);
    }

    void record(const fs::path &folder) {
        rd->SetCaptureFilePathTemplate((folder / "wall").c_str());
        rd->StartFrameCapture(nullptr, nullptr);
        require(rd->IsFrameCapturing(), "RenderDoc did not begin a Vulkan capture");
        VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        VK_CHECK(vkBeginCommandBuffer(cmd, &begin));
        upload(0);
        upload(1);
        VkClearValue clear{};
        clear.color = {{.08f, .18f, .26f, 1.0f}};
        VkRenderPassBeginInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
        rp.renderPass = pass;
        rp.framebuffer = frame;
        rp.renderArea = {{0, 0}, {W, H}};
        rp.clearValueCount = 1;
        rp.pClearValues = &clear;
        vkCmdBeginRenderPass(cmd, &rp, VK_SUBPASS_CONTENTS_INLINE);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, pipeline);
        for (int i = 0; i < 6; ++i) {
            const int x = (i % 3) * TW, y = (i / 3) * TH;
            VkViewport vp{float(x), float(y), TW, TH, 0.0f, 1.0f};
            VkRect2D sc{{x, y}, {TW, TH}};
            vkCmdSetViewport(cmd, 0, 1, &vp);
            vkCmdSetScissor(cmd, 0, 1, &sc);
            vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, layout, 0, 1, &sets[i == 4],
                                    0, nullptr);
            vkCmdDraw(cmd, 3, 1, 0, 0);
        }
        vkCmdEndRenderPass(cmd);
        VkBufferImageCopy read{};
        read.bufferOffset = 2 * tileBytes;
        read.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        read.imageExtent = {W, H, 1};
        vkCmdCopyImageToBuffer(cmd, target.handle, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, staging, 1,
                               &read);
        VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        host.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        host.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_HOST_BIT, 0, 1,
                             &host, 0, nullptr, 0, nullptr);
        VK_CHECK(vkEndCommandBuffer(cmd));
        VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        submit.commandBufferCount = 1;
        submit.pCommandBuffers = &cmd;
        VK_CHECK(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
        VK_CHECK(vkQueueWaitIdle(queue));
        require(rd->EndFrameCapture(nullptr, nullptr) == 1 && rd->GetNumCaptures() == 1,
                "RenderDoc did not finish exactly one capture");

        void *ptr;
        VK_CHECK(vkMapMemory(device, mapped, 0, VK_WHOLE_SIZE, 0, &ptr));
        const auto *data = static_cast<unsigned char *>(ptr);
        Bytes final(data + 2 * tileBytes, data + 2 * tileBytes + imageBytes);
        vkUnmapMemory(device, mapped);
        const Bytes wood = material(false), check = material(true);
        for (int i = 0; i < 6; ++i)
            for (int j = 0; j < TH; ++j) {
                const auto *row = final.data() + ((TH * (i / 3) + j) * W + (i % 3) * TW) * 4;
                const auto *expected = (i == 4 ? check : wood).data() + j * TW * 4;
                require(!memcmp(row, expected, TW * 4), "Vulkan framebuffer verification failed");
            }
        std::ofstream file(folder / "final.rgba", std::ios::binary);
        file.write(reinterpret_cast<const char *>(final.data()), final.size());
        file.close();
        require(file.good(), "Cannot write native image");
        std::cout << "Vulkan wall 576x224 verified all six panels, one RenderDoc capture" << std::endl;
    }
};

int main(int argc, char **argv) {
    try {
        require(argc == 3 && std::string(argv[2]) == "324" && fs::path(argv[1]).is_absolute() &&
                    fs::is_directory(argv[1]),
                "Usage: demo ABSOLUTE_OUTPUT_FOLDER 324");
        Wall wall;
        wall.init();
        wall.resources();
        wall.prepare();
        wall.record(argv[1]);
    } catch (const std::exception &e) {
        std::cerr << "RenderDoc example failed: " << e.what() << '\n';
        return 1;
    }
}
