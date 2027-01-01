// One full-screen triangle, one rate attachment, no window or software path.
// The fragment shader returns its actual shading rate in the alpha channel.
// Only those read-back rates are used for the diagram in vkrate.gd.
#include <vulkan/vulkan.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
constexpr uint32_t width = 576, height = 224, tile = 16;
constexpr VkExtent2D screen{width, height}, grid{width / tile, height / tile};
constexpr uint32_t pixelCount = width * height;
constexpr VkFormat colorFormat = VK_FORMAT_R8G8B8A8_UNORM;
constexpr VkFormat rateFormat = VK_FORMAT_R8_UINT;
constexpr auto rateLayout = VK_IMAGE_LAYOUT_FRAGMENT_SHADING_RATE_ATTACHMENT_OPTIMAL_KHR;
constexpr auto rateBit = VK_IMAGE_USAGE_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR;
constexpr auto rateStage = VK_PIPELINE_STAGE_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR;
constexpr auto rateRead = VK_ACCESS_FRAGMENT_SHADING_RATE_ATTACHMENT_READ_BIT_KHR;
constexpr uint8_t coarse = (2 << 2) | 2; // log2(fragment width), log2(fragment height)
using Mask = std::array<uint8_t, grid.width * grid.height>;
using Pixels = std::vector<uint8_t>;

void require(bool ok, const std::string& msg) {
    if (!ok) throw std::runtime_error(msg);
}
#define CHECK(call) do { VkResult rc = (call); if (rc != VK_SUCCESS) \
    throw std::runtime_error(std::string(#call) + " returned " + std::to_string(rc)); } while (0)

struct Buffer {
    VkBuffer handle{};
    VkDeviceMemory memory{};
    void* bytes{};
};
struct Image {
    VkImage handle{};
    VkDeviceMemory memory{};
    VkImageView view{};
    VkExtent2D size{};
};
struct Renderer {
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkDevice device{};
    VkQueue queue{};
    VkCommandPool pool{};
    VkCommandBuffer cmd{};
    VkQueryPool query{};
    VkRenderPass pass{};
    VkFramebuffer target{};
    VkPipelineLayout layout{};
    VkPipeline pipeline{};
    VkShaderModule vert{}, frag{};
    Image color, rates;
    Buffer upload, download;
    std::string gpuName;

    ~Renderer() {
        if (device) {
            vkDestroyCommandPool(device, pool, nullptr);
            vkDestroyQueryPool(device, query, nullptr);
            vkDestroyPipeline(device, pipeline, nullptr);
            vkDestroyPipelineLayout(device, layout, nullptr);
            vkDestroyShaderModule(device, vert, nullptr);
            vkDestroyShaderModule(device, frag, nullptr);
            vkDestroyFramebuffer(device, target, nullptr);
            vkDestroyRenderPass(device, pass, nullptr);
            for (auto& im : {color, rates}) {
                vkDestroyImageView(device, im.view, nullptr);
                vkDestroyImage(device, im.handle, nullptr);
                vkFreeMemory(device, im.memory, nullptr);
            }
            for (auto& b : {upload, download}) {
                if (b.bytes) vkUnmapMemory(device, b.memory);
                vkDestroyBuffer(device, b.handle, nullptr);
                vkFreeMemory(device, b.memory, nullptr);
            }
            vkDestroyDevice(device, nullptr);
        }
        if (instance) vkDestroyInstance(instance, nullptr);
    }

    bool supported(VkPhysicalDevice candidate) {
        VkPhysicalDeviceProperties props{};
        vkGetPhysicalDeviceProperties(candidate, &props);
        if (props.apiVersion < VK_API_VERSION_1_2 ||
            (props.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
             props.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)) return false;
        uint32_t count = 0;
        CHECK(vkEnumerateDeviceExtensionProperties(candidate, nullptr, &count, nullptr));
        std::vector<VkExtensionProperties> extensions(count);
        CHECK(vkEnumerateDeviceExtensionProperties(candidate, nullptr, &count, extensions.data()));
        if (std::none_of(extensions.begin(), extensions.end(), [](const auto& ext) {
                return !std::strcmp(ext.extensionName, VK_KHR_FRAGMENT_SHADING_RATE_EXTENSION_NAME);
            })) return false;
        VkPhysicalDeviceFragmentShadingRateFeaturesKHR rateFeatures{
            VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FRAGMENT_SHADING_RATE_FEATURES_KHR};
        VkPhysicalDeviceFeatures2 features{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2, &rateFeatures};
        vkGetPhysicalDeviceFeatures2(candidate, &features);
        if (!rateFeatures.attachmentFragmentShadingRate || !rateFeatures.pipelineFragmentShadingRate ||
            !features.features.pipelineStatisticsQuery) return false;
        VkPhysicalDeviceFragmentShadingRatePropertiesKHR sizes{
            VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FRAGMENT_SHADING_RATE_PROPERTIES_KHR};
        VkPhysicalDeviceProperties2 details{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &sizes};
        vkGetPhysicalDeviceProperties2(candidate, &details);
        auto lo = sizes.minFragmentShadingRateAttachmentTexelSize;
        auto hi = sizes.maxFragmentShadingRateAttachmentTexelSize;
        if (tile < lo.width || tile < lo.height || tile > hi.width || tile > hi.height) return false;
        VkFormatProperties format{};
        vkGetPhysicalDeviceFormatProperties(candidate, rateFormat, &format);
        if (!(format.optimalTilingFeatures & VK_FORMAT_FEATURE_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR))
            return false;
        auto enumerate = reinterpret_cast<PFN_vkGetPhysicalDeviceFragmentShadingRatesKHR>(
            vkGetInstanceProcAddr(instance, "vkGetPhysicalDeviceFragmentShadingRatesKHR"));
        require(enumerate, "No Vulkan shading rate enumeration");
        CHECK(enumerate(candidate, &count, nullptr));
        std::vector<VkPhysicalDeviceFragmentShadingRateKHR> sizesList(
            count, {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FRAGMENT_SHADING_RATE_KHR});
        CHECK(enumerate(candidate, &count, sizesList.data()));
        for (uint32_t size : {1u, 4u}) {
            if (std::none_of(sizesList.begin(), sizesList.end(), [size](const auto& entry) {
                return entry.fragmentSize.width == size && entry.fragmentSize.height == size &&
                       (entry.sampleCounts & VK_SAMPLE_COUNT_1_BIT);
            })) return false;
        }
        gpuName = props.deviceName;
        return true;
    }

    void init() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon Run / Harbor rate map";
        app.apiVersion = VK_API_VERSION_1_2;
        VkInstanceCreateInfo ic{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        ic.pApplicationInfo = &app;
        CHECK(vkCreateInstance(&ic, nullptr, &instance));
        uint32_t count = 0;
        CHECK(vkEnumeratePhysicalDevices(instance, &count, nullptr));
        std::vector<VkPhysicalDevice> devices(count);
        CHECK(vkEnumeratePhysicalDevices(instance, &count, devices.data()));
        for (auto d : devices) {
            if (supported(d)) { gpu = d; break; }
        }
        require(gpu, "Need a physical GPU with 1x1 and 4x4 KHR shading rates, 16x16 tiles and pipeline statistics");
        vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, nullptr);
        std::vector<VkQueueFamilyProperties> families(count);
        vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, families.data());
        uint32_t family = 0;
        while (family < count && !(families[family].queueFlags & VK_QUEUE_GRAPHICS_BIT)) ++family;
        require(family < count, "No graphics queue");
        float priority = 1;
        VkDeviceQueueCreateInfo qc{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        qc.queueFamilyIndex = family;
        qc.queueCount = 1;
        qc.pQueuePriorities = &priority;
        VkPhysicalDeviceFeatures features{};
        features.pipelineStatisticsQuery = true;
        VkPhysicalDeviceFragmentShadingRateFeaturesKHR vrs{
            VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FRAGMENT_SHADING_RATE_FEATURES_KHR};
        vrs.pipelineFragmentShadingRate = vrs.attachmentFragmentShadingRate = true;
        const char* extension = VK_KHR_FRAGMENT_SHADING_RATE_EXTENSION_NAME;
        VkDeviceCreateInfo dc{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO, &vrs};
        dc.pEnabledFeatures = &features;
        dc.pQueueCreateInfos = &qc;
        dc.queueCreateInfoCount = 1;
        dc.ppEnabledExtensionNames = &extension;
        dc.enabledExtensionCount = 1;
        CHECK(vkCreateDevice(gpu, &dc, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        VkCommandPoolCreateInfo pc{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        pc.queueFamilyIndex = family;
        pc.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
        CHECK(vkCreateCommandPool(device, &pc, nullptr, &pool));
        VkCommandBufferAllocateInfo ac{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        ac.commandPool = pool;
        ac.commandBufferCount = 1;
        ac.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
        CHECK(vkAllocateCommandBuffers(device, &ac, &cmd));
        VkQueryPoolCreateInfo stats{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
        stats.queryType = VK_QUERY_TYPE_PIPELINE_STATISTICS;
        stats.pipelineStatistics = VK_QUERY_PIPELINE_STATISTIC_FRAGMENT_SHADER_INVOCATIONS_BIT;
        stats.queryCount = 1;
        CHECK(vkCreateQueryPool(device, &stats, nullptr, &query));
        makeBuffer(upload, sizeof(Mask), VK_BUFFER_USAGE_TRANSFER_SRC_BIT);
        makeBuffer(download, pixelCount * 4, VK_BUFFER_USAGE_TRANSFER_DST_BIT);
        makeImage(color, screen, colorFormat, VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT);
        makeImage(rates, grid, rateFormat, rateBit | VK_IMAGE_USAGE_TRANSFER_DST_BIT);
        makePass();
        makePipeline();
    }

    void allocate(VkMemoryRequirements needs, VkMemoryPropertyFlags flags, VkDeviceMemory& result) {
        VkPhysicalDeviceMemoryProperties types{};
        vkGetPhysicalDeviceMemoryProperties(gpu, &types);
        VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
        info.allocationSize = needs.size;
        for (uint32_t i = 0; i < types.memoryTypeCount; ++i) {
            if ((needs.memoryTypeBits & (1u << i)) && (types.memoryTypes[i].propertyFlags & flags) == flags) {
                info.memoryTypeIndex = i;
                CHECK(vkAllocateMemory(device, &info, nullptr, &result));
                return;
            }
        }
        throw std::runtime_error("No compatible Vulkan memory type");
    }

    void makeBuffer(Buffer& b, size_t size, VkBufferUsageFlags usage) {
        VkBufferCreateInfo ci{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        ci.size = size;
        ci.usage = usage;
        CHECK(vkCreateBuffer(device, &ci, nullptr, &b.handle));
        VkMemoryRequirements needs;
        vkGetBufferMemoryRequirements(device, b.handle, &needs);
        allocate(needs, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT, b.memory);
        CHECK(vkBindBufferMemory(device, b.handle, b.memory, 0));
        CHECK(vkMapMemory(device, b.memory, 0, size, 0, &b.bytes));
    }

    void makeImage(Image& im, VkExtent2D size, VkFormat format, VkImageUsageFlags usage) {
        im.size = size;
        VkImageCreateInfo ci{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        ci.imageType = VK_IMAGE_TYPE_2D;
        ci.extent = {size.width, size.height, 1};
        ci.mipLevels = ci.arrayLayers = 1;
        ci.samples = VK_SAMPLE_COUNT_1_BIT;
        ci.format = format;
        ci.tiling = VK_IMAGE_TILING_OPTIMAL;
        ci.usage = usage;
        CHECK(vkCreateImage(device, &ci, nullptr, &im.handle));
        VkMemoryRequirements needs;
        vkGetImageMemoryRequirements(device, im.handle, &needs);
        allocate(needs, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT, im.memory);
        CHECK(vkBindImageMemory(device, im.handle, im.memory, 0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image = im.handle;
        vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
        vi.format = format;
        vi.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        CHECK(vkCreateImageView(device, &vi, nullptr, &im.view));
    }

    void makePass() {
        VkAttachmentDescription2 attachments[2]{};
        for (auto& a : attachments) {
            a.sType = VK_STRUCTURE_TYPE_ATTACHMENT_DESCRIPTION_2;
            a.samples = VK_SAMPLE_COUNT_1_BIT;
            a.stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
            a.stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
        }
        attachments[0].format = colorFormat;
        attachments[0].loadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
        attachments[0].storeOp = VK_ATTACHMENT_STORE_OP_STORE;
        attachments[0].initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
        attachments[0].finalLayout = VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL;
        attachments[1].format = rateFormat;
        attachments[1].loadOp = VK_ATTACHMENT_LOAD_OP_LOAD;
        attachments[1].storeOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
        attachments[1].initialLayout = attachments[1].finalLayout = rateLayout;
        VkAttachmentReference2 rgb{VK_STRUCTURE_TYPE_ATTACHMENT_REFERENCE_2, nullptr, 0,
                                   VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL, VK_IMAGE_ASPECT_COLOR_BIT};
        VkAttachmentReference2 map{VK_STRUCTURE_TYPE_ATTACHMENT_REFERENCE_2, nullptr, 1,
                                   rateLayout, VK_IMAGE_ASPECT_COLOR_BIT};
        VkFragmentShadingRateAttachmentInfoKHR info{
            VK_STRUCTURE_TYPE_FRAGMENT_SHADING_RATE_ATTACHMENT_INFO_KHR, nullptr, &map, {tile, tile}};
        VkSubpassDescription2 sub{VK_STRUCTURE_TYPE_SUBPASS_DESCRIPTION_2, &info};
        sub.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
        sub.colorAttachmentCount = 1;
        sub.pColorAttachments = &rgb;
        VkRenderPassCreateInfo2 rp{VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO_2};
        rp.attachmentCount = 2;
        rp.pAttachments = attachments;
        rp.subpassCount = 1;
        rp.pSubpasses = &sub;
        CHECK(vkCreateRenderPass2(device, &rp, nullptr, &pass));
        VkImageView views[] = {color.view, rates.view};
        VkFramebufferCreateInfo fb{VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
        fb.renderPass = pass;
        fb.attachmentCount = 2;
        fb.pAttachments = views;
        fb.width = width;
        fb.height = height;
        fb.layers = 1;
        CHECK(vkCreateFramebuffer(device, &fb, nullptr, &target));
    }

    void shader(const char* path, VkShaderModule& out) {
        std::ifstream f(path, std::ios::binary | std::ios::ate);
        auto size = f.tellg();
        require(size > 0 && size % 4 == 0, std::string("Bad shader file ") + path);
        std::vector<uint32_t> words(size / 4);
        f.seekg(0);
        require(bool(f.read(reinterpret_cast<char*>(words.data()), size)), "Short shader read");
        VkShaderModuleCreateInfo ci{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        ci.codeSize = size;
        ci.pCode = words.data();
        CHECK(vkCreateShaderModule(device, &ci, nullptr, &out));
    }

    void makePipeline() {
        shader("pier.vert.spv", vert);
        shader("pier.frag.spv", frag);
        VkPipelineShaderStageCreateInfo shaders[] = {
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, nullptr, 0, VK_SHADER_STAGE_VERTEX_BIT, vert, "main"},
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, nullptr, 0, VK_SHADER_STAGE_FRAGMENT_BIT, frag, "main"}
        };
        VkPipelineLayoutCreateInfo lc{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        CHECK(vkCreatePipelineLayout(device, &lc, nullptr, &layout));
        VkPipelineVertexInputStateCreateInfo vi{VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
        VkPipelineInputAssemblyStateCreateInfo ia{VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO};
        ia.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;
        VkViewport viewport{0, 0, float(width), float(height), 0, 1};
        VkRect2D scissor{{0, 0}, screen};
        VkPipelineViewportStateCreateInfo vs{VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO};
        vs.viewportCount = vs.scissorCount = 1;
        vs.pViewports = &viewport;
        vs.pScissors = &scissor;
        VkPipelineRasterizationStateCreateInfo rs{VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO};
        rs.polygonMode = VK_POLYGON_MODE_FILL;
        rs.lineWidth = 1;
        VkPipelineMultisampleStateCreateInfo ms{VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO};
        ms.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;
        VkPipelineColorBlendAttachmentState out{};
        out.colorWriteMask = VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT |
                             VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT;
        VkPipelineColorBlendStateCreateInfo blend{VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO};
        blend.attachmentCount = 1;
        blend.pAttachments = &out;
        VkPipelineFragmentShadingRateStateCreateInfoKHR vrs{
            VK_STRUCTURE_TYPE_PIPELINE_FRAGMENT_SHADING_RATE_STATE_CREATE_INFO_KHR};
        vrs.fragmentSize = {1, 1};
        vrs.combinerOps[0] = VK_FRAGMENT_SHADING_RATE_COMBINER_OP_KEEP_KHR;
        vrs.combinerOps[1] = VK_FRAGMENT_SHADING_RATE_COMBINER_OP_REPLACE_KHR;
        VkGraphicsPipelineCreateInfo ci{VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO, &vrs};
        ci.stageCount = 2;
        ci.pStages = shaders;
        ci.pVertexInputState = &vi;
        ci.pInputAssemblyState = &ia;
        ci.pViewportState = &vs;
        ci.pRasterizationState = &rs;
        ci.pMultisampleState = &ms;
        ci.pColorBlendState = &blend;
        ci.layout = layout;
        ci.renderPass = pass;
        CHECK(vkCreateGraphicsPipelines(device, VK_NULL_HANDLE, 1, &ci, nullptr, &pipeline));
    }

    void transition(const Image& image, VkImageLayout before, VkImageLayout after,
                    VkPipelineStageFlags from, VkPipelineStageFlags to,
                    VkAccessFlags src, VkAccessFlags dst) {
        VkImageMemoryBarrier change{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
        change.srcAccessMask = src;
        change.dstAccessMask = dst;
        change.oldLayout = before;
        change.newLayout = after;
        change.srcQueueFamilyIndex = change.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
        change.image = image.handle;
        change.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        vkCmdPipelineBarrier(cmd, from, to, 0, 0, nullptr, 0, nullptr, 1, &change);
    }

    static VkBufferImageCopy region(const Image& image) {
        VkBufferImageCopy r{};
        r.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        r.imageExtent = {image.size.width, image.size.height, 1};
        return r;
    }

    uint64_t draw(const Mask& mask) {
        // Each draw has completed before the next map is uploaded. The host
        // buffers are coherent and the previous attachments can be discarded.
        std::memcpy(upload.bytes, mask.data(), mask.size());
        CHECK(vkResetCommandBuffer(cmd, 0));
        VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        CHECK(vkBeginCommandBuffer(cmd, &begin));
        vkCmdResetQueryPool(cmd, query, 0, 1);
        transition(rates, VK_IMAGE_LAYOUT_UNDEFINED, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
                   VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT,
                   0, VK_ACCESS_TRANSFER_WRITE_BIT);
        auto copy = region(rates);
        vkCmdCopyBufferToImage(cmd, upload.handle, rates.handle, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 1, &copy);
        transition(rates, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, rateLayout,
                   VK_PIPELINE_STAGE_TRANSFER_BIT, rateStage, VK_ACCESS_TRANSFER_WRITE_BIT, rateRead);
        VkRenderPassBeginInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
        rp.renderPass = pass;
        rp.framebuffer = target;
        rp.renderArea = {{0, 0}, screen};
        vkCmdBeginRenderPass(cmd, &rp, VK_SUBPASS_CONTENTS_INLINE);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, pipeline);
        vkCmdBeginQuery(cmd, query, 0, 0);
        vkCmdDraw(cmd, 3, 1, 0, 0);
        vkCmdEndQuery(cmd, query, 0);
        vkCmdEndRenderPass(cmd);
        transition(color, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
                   VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT,
                   VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT, VK_ACCESS_TRANSFER_READ_BIT);
        copy = region(color);
        vkCmdCopyImageToBuffer(cmd, color.handle, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, download.handle, 1, &copy);
        VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        host.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        host.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_HOST_BIT,
                             0, 1, &host, 0, nullptr, 0, nullptr);
        CHECK(vkEndCommandBuffer(cmd));
        VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        submit.commandBufferCount = 1;
        submit.pCommandBuffers = &cmd;
        CHECK(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
        CHECK(vkQueueWaitIdle(queue));
        uint64_t invocations{};
        CHECK(vkGetQueryPoolResults(device, query, 0, 1, sizeof(invocations), &invocations,
                                    sizeof(invocations), VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT));
        return invocations;
    }
};

struct Frame {
    int x = 288, y = 112;
    Mask requested{};
    Frame(int id, int index) {
        if (!index) return;
        if (id == 299) {
            const double phase = (index - 1) / 24.;
            x = int(std::lround(96 + 384 * phase));
            y = int(std::lround(138 - 52 * std::sin(phase * 3.141592653589793)));
        }
        for (uint32_t i = 0; i < requested.size(); ++i) {
            int dx = int((i % grid.width) * tile + tile / 2) - x;
            int dy = int((i / grid.width) * tile + tile / 2) - y;
            bool fine = id == 232 ? std::abs(dx) < 128 : dx * dx + dy * dy <= 80 * 80;
            requested[i] = fine ? 0 : coarse;
        }
    }

    Pixels read(const uint8_t* rgba, const Pixels& reference, std::string& observed) const {
        Pixels rgb(pixelCount * 3);
        observed.resize(requested.size());
        uint32_t changed = 0;
        for (uint32_t py = 0; py < height; ++py) {
            for (uint32_t px = 0; px < width; ++px) {
                auto i = py * width + px;
                auto t = (py / tile) * grid.width + px / tile;
                auto code = rgba[4 * i + 3]; // gl_ShadingRateEXT returned by the GPU
                if (code != requested[t])
                    throw std::runtime_error("Vulkan shading rate at pixel " + std::to_string(i) +
                        " was " + std::to_string(code) + ", expected " + std::to_string(requested[t]));
                observed[t] = code == 0 ? '1' : '4';
                std::memcpy(rgb.data() + 3 * i, rgba + 4 * i, 3);
                if (reference.empty()) continue;
                bool same = std::memcmp(rgb.data() + 3 * i, reference.data() + 3 * i, 3) == 0;
                if (code == 0 && !same) throw std::runtime_error("Full-rate pixels changed");
                if (code == coarse) {
                    auto origin = (py & ~3u) * width + (px & ~3u);
                    if (std::memcmp(rgba + 4 * i, rgba + 4 * origin, 3))
                        throw std::runtime_error("4x4 fragment did not share its output");
                    if (!same) ++changed;
                }
            }
        }
        if (!reference.empty()) require(changed > 1024, "No significant VRS change in the rendered harbor");
        return rgb;
    }
};
} // namespace

int main(int argc, char** argv) try {
    require(argc == 3, "Expected output folder and case ID");
    const std::filesystem::path folder(argv[1]);
    const int id = std::stoi(argv[2]);
    require(id == 232 || id == 299, "Expected 232 or 299");
    std::filesystem::create_directories(folder);
    Renderer renderer;
    renderer.init();
    const int frames = id == 299 ? 25 : 1;
    std::ofstream data(folder / "rates.tsv");
    data.exceptions(std::ios::failbit | std::ios::badbit);
    Pixels reference;
    uint64_t baseline = 0, low = UINT64_MAX, high = 0;
    for (int i = 0; i <= frames; ++i) {
        Frame f(id, i);
        const auto count = renderer.draw(f.requested);
        require(count > 0, "No fragment shader invocations reported");
        std::string observed;
        auto rgb = f.read(static_cast<const uint8_t*>(renderer.download.bytes), reference, observed);
        if (i == 0) {
            baseline = count;
            reference = rgb;
        } else {
            require(count < baseline, "Vulkan query did not report fewer fragment invocations");
            low = std::min(low, count);
            high = std::max(high, count);
        }
        std::ofstream pixels(folder / ("pier-" + std::to_string(i) + ".rgb"), std::ios::binary);
        pixels.exceptions(std::ios::badbit | std::ios::failbit);
        pixels.write(reinterpret_cast<const char*>(rgb.data()), rgb.size());
        pixels.close();
        data << i << '\t' << count << '\t' << f.x << '\t' << f.y << '\t' << observed << '\n';
    }
    data.close();
    std::cout << "BEACON " << id << " " << renderer.gpuName
              << " VK_KHR_fragment_shading_rate 576x224, 16x16 tiles, " << frames
              << " verified 1x1/4x4 rate maps, fragment shader invocations "
              << baseline << " uniform, " << low << ".." << high << " variable\n";
    return 0;
} catch (const std::exception& e) {
    std::cerr << "Vulkan shading rate demo failed: " << e.what() << '\n';
    return 1;
}
