// Native workload for #229. Requires Vulkan 1.2, a graphics+compute queue,
// a separate compute family, and comparable 64-bit device timestamps.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <vulkan/vulkan.h>

namespace {
constexpr uint32_t width = 576, height = 168, pixels = width * height;
constexpr int samples = 31, warmups = 8;
constexpr VkFormat format = VK_FORMAT_R8G8B8A8_UNORM;
constexpr auto top = VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT;
constexpr auto bottom = VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT;

void check(bool ok, const std::string &what) {
    if (!ok) throw std::runtime_error(what);
}
void vkCheck(VkResult status, const char *call) {
    if (status != VK_SUCCESS)
        throw std::runtime_error(std::string(call) + " failed (" + std::to_string(status) + ")");
}
#define VK(call) vkCheck((call), #call)
struct Buffer {
    VkBuffer handle{};
    VkDeviceMemory memory{};
};
struct Trace {
    // Nanoseconds since the first timestamp. Hills, dust, combine.
    double t[6]{};
    double span() const { return t[5]; }
    double overlap() const { return std::max(0., std::min(t[1], t[3]) - std::max(t[0], t[2])); }
};

struct Scene {
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkPhysicalDeviceProperties props{};
    VkDevice device{};
    uint32_t graphicsFamily{}, computeFamily{};
    VkQueue graphics{}, asyncCompute{};
    VkCommandPool gPool{}, cPool{};
    VkCommandBuffer hills{}, serialDust{}, parallelDust{}, combine{};
    VkImage terrain{};
    VkImageView view{};
    VkDeviceMemory terrainMemory{};
    VkRenderPass pass{};
    VkFramebuffer frame{};
    Buffer dust, readback;
    VkDescriptorSetLayout setLayout{};
    VkDescriptorPool descriptors{};
    VkDescriptorSet bindings{};
    VkPipelineLayout pipelineLayout{};
    VkPipeline drawPipeline{}, dustPipeline{}, mixPipeline{};
    VkQueryPool queries{};
    VkFence done{};
    VkSemaphore hillsReady{}, dustReady{};

    ~Scene() {
        if (device) {
            vkDestroyFence(device, done, nullptr);
            vkDestroySemaphore(device, hillsReady, nullptr);
            vkDestroySemaphore(device, dustReady, nullptr);
            vkDestroyCommandPool(device, gPool, nullptr);
            vkDestroyCommandPool(device, cPool, nullptr);
            vkDestroyQueryPool(device, queries, nullptr);
            vkDestroyPipeline(device, drawPipeline, nullptr);
            vkDestroyPipeline(device, dustPipeline, nullptr);
            vkDestroyPipeline(device, mixPipeline, nullptr);
            vkDestroyPipelineLayout(device, pipelineLayout, nullptr);
            vkDestroyDescriptorPool(device, descriptors, nullptr);
            vkDestroyDescriptorSetLayout(device, setLayout, nullptr);
            vkDestroyFramebuffer(device, frame, nullptr);
            vkDestroyRenderPass(device, pass, nullptr);
            vkDestroyImageView(device, view, nullptr);
            vkDestroyImage(device, terrain, nullptr);
            vkFreeMemory(device, terrainMemory, nullptr);
            for (auto b : {dust, readback}) {
                vkDestroyBuffer(device, b.handle, nullptr);
                vkFreeMemory(device, b.memory, nullptr);
            }
            vkDestroyDevice(device, nullptr);
        }
        if (instance) vkDestroyInstance(instance, nullptr);
    }

    bool select(VkPhysicalDevice candidate) {
        VkPhysicalDeviceProperties p;
        vkGetPhysicalDeviceProperties(candidate, &p);
        if (p.apiVersion < VK_API_VERSION_1_2 || !p.limits.timestampComputeAndGraphics) return false;
        if (p.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
            p.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)
            return false;
        uint32_t count = 0;
        VK(vkEnumerateDeviceExtensionProperties(candidate, nullptr, &count, nullptr));
        std::vector<VkExtensionProperties> extensions(count);
        VK(vkEnumerateDeviceExtensionProperties(candidate, nullptr, &count, extensions.data()));
        // Enabling calibrated timestamps puts queries from both families
        // in the same device time domain. We never compare host clock values.
        bool calibrated = false;
        for (const auto &e : extensions)
            calibrated |= !std::strcmp(e.extensionName, VK_EXT_CALIBRATED_TIMESTAMPS_EXTENSION_NAME);
        if (!calibrated) return false;
        vkGetPhysicalDeviceQueueFamilyProperties(candidate, &count, nullptr);
        std::vector<VkQueueFamilyProperties> families(count);
        vkGetPhysicalDeviceQueueFamilyProperties(candidate, &count, families.data());
        uint32_t g = count, c = count;
        for (uint32_t i = 0; i < count; ++i) {
            const auto &q = families[i];
            if (!q.queueCount || q.timestampValidBits != 64 || !(q.queueFlags & VK_QUEUE_COMPUTE_BIT))
                continue;
            if (q.queueFlags & VK_QUEUE_GRAPHICS_BIT) {
                if (g == count) g = i;
            } else if (c == count)
                c = i;
        }
        if (c == count || g == count) return false;
        gpu = candidate;
        graphicsFamily = g;
        computeFamily = c;
        props = p;
        return true;
    }

    void initDevice() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon Run / Async Compute";
        app.apiVersion = VK_API_VERSION_1_2;
        VkInstanceCreateInfo ic{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        ic.pApplicationInfo = &app;
        VK(vkCreateInstance(&ic, nullptr, &instance));
        uint32_t count = 0;
        VK(vkEnumeratePhysicalDevices(instance, &count, nullptr));
        std::vector<VkPhysicalDevice> devices(count);
        VK(vkEnumeratePhysicalDevices(instance, &count, devices.data()));
        for (auto candidate : devices)
            if (select(candidate) && props.deviceType == VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU) break;
        check(gpu, "A physical GPU with calibrated graphics and dedicated compute queues is required");
        float priority = 1.f;
        VkDeviceQueueCreateInfo q[2]{};
        for (auto &info : q) {
            info.sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO;
            info.queueCount = 1;
            info.pQueuePriorities = &priority;
        }
        q[0].queueFamilyIndex = graphicsFamily;
        q[1].queueFamilyIndex = computeFamily;
        const char *extension = VK_EXT_CALIBRATED_TIMESTAMPS_EXTENSION_NAME;
        VkDeviceCreateInfo dc{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        dc.queueCreateInfoCount = 2;
        dc.pQueueCreateInfos = q;
        dc.enabledExtensionCount = 1;
        dc.ppEnabledExtensionNames = &extension;
        VK(vkCreateDevice(gpu, &dc, nullptr, &device));
        vkGetDeviceQueue(device, graphicsFamily, 0, &graphics);
        vkGetDeviceQueue(device, computeFamily, 0, &asyncCompute);
    }

    VkDeviceMemory alloc(VkMemoryRequirements req, VkMemoryPropertyFlags flags) {
        VkPhysicalDeviceMemoryProperties memory;
        vkGetPhysicalDeviceMemoryProperties(gpu, &memory);
        for (uint32_t i = 0; i < memory.memoryTypeCount; ++i) {
            if ((req.memoryTypeBits & (1u << i)) &&
                (memory.memoryTypes[i].propertyFlags & flags) == flags) {
                VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
                info.allocationSize = req.size;
                info.memoryTypeIndex = i;
                VkDeviceMemory block;
                VK(vkAllocateMemory(device, &info, nullptr, &block));
                return block;
            }
        }
        throw std::runtime_error("No compatible Vulkan memory type");
    }

    void buffer(Buffer &out, uint32_t bytes, bool shared, VkMemoryPropertyFlags flags) {
        uint32_t families[] = {graphicsFamily, computeFamily};
        VkBufferCreateInfo info{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        info.size = bytes;
        info.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
        if (shared) {
            info.sharingMode = VK_SHARING_MODE_CONCURRENT;
            info.queueFamilyIndexCount = 2;
            info.pQueueFamilyIndices = families;
        }
        VK(vkCreateBuffer(device, &info, nullptr, &out.handle));
        VkMemoryRequirements req;
        vkGetBufferMemoryRequirements(device, out.handle, &req);
        out.memory = alloc(req, flags);
        VK(vkBindBufferMemory(device, out.handle, out.memory, 0));
    }

    void resources() {
        buffer(dust, pixels * 4, true, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
        buffer(readback, pixels * 8, false,
               VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
        VkImageCreateInfo im{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        im.imageType = VK_IMAGE_TYPE_2D;
        im.extent = {width, height, 1};
        im.mipLevels = im.arrayLayers = 1;
        im.samples = VK_SAMPLE_COUNT_1_BIT;
        im.format = format;
        im.usage = VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT | VK_IMAGE_USAGE_STORAGE_BIT;
        VK(vkCreateImage(device, &im, nullptr, &terrain));
        VkMemoryRequirements req;
        vkGetImageMemoryRequirements(device, terrain, &req);
        terrainMemory = alloc(req, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
        VK(vkBindImageMemory(device, terrain, terrainMemory, 0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image = terrain;
        vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
        vi.format = format;
        vi.subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
        VK(vkCreateImageView(device, &vi, nullptr, &view));

        VkAttachmentDescription attachment{};
        attachment.format = format;
        attachment.samples = VK_SAMPLE_COUNT_1_BIT;
        attachment.loadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
        attachment.storeOp = VK_ATTACHMENT_STORE_OP_STORE;
        attachment.stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
        attachment.stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
        attachment.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
        attachment.finalLayout = VK_IMAGE_LAYOUT_GENERAL;
        VkAttachmentReference color{0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
        VkSubpassDescription subpass{};
        subpass.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
        subpass.colorAttachmentCount = 1;
        subpass.pColorAttachments = &color;
        VkRenderPassCreateInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO};
        rp.attachmentCount = 1;
        rp.pAttachments = &attachment;
        rp.subpassCount = 1;
        rp.pSubpasses = &subpass;
        VK(vkCreateRenderPass(device, &rp, nullptr, &pass));
        VkFramebufferCreateInfo fb{VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
        fb.renderPass = pass;
        fb.attachmentCount = 1;
        fb.pAttachments = &view;
        fb.width = width;
        fb.height = height;
        fb.layers = 1;
        VK(vkCreateFramebuffer(device, &fb, nullptr, &frame));
    }

    void setupBindings() {
        const auto imageType = VK_DESCRIPTOR_TYPE_STORAGE_IMAGE;
        const auto bufferType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
        VkDescriptorSetLayoutBinding slots[3]{};
        for (uint32_t i = 0; i < 3; ++i)
            slots[i] = {i, i ? bufferType : imageType, 1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
        VkDescriptorSetLayoutCreateInfo sl{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        sl.bindingCount = 3;
        sl.pBindings = slots;
        VK(vkCreateDescriptorSetLayout(device, &sl, nullptr, &setLayout));
        VkDescriptorPoolSize sizes[] = {{imageType, 1}, {bufferType, 2}};
        VkDescriptorPoolCreateInfo pool{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        pool.maxSets = 1;
        pool.poolSizeCount = 2;
        pool.pPoolSizes = sizes;
        VK(vkCreateDescriptorPool(device, &pool, nullptr, &descriptors));
        VkDescriptorSetAllocateInfo sa{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        sa.descriptorPool = descriptors;
        sa.descriptorSetCount = 1;
        sa.pSetLayouts = &setLayout;
        VK(vkAllocateDescriptorSets(device, &sa, &bindings));
        VkDescriptorImageInfo im{VK_NULL_HANDLE, view, VK_IMAGE_LAYOUT_GENERAL};
        VkDescriptorBufferInfo buffers[] = {{dust.handle, 0, VK_WHOLE_SIZE},
                                            {readback.handle, 0, VK_WHOLE_SIZE}};
        VkWriteDescriptorSet writes[3]{};
        for (uint32_t i = 0; i < 3; ++i) {
            auto &w = writes[i];
            w.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
            w.dstSet = bindings;
            w.dstBinding = i;
            w.descriptorCount = 1;
            w.descriptorType = slots[i].descriptorType;
            if (i == 0)
                w.pImageInfo = &im;
            else
                w.pBufferInfo = &buffers[i - 1];
        }
        vkUpdateDescriptorSets(device, 3, writes, 0, nullptr);
        VkPipelineLayoutCreateInfo pl{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        pl.setLayoutCount = 1;
        pl.pSetLayouts = &setLayout;
        VK(vkCreatePipelineLayout(device, &pl, nullptr, &pipelineLayout));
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

    void pipelines() {
        VkComputePipelineCreateInfo cp{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
        cp.layout = pipelineLayout;
        auto makeCompute = [&](const char *name, VkPipeline &handle) {
            cp.stage = stage(name, VK_SHADER_STAGE_COMPUTE_BIT);
            VkResult result = vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &cp, nullptr, &handle);
            vkDestroyShaderModule(device, cp.stage.module, nullptr);
            VK(result);
        };
        makeCompute("dust.comp", dustPipeline);
        makeCompute("combine.comp", mixPipeline);
        VkPipelineShaderStageCreateInfo shaders[] = {stage("hills.vert", VK_SHADER_STAGE_VERTEX_BIT),
                                                     stage("hills.frag", VK_SHADER_STAGE_FRAGMENT_BIT)};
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

    void record(VkCommandPool pool, VkCommandBuffer &cmd, uint32_t start, VkPipeline pipeline) {
        VkCommandBufferAllocateInfo alloc{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        alloc.commandPool = pool;
        alloc.commandBufferCount = 1;
        VK(vkAllocateCommandBuffers(device, &alloc, &cmd));
        VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        VK(vkBeginCommandBuffer(cmd, &begin));
        // Each independent submission owns a disjoint pair of query slots.
        vkCmdResetQueryPool(cmd, queries, start, 2);
        vkCmdWriteTimestamp(cmd, top, queries, start);
        if (pipeline == drawPipeline) {
            VkRenderPassBeginInfo rp{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
            rp.renderPass = pass;
            rp.framebuffer = frame;
            rp.renderArea = {{0, 0}, {width, height}};
            vkCmdBeginRenderPass(cmd, &rp, VK_SUBPASS_CONTENTS_INLINE);
            vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, pipeline);
            vkCmdDraw(cmd, 3, 1, 0, 0);
            vkCmdEndRenderPass(cmd);
        } else {
            vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
            vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipelineLayout, 0, 1, &bindings, 0,
                                    nullptr);
            vkCmdDispatch(cmd, (width + 15) / 16, (height + 15) / 16, 1);
        }
        vkCmdWriteTimestamp(cmd, bottom, queries, start + 1);
        if (pipeline == mixPipeline) {
            VkMemoryBarrier read{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
            read.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT;
            read.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
            vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_PIPELINE_STAGE_HOST_BIT, 0,
                                 1, &read, 0, nullptr, 0, nullptr);
        }
        VK(vkEndCommandBuffer(cmd));
    }

    void commands() {
        VkSemaphoreCreateInfo sem{VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO};
        VK(vkCreateSemaphore(device, &sem, nullptr, &hillsReady));
        VK(vkCreateSemaphore(device, &sem, nullptr, &dustReady));
        VkFenceCreateInfo fence{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
        VK(vkCreateFence(device, &fence, nullptr, &done));
        VkQueryPoolCreateInfo query{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
        query.queryType = VK_QUERY_TYPE_TIMESTAMP;
        query.queryCount = 6;
        VK(vkCreateQueryPool(device, &query, nullptr, &queries));
        VkCommandPoolCreateInfo pool{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        pool.queueFamilyIndex = graphicsFamily;
        VK(vkCreateCommandPool(device, &pool, nullptr, &gPool));
        pool.queueFamilyIndex = computeFamily;
        VK(vkCreateCommandPool(device, &pool, nullptr, &cPool));
        record(gPool, hills, 0, drawPipeline);
        record(gPool, serialDust, 2, dustPipeline);
        record(cPool, parallelDust, 2, dustPipeline);
        record(gPool, combine, 4, mixPipeline);
    }

    void submit(VkQueue queue, VkCommandBuffer cmd, uint32_t count, const VkSemaphore *waits,
                VkSemaphore signal, VkFence fence = VK_NULL_HANDLE) {
        const VkPipelineStageFlags stages[] = {top, top};
        VkSubmitInfo info{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        info.commandBufferCount = 1;
        info.pCommandBuffers = &cmd;
        info.waitSemaphoreCount = count;
        info.pWaitSemaphores = waits;
        info.pWaitDstStageMask = stages;
        if (signal) {
            info.signalSemaphoreCount = 1;
            info.pSignalSemaphores = &signal;
        }
        VK(vkQueueSubmit(queue, 1, &info, fence));
    }

    Trace run(bool parallel) {
        VK(vkResetFences(device, 1, &done));
        submit(graphics, hills, 0, nullptr, hillsReady);
        if (parallel) {
            // No edge between the independent passes. The dependent pass
            // waits on both semaphores, including the cross-family write.
            submit(asyncCompute, parallelDust, 0, nullptr, dustReady);
            VkSemaphore waits[] = {hillsReady, dustReady};
            submit(graphics, combine, 2, waits, VK_NULL_HANDLE, done);
        } else {
            // Explicitly serialize even though all commands use one queue.
            submit(graphics, serialDust, 1, &hillsReady, dustReady);
            submit(graphics, combine, 1, &dustReady, VK_NULL_HANDLE, done);
        }
        VK(vkWaitForFences(device, 1, &done, VK_TRUE, 10000000000ull));
        uint64_t ticks[6];
        VK(vkGetQueryPoolResults(device, queries, 0, 6, sizeof(ticks), ticks, sizeof(uint64_t),
                                 VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT));
        auto base = std::min(ticks[0], ticks[2]);
        Trace shot;
        for (unsigned i = 0; i < 6; ++i) {
            check(ticks[i] >= base, "Timestamp predates both submissions");
            shot.t[i] = double(ticks[i] - base) * props.limits.timestampPeriod;
        }
        for (unsigned i = 0; i < 6; i += 2)
            check(shot.t[i] < shot.t[i + 1], "Empty GPU timestamp interval");
        check(shot.t[4] >= std::max(shot.t[1], shot.t[3]), "Combine ran before producers completed");
        check(parallel || shot.t[2] >= shot.t[1], "Serial queue dependency violated");
        return shot;
    }

    std::vector<uint32_t> image(uint32_t &changed) {
        void *mapped = nullptr;
        VK(vkMapMemory(device, readback.memory, 0, pixels * 8, 0, &mapped));
        const auto *src = static_cast<const uint32_t *>(mapped);
        std::vector<uint32_t> result(pixels);
        uint32_t opaque = 0, low = 255, high = 0;
        changed = 0;
        for (size_t i = 0; i < pixels; ++i) {
            result[i] = src[i * 2];
            auto original = src[i * 2 + 1];
            changed += original != result[i];
            opaque += (result[i] >> 24) == 255 && (original >> 24) == 255;
            low = std::min(low, original & 255u);
            high = std::max(high, original & 255u);
        }
        vkUnmapMemory(device, readback.memory);
        check(opaque == pixels && high - low > 120, "Missing landscape data");
        check(changed > pixels / 100 && changed < pixels, "Particle contributions missing or invalid");
        return result;
    }

    void measure(const std::string &folder) {
        initDevice();
        resources();
        setupBindings();
        pipelines();
        commands();
        std::array<std::vector<Trace>, 2> traces;
        std::array<std::vector<uint32_t>, 2> images;
        uint32_t changed = 0;
        // Interleave A/B pairs and alternate which goes first to reduce
        // warmup bias. The final readback is outside all timed intervals.
        for (int pair = 0; pair < warmups + samples; ++pair) {
            for (int position = 0; position < 2; ++position) {
                int side = (pair + position) % 2;
                Trace shot = run(side != 0);
                if (pair >= warmups) traces[side].push_back(shot);
                if (pair == warmups + samples - 1) images[side] = image(changed);
            }
        }
        VK(vkDeviceWaitIdle(device));
        check(images[0] == images[1], "Serial and independent queue pixels differ");
        std::ofstream report(folder + "/traces.tsv");
        report << std::setprecision(17);
        std::cout << "#229 " << props.deviceName << " graphics family " << graphicsFamily
                  << " compute family " << computeFamily << " timestamp period "
                  << props.limits.timestampPeriod << " ns, " << samples << " pairs after " << warmups
                  << " warmups, " << pixels << " matching pixels, " << changed << " changed by dust"
                  << std::fixed << std::setprecision(4);
        for (int side : {0, 1}) {
            std::ofstream raw(folder + "/side" + std::to_string(side) + ".rgba", std::ios::binary);
            raw.write(reinterpret_cast<const char *>(images[side].data()), pixels * 4);
            raw.close();
            check(raw.good(), "Cannot write pixels");
            std::vector<double> overlaps;
            for (const Trace &shot : traces[side]) {
                report << side;
                for (double t : shot.t)
                    report << '\t' << t;
                report << '\n';
                overlaps.push_back(shot.overlap());
            }
            auto ordered = traces[side];
            std::stable_sort(ordered.begin(), ordered.end(),
                             [](auto &a, auto &b) { return a.span() < b.span(); });
            std::sort(overlaps.begin(), overlaps.end());
            // Match Godot's first-in-capture-order tie break exactly.
            auto representative =
                *std::find_if(traces[side].begin(), traces[side].end(),
                              [&](const Trace &t) { return t.span() == ordered[samples / 2].span(); });
            std::cout << (side ? ", async" : ", serial") << " median span " << representative.span() / 1.e6
                      << " ms, overlap in that run " << representative.overlap() / 1.e6
                      << " ms, median overlap " << overlaps[samples / 2] / 1.e6 << " ms, overlapping runs "
                      << std::count_if(overlaps.begin(), overlaps.end(), [](double t) { return t > 0; });
        }
        report.close();
        check(report.good(), "Cannot write timestamps");
        std::cout << std::endl;
    }
};
} // namespace

int main(int argc, char **argv) {
    Scene scene;
    try {
        check(argc == 3 && std::string(argv[2]) == "229", "Usage: demo OUTPUT_FOLDER 229");
        scene.measure(argv[1]);
        return 0;
    } catch (const std::exception &e) {
        std::cerr << "#229 Vulkan error: " << e.what() << '\n';
        if (scene.device && vkDeviceWaitIdle(scene.device) != VK_SUCCESS)
            std::cerr << "#229 Vulkan device did not drain\n";
        return 1;
    }
}
