// #322. Run only on the launcher's private X server. Both modes retain
// diagnostic markers. Compare one frame of CPU lookahead with a late sample after driver sleep.
#define VK_USE_PLATFORM_XLIB_KHR
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <vulkan/vulkan.h>

namespace {
constexpr uint32_t width = 576, height = 200;
constexpr size_t bytes = width * height * 4;
constexpr int inFlight = 3, warmup = 36, count = 16, shot = 6, drain = 12, repeats = 5;
constexpr int steps = warmup + count + drain;
constexpr VkFormat format = VK_FORMAT_B8G8R8A8_UNORM;
constexpr uint64_t timeout = 10000000000ull;
void check(bool ok, const std::string &reason) {
    if (!ok) throw std::runtime_error(reason);
}
void status(VkResult result, const char *what) {
    if (result != VK_SUCCESS)
        throw std::runtime_error(std::string(what) + " failed with " + std::to_string(result));
}
#define VK(call) status((call), #call)

struct Slot {
    VkFence available{};
    VkSemaphore acquired{};
    VkCommandBuffer command{};
};
struct RenderTarget {
    VkImage image{};
    VkImageView view{};
    VkFramebuffer framebuffer{};
    VkSemaphore ready{};
};
struct Controls {
    float index;
    float pressed;
};
struct Trial {
    std::array<VkLatencyTimingsFrameReportNV, count> timestamps{};
    std::array<double, count> drawUs{};
    uint64_t latency() const {
        const auto &t = timestamps[shot];
        return t.gpuRenderEndTimeUs - t.inputSampleTimeUs;
    }
    std::vector<unsigned char> pixels;
};

struct Demo {
    Display *display{};
    Window window{};
    VkInstance instance{};
    VkSurfaceKHR surface{};
    VkPhysicalDevice gpu{};
    VkDevice device{};
    uint32_t family{};
    VkQueue queue{};
    VkSwapchainKHR chain{};
    VkCommandPool pool{};
    VkQueryPool queries{};
    VkRenderPass pass{};
    VkPipelineLayout pipelineLayout{};
    VkPipeline drawPipeline{};
    VkSemaphore sleep{};
    VkBuffer staging{};
    VkDeviceMemory allocation{};
    double tickNs{};
    uint64_t frameID{};
    std::array<Slot, inFlight> ring{};
    std::vector<RenderTarget> targets;
    PFN_vkSetLatencySleepModeNV setMode{};
    PFN_vkLatencySleepNV latencySleep{};
    PFN_vkSetLatencyMarkerNV markFrame{};
    PFN_vkGetLatencyTimingsNV getTimings{};
    PFN_vkWaitForPresentKHR waitPresent{};

    ~Demo() {
        if (device) {
            vkDestroyCommandPool(device, pool, nullptr);
            vkDestroyQueryPool(device, queries, nullptr);
            for (const auto &slot : ring) {
                vkDestroyFence(device, slot.available, nullptr);
                vkDestroySemaphore(device, slot.acquired, nullptr);
            }
            for (const auto &target : targets) {
                vkDestroySemaphore(device, target.ready, nullptr);
                vkDestroyFramebuffer(device, target.framebuffer, nullptr);
                vkDestroyImageView(device, target.view, nullptr);
            }
            vkDestroySemaphore(device, sleep, nullptr);
            vkDestroyBuffer(device, staging, nullptr);
            vkFreeMemory(device, allocation, nullptr);
            vkDestroyPipeline(device, drawPipeline, nullptr);
            vkDestroyPipelineLayout(device, pipelineLayout, nullptr);
            vkDestroyRenderPass(device, pass, nullptr);
            vkDestroySwapchainKHR(device, chain, nullptr);
            vkDestroyDevice(device, nullptr);
        }
        if (instance) {
            vkDestroySurfaceKHR(instance, surface, nullptr);
            vkDestroyInstance(instance, nullptr);
        }
        if (display) {
            if (window) XDestroyWindow(display, window);
            XCloseDisplay(display);
        }
    }
    template <class T> void load(T &fn, const char *name) {
        fn = reinterpret_cast<T>(vkGetDeviceProcAddr(device, name));
        check(fn, std::string("Missing ") + name);
    }
    void setup() {
        const char *flag = std::getenv("PRIVATE_PROBE");
        check(flag && !std::strcmp(flag, "1"),
              "The latency probe requires the launcher's private Xvfb display");
        display = XOpenDisplay(nullptr);
        check(display, "No private X display");
        window = XCreateSimpleWindow(display, DefaultRootWindow(display), 0, 0, width, height, 0, 0, 0);
        XMapWindow(display, window);
        XSync(display, False);
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon Run low latency";
        app.apiVersion = VK_API_VERSION_1_3;
        const char *extensions[] = {"VK_KHR_surface", "VK_KHR_xlib_surface",
                                    "VK_KHR_get_surface_capabilities2"};
        VkInstanceCreateInfo info{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        info.pApplicationInfo = &app;
        info.enabledExtensionCount = 3;
        info.ppEnabledExtensionNames = extensions;
        VK(vkCreateInstance(&info, nullptr, &instance));
        VkXlibSurfaceCreateInfoKHR create{VK_STRUCTURE_TYPE_XLIB_SURFACE_CREATE_INFO_KHR};
        create.dpy = display;
        create.window = window;
        VK(vkCreateXlibSurfaceKHR(instance, &create, nullptr, &surface));
        uint32_t n = 0;
        VK(vkEnumeratePhysicalDevices(instance, &n, nullptr));
        std::vector<VkPhysicalDevice> devices(n);
        VK(vkEnumeratePhysicalDevices(instance, &n, devices.data()));
        for (auto candidate : devices) {
            VkPhysicalDeviceProperties p{};
            vkGetPhysicalDeviceProperties(candidate, &p);
            if (p.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU || p.vendorID != 0x10de) continue;
            vkGetPhysicalDeviceQueueFamilyProperties(candidate, &n, nullptr);
            std::vector<VkQueueFamilyProperties> families(n);
            vkGetPhysicalDeviceQueueFamilyProperties(candidate, &n, families.data());
            for (uint32_t i = 0; i < n; ++i) {
                VkBool32 present;
                VK(vkGetPhysicalDeviceSurfaceSupportKHR(candidate, i, surface, &present));
                if (!present || !(families[i].queueFlags & VK_QUEUE_GRAPHICS_BIT) ||
                    families[i].timestampValidBits != 64)
                    continue;
                gpu = candidate;
                family = i;
                tickNs = p.limits.timestampPeriod;
                std::cout << "#322 " << p.deviceName << " / VK_NV_low_latency2 / IMMEDIATE" << std::endl;
                break;
            }
            if (gpu) break;
        }
        check(gpu, "A physical NVIDIA graphics and present device is required");
        const char *names[] = {"VK_KHR_swapchain", "VK_KHR_present_id", "VK_KHR_present_wait",
                               "VK_NV_low_latency2"};
        VkPhysicalDeviceTimelineSemaphoreFeatures timeline{
            VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_TIMELINE_SEMAPHORE_FEATURES};
        timeline.timelineSemaphore = VK_TRUE;
        VkPhysicalDevicePresentIdFeaturesKHR id{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_ID_FEATURES_KHR};
        id.pNext = &timeline;
        id.presentId = VK_TRUE;
        VkPhysicalDevicePresentWaitFeaturesKHR waiting{
            VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_WAIT_FEATURES_KHR};
        waiting.pNext = &id;
        waiting.presentWait = VK_TRUE;
        float priority = .5f;
        VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        q.queueFamilyIndex = family;
        q.queueCount = 1;
        q.pQueuePriorities = &priority;
        VkDeviceCreateInfo config{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        config.enabledExtensionCount = 4;
        config.ppEnabledExtensionNames = names;
        config.queueCreateInfoCount = 1;
        config.pQueueCreateInfos = &q;
        config.pNext = &waiting;
        VK(vkCreateDevice(gpu, &config, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        load(setMode, "vkSetLatencySleepModeNV");
        load(latencySleep, "vkLatencySleepNV");
        load(markFrame, "vkSetLatencyMarkerNV");
        load(getTimings, "vkGetLatencyTimingsNV");
        load(waitPresent, "vkWaitForPresentKHR");
    }

    void swapchain() {
        VkSurfaceCapabilitiesKHR cap{};
        VK(vkGetPhysicalDeviceSurfaceCapabilitiesKHR(gpu, surface, &cap));
        auto use = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
        check((cap.supportedUsageFlags & use) == static_cast<uint32_t>(use),
              "Swapchain capture unavailable");
        uint32_t numModes = 0, numFormats = 0;
        VK(vkGetPhysicalDeviceSurfacePresentModesKHR(gpu, surface, &numModes, nullptr));
        std::vector<VkPresentModeKHR> modes(numModes);
        VK(vkGetPhysicalDeviceSurfacePresentModesKHR(gpu, surface, &numModes, modes.data()));
        check(std::find(modes.begin(), modes.end(), VK_PRESENT_MODE_IMMEDIATE_KHR) != modes.end(),
              "IMMEDIATE presentation unavailable on the private display");
        VK(vkGetPhysicalDeviceSurfaceFormatsKHR(gpu, surface, &numFormats, nullptr));
        std::vector<VkSurfaceFormatKHR> formats(numFormats);
        VK(vkGetPhysicalDeviceSurfaceFormatsKHR(gpu, surface, &numFormats, formats.data()));
        check(std::any_of(formats.begin(), formats.end(), [](const VkSurfaceFormatKHR &f) {
                  return f.format == format && f.colorSpace == VK_COLOR_SPACE_SRGB_NONLINEAR_KHR;
              }), "Required BGRA8 format unavailable on the private display");
        check(!cap.maxImageCount || cap.maxImageCount >= 3, "Need three swapchain images");
        check((cap.supportedCompositeAlpha & VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR) != 0 &&
                  cap.currentExtent.width == width && cap.currentExtent.height == height,
              "Unexpected capture surface size or transparency");
        VkSwapchainLatencyCreateInfoNV latency{VK_STRUCTURE_TYPE_SWAPCHAIN_LATENCY_CREATE_INFO_NV};
        latency.latencyModeEnable = VK_TRUE;
        VkSwapchainCreateInfoKHR ci{VK_STRUCTURE_TYPE_SWAPCHAIN_CREATE_INFO_KHR};
        ci.pNext = &latency;
        ci.surface = surface;
        ci.minImageCount = std::max(3u, cap.minImageCount);
        ci.imageFormat = format;
        ci.imageColorSpace = VK_COLOR_SPACE_SRGB_NONLINEAR_KHR;
        ci.imageExtent = {width, height};
        ci.imageArrayLayers = 1;
        ci.imageUsage = use;
        ci.preTransform = cap.currentTransform;
        ci.compositeAlpha = VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR;
        ci.presentMode = VK_PRESENT_MODE_IMMEDIATE_KHR;
        ci.clipped = VK_TRUE;
        VK(vkCreateSwapchainKHR(device, &ci, nullptr, &chain));
        uint32_t n = 0;
        VK(vkGetSwapchainImagesKHR(device, chain, &n, nullptr));
        std::vector<VkImage> images(n);
        VK(vkGetSwapchainImagesKHR(device, chain, &n, images.data()));
        targets.resize(n);
        VkAttachmentDescription color{};
        color.format = format;
        color.samples = VK_SAMPLE_COUNT_1_BIT;
        color.loadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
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
        VkSubpassDependency out{};
        out.srcSubpass = 0;
        out.dstSubpass = VK_SUBPASS_EXTERNAL;
        out.srcStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
        out.dstStageMask = VK_PIPELINE_STAGE_TRANSFER_BIT;
        out.srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
        out.dstAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
        VkRenderPassCreateInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO};
        rp.attachmentCount = rp.subpassCount = rp.dependencyCount = 1;
        rp.pAttachments = &color;
        rp.pSubpasses = &sub;
        rp.pDependencies = &out;
        VK(vkCreateRenderPass(device, &rp, nullptr, &pass));
        VkSemaphoreCreateInfo sem{VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO};
        for (uint32_t i = 0; i < n; ++i) {
            auto &t = targets[i];
            t.image = images[i];
            VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
            vi.image = t.image;
            vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
            vi.format = format;
            vi.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
            VK(vkCreateImageView(device, &vi, nullptr, &t.view));
            VkFramebufferCreateInfo fb{VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
            fb.renderPass = pass;
            fb.attachmentCount = 1;
            fb.pAttachments = &t.view;
            fb.width = width;
            fb.height = height;
            fb.layers = 1;
            VK(vkCreateFramebuffer(device, &fb, nullptr, &t.framebuffer));
            VK(vkCreateSemaphore(device, &sem, nullptr, &t.ready));
        }
        VkCommandPoolCreateInfo cp{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        cp.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
        cp.queueFamilyIndex = family;
        VK(vkCreateCommandPool(device, &cp, nullptr, &pool));
        VkQueryPoolCreateInfo qc{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
        qc.queryType = VK_QUERY_TYPE_TIMESTAMP;
        qc.queryCount = 2 * steps;
        VK(vkCreateQueryPool(device, &qc, nullptr, &queries));
        for (auto &slot : ring) {
            VkCommandBufferAllocateInfo cb{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
            cb.commandPool = pool;
            cb.commandBufferCount = 1;
            VK(vkAllocateCommandBuffers(device, &cb, &slot.command));
            VkFenceCreateInfo fence{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
            fence.flags = VK_FENCE_CREATE_SIGNALED_BIT;
            VK(vkCreateFence(device, &fence, nullptr, &slot.available));
            VK(vkCreateSemaphore(device, &sem, nullptr, &slot.acquired));
        }
        VkSemaphoreTypeCreateInfo tl{VK_STRUCTURE_TYPE_SEMAPHORE_TYPE_CREATE_INFO};
        tl.semaphoreType = VK_SEMAPHORE_TYPE_TIMELINE;
        sem.pNext = &tl;
        VK(vkCreateSemaphore(device, &sem, nullptr, &sleep));
        VkBufferCreateInfo buf{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        buf.usage = VK_BUFFER_USAGE_TRANSFER_DST_BIT;
        buf.size = bytes * (count + inFlight);
        VK(vkCreateBuffer(device, &buf, nullptr, &staging));
        VkMemoryRequirements req;
        vkGetBufferMemoryRequirements(device, staging, &req);
        VkPhysicalDeviceMemoryProperties props;
        vkGetPhysicalDeviceMemoryProperties(gpu, &props);
        constexpr VkMemoryPropertyFlags flags =
            VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
        for (uint32_t i = 0; i < props.memoryTypeCount; ++i) {
            if ((req.memoryTypeBits & (1u << i)) && (props.memoryTypes[i].propertyFlags & flags) == flags) {
                VkMemoryAllocateInfo alloc{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
                alloc.allocationSize = req.size;
                alloc.memoryTypeIndex = i;
                VK(vkAllocateMemory(device, &alloc, nullptr, &allocation));
                break;
            }
        }
        check(allocation, "Host-visible memory unavailable");
        VK(vkBindBufferMemory(device, staging, allocation, 0));
    }

    VkPipelineShaderStageCreateInfo stage(std::string name, VkShaderStageFlagBits type) {
        std::ifstream file(name + ".spv", std::ios::binary | std::ios::ate);
        check(file.good(), "Cannot open " + name + ".spv");
        auto bytes = static_cast<size_t>(file.tellg());
        check(bytes && bytes % 4 == 0, "Invalid SPIR-V size");
        std::vector<uint32_t> code(bytes / 4);
        file.seekg(0);
        file.read(reinterpret_cast<char *>(code.data()), bytes);
        check(file.good(), "Truncated shader " + name);
        VkShaderModuleCreateInfo m{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        m.codeSize = bytes;
        m.pCode = code.data();
        VkPipelineShaderStageCreateInfo s{VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO};
        s.stage = type;
        s.pName = "main";
        VK(vkCreateShaderModule(device, &m, nullptr, &s.module));
        return s;
    }

    void pipeline() {
        VkPushConstantRange range{VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof(Controls)};
        VkPipelineLayoutCreateInfo pc{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        pc.pushConstantRangeCount = 1;
        pc.pPushConstantRanges = &range;
        VK(vkCreatePipelineLayout(device, &pc, nullptr, &pipelineLayout));
        VkPipelineShaderStageCreateInfo shaders[] = {stage("stars.vert", VK_SHADER_STAGE_VERTEX_BIT),
                                                     stage("stars.frag", VK_SHADER_STAGE_FRAGMENT_BIT)};
        VkPipelineVertexInputStateCreateInfo input{
            VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
        VkPipelineInputAssemblyStateCreateInfo assembly{
            VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO};
        assembly.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;
        VkViewport viewport{0, 0, width, height, 0, 1};
        VkRect2D scissor{{0, 0}, {width, height}};
        VkPipelineViewportStateCreateInfo vp{VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO};
        vp.viewportCount = vp.scissorCount = 1;
        vp.pViewports = &viewport;
        vp.pScissors = &scissor;
        VkPipelineRasterizationStateCreateInfo raster{
            VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO};
        raster.lineWidth = 1.f;
        VkPipelineMultisampleStateCreateInfo ms{VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO};
        ms.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;
        VkPipelineColorBlendAttachmentState attachment{};
        attachment.colorWriteMask = 0xf;
        VkPipelineColorBlendStateCreateInfo blend{VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO};
        blend.attachmentCount = 1;
        blend.pAttachments = &attachment;
        VkGraphicsPipelineCreateInfo gp{VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO};
        gp.stageCount = 2;
        gp.pStages = shaders;
        gp.pVertexInputState = &input;
        gp.pInputAssemblyState = &assembly;
        gp.pViewportState = &vp;
        gp.pRasterizationState = &raster;
        gp.pMultisampleState = &ms;
        gp.pColorBlendState = &blend;
        gp.layout = pipelineLayout;
        gp.renderPass = pass;
        VkResult result = vkCreateGraphicsPipelines(device, VK_NULL_HANDLE, 1, &gp, nullptr, &drawPipeline);
        for (auto &s : shaders)
            vkDestroyShaderModule(device, s.module, nullptr);
        VK(result);
    }

    void record(VkCommandBuffer cmd, RenderTarget &t, int step, Controls input) {
        VK(vkResetCommandBuffer(cmd, 0));
        VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        VK(vkBeginCommandBuffer(cmd, &begin));
        vkCmdResetQueryPool(cmd, queries, 2 * step, 2);
        vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, queries, 2 * step);
        VkRenderPassBeginInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
        rp.framebuffer = t.framebuffer;
        rp.renderPass = pass;
        rp.renderArea = {{0, 0}, {width, height}};
        vkCmdBeginRenderPass(cmd, &rp, VK_SUBPASS_CONTENTS_INLINE);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, drawPipeline);
        vkCmdPushConstants(cmd, pipelineLayout, VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof(input), &input);
        vkCmdDraw(cmd, 3, 1, 0, 0);
        vkCmdEndRenderPass(cmd);
        vkCmdWriteTimestamp(cmd, VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT, queries, 2 * step + 1);
        VkBufferImageCopy copy{};
        int frame = step - warmup;
        copy.bufferOffset = bytes * ((frame >= 0 && frame < count) ? frame : count + step % inFlight);
        copy.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        copy.imageExtent = {width, height, 1};
        vkCmdCopyImageToBuffer(cmd, t.image, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, staging, 1, &copy);
        VkImageMemoryBarrier show{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
        show.srcAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
        show.oldLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
        show.newLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR;
        show.srcQueueFamilyIndex = show.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
        show.image = t.image;
        show.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        host.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        host.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT,
                             VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT | VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &host,
                             0, nullptr, 1, &show);
        VK(vkEndCommandBuffer(cmd));
    }

    void mark(VkLatencyMarkerNV marker, uint64_t lead = 0) {
        VkSetLatencyMarkerInfoNV info{VK_STRUCTURE_TYPE_SET_LATENCY_MARKER_INFO_NV};
        info.presentID = frameID + lead;
        info.marker = marker;
        markFrame(device, chain, &info);
    }

    Controls sample(int step, uint64_t lead) {
        mark(VK_LATENCY_MARKER_SIMULATION_START_NV, lead);
        mark(VK_LATENCY_MARKER_INPUT_SAMPLE_NV, lead);
        int frame = step - warmup;
        Controls controls{float(frame), float(frame >= shot)};
        mark(VK_LATENCY_MARKER_SIMULATION_END_NV, lead);
        return controls;
    }

    void submit(int step, bool enabled, Controls &input) {
        ++frameID;
        auto &slot = ring[step % inFlight];
        // Wait only when reusing the oldest slot. Presentation semaphores
        // belong to swapchain images, which can be acquired out of order.
        VK(vkWaitForFences(device, 1, &slot.available, VK_TRUE, timeout));
        VK(vkResetFences(device, 1, &slot.available));
        uint32_t i;
        VK(vkAcquireNextImageKHR(device, chain, timeout, slot.acquired, VK_NULL_HANDLE, &i));
        auto &target = targets[i];
        if (enabled) {
            VkLatencySleepInfoNV nap{VK_STRUCTURE_TYPE_LATENCY_SLEEP_INFO_NV};
            nap.signalSemaphore = sleep;
            nap.value = frameID;
            VK(latencySleep(device, chain, &nap));
            VkSemaphoreWaitInfo wait{VK_STRUCTURE_TYPE_SEMAPHORE_WAIT_INFO};
            wait.semaphoreCount = 1;
            wait.pSemaphores = &sleep;
            wait.pValues = &frameID;
            VK(vkWaitSemaphores(device, &wait, timeout));
            input = sample(step, 0);
        }
        mark(VK_LATENCY_MARKER_RENDERSUBMIT_START_NV);
        record(slot.command, target, step, input);
        VkLatencySubmissionPresentIdNV link{VK_STRUCTURE_TYPE_LATENCY_SUBMISSION_PRESENT_ID_NV};
        link.presentID = frameID;
        // Order the automatic initial layout transition after image acquisition.
        VkPipelineStageFlags stage = VK_PIPELINE_STAGE_ALL_COMMANDS_BIT;
        VkSubmitInfo work{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        work.pNext = &link;
        work.waitSemaphoreCount = work.commandBufferCount = work.signalSemaphoreCount = 1;
        work.pWaitSemaphores = &slot.acquired;
        work.pWaitDstStageMask = &stage;
        work.pCommandBuffers = &slot.command;
        work.pSignalSemaphores = &target.ready;
        VK(vkQueueSubmit(queue, 1, &work, slot.available));
        mark(VK_LATENCY_MARKER_RENDERSUBMIT_END_NV);
        // Sample for the next simulation while this frame is still in flight.
        // Xvfb presentation blocks the calling thread even in IMMEDIATE mode.
        if (!enabled && step + 1 < steps) input = sample(step + 1, 1);
        mark(VK_LATENCY_MARKER_PRESENT_START_NV);
        VkPresentIdKHR id{VK_STRUCTURE_TYPE_PRESENT_ID_KHR};
        id.swapchainCount = 1;
        id.pPresentIds = &frameID;
        VkPresentInfoKHR present{VK_STRUCTURE_TYPE_PRESENT_INFO_KHR};
        present.pNext = &id;
        present.waitSemaphoreCount = present.swapchainCount = 1;
        present.pWaitSemaphores = &target.ready;
        present.pSwapchains = &chain;
        present.pImageIndices = &i;
        VK(vkQueuePresentKHR(queue, &present));
        mark(VK_LATENCY_MARKER_PRESENT_END_NV);
    }

    void capturePixels(Trial &result) {
        void *mapped;
        VK(vkMapMemory(device, allocation, 0, count * bytes, 0, &mapped));
        const auto *src = static_cast<const unsigned char *>(mapped);
        result.pixels.assign(src, src + count * bytes);
        vkUnmapMemory(device, allocation);
        for (size_t i = 0; i < result.pixels.size(); i += 4)
            std::swap(result.pixels[i], result.pixels[i + 2]);
        for (int f = 0; f < count; ++f) {
            const auto *px = result.pixels.data() + bytes * f;
            int lit = 0;
            for (int x = 185; x < 415; ++x) {
                const auto *color = px + 4 * (100 * width + x);
                lit += color[0] > 175 && color[1] > 220 && color[2] > 235;
            }
            check((f < shot && lit < 30) || (f >= shot && lit == 230),
                  "Rendered laser disagrees with input");
            if (f > 0) check(std::memcmp(px - bytes, px, bytes) != 0, "Repeated GPU game image");
        }
    }

    Trial run(bool enabled) {
        VkLatencySleepModeInfoNV mode{VK_STRUCTURE_TYPE_LATENCY_SLEEP_MODE_INFO_NV};
        mode.lowLatencyMode = enabled;
        VK(setMode(device, chain, &mode));
        uint64_t first = frameID + warmup + 1;
        Controls controls{};
        if (!enabled) controls = sample(0, 1);
        for (int step = 0; step < steps; ++step)
            submit(step, enabled, controls);
        // Drain once, after the complete test sequence and twelve trailing
        // frames. No present wait is inserted between measured frames.
        VK(waitPresent(device, chain, frameID, timeout));
        VK(vkDeviceWaitIdle(device));
        VkGetLatencyMarkerInfoNV request{VK_STRUCTURE_TYPE_GET_LATENCY_MARKER_INFO_NV};
        getTimings(device, chain, &request);
        check(request.timingCount >= count && request.timingCount <= 4096, "No NVIDIA latency reports");
        std::vector<VkLatencyTimingsFrameReportNV> reports(request.timingCount);
        for (auto &r : reports)
            r.sType = VK_STRUCTURE_TYPE_LATENCY_TIMINGS_FRAME_REPORT_NV;
        request.pTimings = reports.data();
        getTimings(device, chain, &request);
        Trial result;
        for (const auto &r : reports) {
            if (r.presentID >= first && r.presentID < first + count)
                result.timestamps[r.presentID - first] = r;
        }
        uint64_t timestamps[count * 2];
        VK(vkGetQueryPoolResults(device, queries, 2 * warmup, 2 * count, sizeof(timestamps), timestamps,
                                 sizeof(uint64_t), VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT));
        uint64_t previous = 0;
        for (int i = 0; i < count; ++i) {
            const auto &t = result.timestamps[i];
            bool valid = t.presentID == first + i && t.inputSampleTimeUs &&
                         t.renderSubmitStartTimeUs >= t.inputSampleTimeUs &&
                         t.gpuRenderStartTimeUs >= t.renderSubmitStartTimeUs &&
                         t.gpuRenderEndTimeUs > t.gpuRenderStartTimeUs && t.gpuRenderEndTimeUs > previous &&
                         t.gpuRenderEndTimeUs - t.inputSampleTimeUs < 500000;
            if (!valid) {
                std::cerr << "mode " << enabled << " expected present " << first + i << " got "
                          << t.presentID << " sample " << t.inputSampleTimeUs << " submit "
                          << t.renderSubmitStartTimeUs << " GPU " << t.gpuRenderStartTimeUs << ".."
                          << t.gpuRenderEndTimeUs << std::endl;
                throw std::runtime_error("Unusable input or GPU timing report");
            }
            previous = t.gpuRenderEndTimeUs;
            check(timestamps[2 * i + 1] > timestamps[2 * i], "Empty GPU draw timestamp interval");
            result.drawUs[i] = (timestamps[2 * i + 1] - timestamps[2 * i]) * tickNs * .001;
        }
        capturePixels(result);
        const auto &t = result.timestamps[shot];
        std::cout << (enabled ? "ON " : "OFF") << "  sample to GPU end " << result.latency()
                  << " us, before GPU " << t.gpuRenderStartTimeUs - t.inputSampleTimeUs << " us, GPU "
                  << t.gpuRenderEndTimeUs - t.gpuRenderStartTimeUs << " us, draw query "
                  << result.drawUs[shot] << " us" << std::endl;
        return result;
    }

    void measure(const std::string &path) {
        setup();
        swapchain();
        pipeline();
        std::vector<Trial> trials[2];
        std::cout << std::fixed << std::setprecision(2);
        for (int pair = 0; pair < repeats; ++pair) {
            for (int index = 0; index < 2; ++index) {
                int side = (pair + index) % 2;
                auto trial = run(side != 0);
                if (!trials[0].empty())
                    check(trial.pixels == trials[0][0].pixels, "Pixels differ between matched replays");
                trials[side].push_back(std::move(trial));
            }
        }
        std::ofstream report(path + "/latency.tsv");
        for (int side = 0; side < 2; ++side) {
            auto &list = trials[side];
            std::stable_sort(list.begin(), list.end(),
                             [](const auto &a, const auto &b) { return a.latency() < b.latency(); });
            const auto &selected = list[repeats / 2];
            std::ofstream file(path + "/side" + std::to_string(side) + ".rgba", std::ios::binary);
            file.write(reinterpret_cast<const char *>(selected.pixels.data()), selected.pixels.size());
            file.close();
            check(file.good(), "Cannot save game image sequence");
            for (int index = 0; index < repeats; ++index) {
                const auto &sample = list[index];
                for (int f = 0; f < count; ++f) {
                    const auto &t = sample.timestamps[f];
                    report << side << '\t' << index << '\t' << f << '\t' << t.presentID << '\t'
                           << t.inputSampleTimeUs << '\t' << t.gpuRenderStartTimeUs << '\t'
                           << t.gpuRenderEndTimeUs << '\t' << sample.drawUs[f] << '\n';
                }
            }
            std::cout << (side ? "ON" : "OFF") << " median of " << repeats << " trigger samples "
                      << selected.latency() << " us to GPU end" << std::endl;
        }
        report.close();
        check(report.good(), "Cannot save latency report");
        std::cout << count << " matching images, trigger verified on frame " << shot << std::endl;
    }
};
} // namespace

int main(int argc, char **argv) {
    Demo demo;
    try {
        check(argc == 3 && std::string(argv[2]) == "322", "Usage: demo OUTPUT_FOLDER 322");
        demo.measure(argv[1]);
        return 0;
    } catch (const std::exception &e) {
        std::cerr << "#322 " << e.what() << std::endl;
        if (demo.device && vkDeviceWaitIdle(demo.device) != VK_SUCCESS)
            std::cerr << "Device did not drain" << std::endl;
        return 1;
    }
}
