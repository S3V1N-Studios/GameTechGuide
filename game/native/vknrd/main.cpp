// Beacon Run 91. Drive the pinned NRD RELAX specular compute passes directly
// from Vulkan. No surface, window, presentation queue, or alternate renderer.
#include <vulkan/vulkan.h>
#include <NRD.h>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <deque>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
using namespace std;
constexpr uint32_t W = 576, H = 288, frames = 17, warmup = 24, interval = 5;
constexpr size_t bytes = W * H * 4;
constexpr nrd::Identifier id = 91;
constexpr VkImageSubresourceRange color{VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};
constexpr auto compute = VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT;

void require(bool ok, const string& why) {
    if (!ok) throw runtime_error(why);
}
void check(VkResult result, const char* call) {
    if (result != VK_SUCCESS) throw runtime_error(string(call) + " returned " + to_string(result));
}
void check(nrd::Result result, const char* call) {
    if (result != nrd::Result::SUCCESS) throw runtime_error(string(call) + " returned " + to_string(int(result)));
}
#define TRY(call) check((call), #call)

struct Camera {
    uint32_t tick;
    float eyeX, prevX;
    uint32_t checkReference;
};
struct Image {
    VkImage handle{};
    VkImageView view{};
    VkDeviceMemory memory{};
};
struct Buffer {
    VkBuffer handle{};
    VkDeviceMemory memory{};
    uint8_t* data{};
};
struct Pass {
    VkDescriptorSetLayout images{};
    VkPipelineLayout layout{};
    VkPipeline pipeline{};
    vector<VkDescriptorSetLayoutBinding> bindings;
};
struct Run {
    nrd::Instance* relax{};
    const nrd::LibraryDesc* lib = nrd::GetLibraryDesc();
    const nrd::InstanceDesc* plan{};
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkPhysicalDeviceProperties info{};
    VkPhysicalDeviceMemoryProperties memory{};
    VkDevice device{};
    VkQueue queue{};
    VkCommandPool pool{};
    VkCommandBuffer cmd{};
    VkDescriptorPool descriptors{};
    VkDescriptorSetLayout globals{};
    vector<VkSampler> samplers;
    uint32_t constantBinding{}, maxDispatches{};
    VkDeviceSize stride{};
    Buffer constants, readback;
    deque<Image> images;
    vector<Image*> permanent, transient;
    Image *mv{}, *normal{}, *depth{}, *noisy{}, *cleaned{}, *base{}, *reference{}, *a{}, *b{}, *checkImage{};
    Pass pier, resolve;
    vector<Pass> passes;
    unsigned dispatchCount{};
    vector<uint8_t> rawStream, cleanStream;
    double rawError{}, cleanError{};
    size_t checkedPixels{};

    ~Run() {
        if (device) {
            vkDeviceWaitIdle(device);
            vkDestroyCommandPool(device, pool, nullptr);
            vkDestroyDescriptorPool(device, descriptors, nullptr);
            auto destroy = [&](Pass& p) {
                vkDestroyPipeline(device, p.pipeline, nullptr);
                vkDestroyPipelineLayout(device, p.layout, nullptr);
                vkDestroyDescriptorSetLayout(device, p.images, nullptr);
            };
            destroy(pier);
            destroy(resolve);
            for (auto& p : passes) destroy(p);
            vkDestroyDescriptorSetLayout(device, globals, nullptr);
            for (auto s : samplers) vkDestroySampler(device, s, nullptr);
            for (auto& i : images) {
                vkDestroyImageView(device, i.view, nullptr);
                vkDestroyImage(device, i.handle, nullptr);
                vkFreeMemory(device, i.memory, nullptr);
            }
            for (auto* buf : {&constants, &readback}) {
                if (buf->data) vkUnmapMemory(device, buf->memory);
                vkDestroyBuffer(device, buf->handle, nullptr);
                vkFreeMemory(device, buf->memory, nullptr);
            }
            vkDestroyDevice(device, nullptr);
        }
        vkDestroyInstance(instance, nullptr);
        if (relax) nrd::DestroyInstance(*relax);
    }

    void init() {
        require(lib->versionMajor == 4 && lib->versionMinor == 18 && lib->versionBuild == 0 &&
                lib->normalEncoding == nrd::NormalEncoding::R10_G10_B10_A2_UNORM &&
                lib->roughnessEncoding == nrd::RoughnessEncoding::LINEAR, "Expected pinned NRD 4.18.0 and scene encodings");
        nrd::DenoiserDesc denoiser{id, nrd::Denoiser::RELAX_SPECULAR};
        nrd::InstanceCreationDesc create{};
        create.denoisers = &denoiser;
        create.denoisersNum = 1;
        TRY(nrd::CreateInstance(create, relax));
        nrd::RelaxSettings settings{};
        settings.specularPrepassBlurRadius = 10.f;
        settings.atrousIterationNum = 4;
        TRY(nrd::SetDenoiserSettings(*relax, id, &settings));
        plan = nrd::GetInstanceDesc(*relax);
        require(plan->resourcesSpaceIndex == 0 && plan->constantBufferAndSamplersSpaceIndex == 1, "Unexpected NRD register spaces");

        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.apiVersion = VK_API_VERSION_1_2;
        app.pApplicationName = "Pier 7";
        VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        ci.pApplicationInfo = &app;
        TRY(vkCreateInstance(&ci, nullptr, &instance));
        uint32_t count{};
        TRY(vkEnumeratePhysicalDevices(instance, &count, nullptr));
        vector<VkPhysicalDevice> devices(count);
        TRY(vkEnumeratePhysicalDevices(instance, &count, devices.data()));
        uint32_t family{};
        for (auto d : devices) {
            vkGetPhysicalDeviceProperties(d, &info);
            if (info.apiVersion < VK_API_VERSION_1_2 || (info.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
                info.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)) continue;
            vkGetPhysicalDeviceQueueFamilyProperties(d, &count, nullptr);
            vector<VkQueueFamilyProperties> families(count);
            vkGetPhysicalDeviceQueueFamilyProperties(d, &count, families.data());
            for (family = 0; family < count; ++family) {
                if (families[family].queueFlags & VK_QUEUE_COMPUTE_BIT) {
                    gpu = d;
                    break;
                }
            }
            if (gpu) break;
        }
        require(gpu, "No hardware Vulkan 1.2 compute device");
        vkGetPhysicalDeviceMemoryProperties(gpu, &memory);
        VkPhysicalDeviceFeatures features{};
        vkGetPhysicalDeviceFeatures(gpu, &features);
        require(features.shaderStorageImageExtendedFormats && features.shaderStorageImageWriteWithoutFormat,
                "Missing storage image support for NRD");
        float priority = .1f;
        VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        q.queueFamilyIndex = family;
        q.queueCount = 1;
        q.pQueuePriorities = &priority;
        VkDeviceCreateInfo dev{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        dev.pQueueCreateInfos = &q;
        dev.queueCreateInfoCount = 1;
        dev.pEnabledFeatures = &features;
        TRY(vkCreateDevice(gpu, &dev, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        VkCommandPoolCreateInfo cp{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        cp.queueFamilyIndex = family;
        TRY(vkCreateCommandPool(device, &cp, nullptr, &pool));
        VkCommandBufferAllocateInfo alloc{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        alloc.commandPool = pool;
        alloc.commandBufferCount = 1;
        TRY(vkAllocateCommandBuffers(device, &alloc, &cmd));
    }

    VkDeviceMemory allocate(VkMemoryRequirements req, VkMemoryPropertyFlags flags) {
        VkMemoryAllocateInfo alloc{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
        alloc.allocationSize = req.size;
        for (uint32_t index = 0; index < memory.memoryTypeCount; ++index) {
            if ((req.memoryTypeBits & (1u << index)) && (memory.memoryTypes[index].propertyFlags & flags) == flags) {
                alloc.memoryTypeIndex = index;
                VkDeviceMemory block;
                TRY(vkAllocateMemory(device, &alloc, nullptr, &block));
                return block;
            }
        }
        throw runtime_error("Missing required GPU memory type");
    }

    void buffer(Buffer& dst, VkDeviceSize size, VkBufferUsageFlags usage) {
        VkBufferCreateInfo ci{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        ci.size = size;
        ci.usage = usage;
        TRY(vkCreateBuffer(device, &ci, nullptr, &dst.handle));
        VkMemoryRequirements req;
        vkGetBufferMemoryRequirements(device, dst.handle, &req);
        dst.memory = allocate(req, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
        TRY(vkBindBufferMemory(device, dst.handle, dst.memory, 0));
        void* data;
        TRY(vkMapMemory(device, dst.memory, 0, size, 0, &data));
        dst.data = static_cast<uint8_t*>(data);
    }

    Image* image(VkFormat fmt, unsigned divisor = 1) {
        Image& i = images.emplace_back();
        VkImageCreateInfo ci{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        ci.format = fmt;
        ci.imageType = VK_IMAGE_TYPE_2D;
        ci.extent = {(W + divisor - 1) / divisor, (H + divisor - 1) / divisor, 1};
        ci.mipLevels = ci.arrayLayers = 1;
        ci.samples = VK_SAMPLE_COUNT_1_BIT;
        ci.usage = VK_IMAGE_USAGE_STORAGE_BIT | VK_IMAGE_USAGE_SAMPLED_BIT |
                   VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
        TRY(vkCreateImage(device, &ci, nullptr, &i.handle));
        VkMemoryRequirements req;
        vkGetImageMemoryRequirements(device, i.handle, &req);
        i.memory = allocate(req, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
        TRY(vkBindImageMemory(device, i.handle, i.memory, 0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image = i.handle;
        vi.format = fmt;
        vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
        vi.subresourceRange = color;
        TRY(vkCreateImageView(device, &vi, nullptr, &i.view));
        return &i;
    }

    static VkFormat format(nrd::Format fmt) {
        switch (fmt) {
            case nrd::Format::R8_UNORM: return VK_FORMAT_R8_UNORM;
            case nrd::Format::RGBA8_UNORM: return VK_FORMAT_R8G8B8A8_UNORM;
            case nrd::Format::R16_SFLOAT: return VK_FORMAT_R16_SFLOAT;
            case nrd::Format::R32_SFLOAT: return VK_FORMAT_R32_SFLOAT;
            case nrd::Format::RGBA16_SFLOAT: return VK_FORMAT_R16G16B16A16_SFLOAT;
            default: throw runtime_error("Unexpected RELAX pool format " + to_string(int(fmt)));
        }
    }

    void resources() {
        mv = image(VK_FORMAT_R16G16_SFLOAT);
        normal = image(VK_FORMAT_A2B10G10R10_UNORM_PACK32);
        depth = image(VK_FORMAT_R32_SFLOAT);
        noisy = image(VK_FORMAT_R16G16B16A16_SFLOAT);
        cleaned = image(VK_FORMAT_R16G16B16A16_SFLOAT);
        base = image(VK_FORMAT_R16G16B16A16_SFLOAT);
        reference = image(VK_FORMAT_R16G16B16A16_SFLOAT);
        a = image(VK_FORMAT_R8G8B8A8_UNORM);
        b = image(VK_FORMAT_R8G8B8A8_UNORM);
        checkImage = image(VK_FORMAT_R8G8B8A8_UNORM);
        auto createPool = [&](vector<Image*>& dst, const nrd::TextureDesc* textures, uint32_t size) {
            for (uint32_t i = 0; i < size; ++i)
                dst.push_back(image(format(textures[i].format), textures[i].downsampleFactor));
        };
        createPool(permanent, plan->permanentPool, plan->permanentPoolSize);
        createPool(transient, plan->transientPool, plan->transientPoolSize);

        auto limits = plan->descriptorPoolDesc;
        maxDispatches = limits.setsMaxNum;
        auto align = info.limits.minUniformBufferOffsetAlignment;
        stride = (plan->constantBufferMaxDataSize + align - 1) / align * align;
        buffer(constants, stride * maxDispatches, VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT);
        buffer(readback, 3 * bytes, VK_BUFFER_USAGE_TRANSFER_DST_BIT);
        VkDescriptorPoolSize sizes[] = {
            {VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER, maxDispatches},
            {VK_DESCRIPTOR_TYPE_SAMPLER, maxDispatches * plan->samplersNum},
            {VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE, limits.totalTexturesNum},
            {VK_DESCRIPTOR_TYPE_STORAGE_IMAGE, limits.totalStorageTexturesNum + 13}
        };
        VkDescriptorPoolCreateInfo ci{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        ci.poolSizeCount = 4;
        ci.pPoolSizes = sizes;
        ci.maxSets = 2 * maxDispatches + 2;
        TRY(vkCreateDescriptorPool(device, &ci, nullptr, &descriptors));
    }

    Image* resource(const nrd::ResourceDesc& r) const {
        using T = nrd::ResourceType;
        switch (r.type) {
            case T::IN_MV: return mv;
            case T::IN_NORMAL_ROUGHNESS: return normal;
            case T::IN_VIEWZ: return depth;
            case T::IN_SPEC_RADIANCE_HITDIST: return noisy;
            case T::OUT_SPEC_RADIANCE_HITDIST: return cleaned;
            case T::PERMANENT_POOL: return permanent.at(r.indexInPool);
            case T::TRANSIENT_POOL: return transient.at(r.indexInPool);
            default: throw runtime_error(string("Unexpected RELAX input ") + nrd::GetResourceTypeString(r.type));
        }
    }

    void setLayout(VkDescriptorSetLayout& dst, const vector<VkDescriptorSetLayoutBinding>& fields) {
        VkDescriptorSetLayoutCreateInfo create{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        create.bindingCount = fields.size();
        create.pBindings = fields.data();
        TRY(vkCreateDescriptorSetLayout(device, &create, nullptr, &dst));
    }

    void makePipeline(Pass& p, const vector<uint32_t>& words, bool sdk) {
        setLayout(p.images, p.bindings);
        VkDescriptorSetLayout layouts[] = {p.images, globals};
        VkPushConstantRange camera{VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(Camera)};
        VkPipelineLayoutCreateInfo layout{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        layout.setLayoutCount = sdk ? 2 : 1;
        layout.pSetLayouts = layouts;
        if (&p == &pier) {
            layout.pushConstantRangeCount = 1;
            layout.pPushConstantRanges = &camera;
        }
        TRY(vkCreatePipelineLayout(device, &layout, nullptr, &p.layout));
        VkShaderModuleCreateInfo mod{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        mod.codeSize = words.size() * 4;
        mod.pCode = words.data();
        VkShaderModule module;
        TRY(vkCreateShaderModule(device, &mod, nullptr, &module));
        VkComputePipelineCreateInfo shader{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
        shader.layout = p.layout;
        shader.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
        shader.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
        shader.stage.module = module;
        shader.stage.pName = sdk ? plan->shaderEntryPoint : "main";
        auto status = vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &shader, nullptr, &p.pipeline);
        vkDestroyShaderModule(device, module, nullptr);
        TRY(status);
    }

    void pipelines() {
        // Set 1 is common to the SDK passes. Immutable clamp samplers use the
        // register offsets of the installed SPIR-V build.
        const auto& offsets = lib->spirvBindingOffsets;
        samplers.resize(plan->samplersNum);
        vector<VkDescriptorSetLayoutBinding> fields;
        for (uint32_t i = 0; i < samplers.size(); ++i) {
            VkSamplerCreateInfo ci{VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO};
            ci.minFilter = ci.magFilter = plan->samplers[i] == nrd::Sampler::LINEAR_CLAMP ? VK_FILTER_LINEAR : VK_FILTER_NEAREST;
            ci.addressModeU = ci.addressModeV = ci.addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
            TRY(vkCreateSampler(device, &ci, nullptr, &samplers[i]));
            fields.push_back({offsets.samplerOffset + plan->samplersBaseRegisterIndex + i,
                              VK_DESCRIPTOR_TYPE_SAMPLER, 1, VK_SHADER_STAGE_COMPUTE_BIT, &samplers[i]});
        }
        constantBinding = offsets.constantBufferOffset + plan->constantBufferRegisterIndex;
        fields.push_back({constantBinding, VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER, 1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr});
        setLayout(globals, fields);
        passes.resize(plan->pipelinesNum);

        auto scene = [&](Pass& pass, const char* file, uint32_t count) {
            ifstream input(file, ios::binary | ios::ate);
            auto size = streamoff(input.tellg());
            require(input && size > 0 && size % 4 == 0, string("Missing or invalid shader ") + file);
            vector<uint32_t> words(size / 4);
            input.seekg(0);
            require(bool(input.read(reinterpret_cast<char*>(words.data()), size)), "Incomplete SPIR-V");
            for (uint32_t i = 0; i < count; ++i)
                pass.bindings.push_back({i, VK_DESCRIPTOR_TYPE_STORAGE_IMAGE, 1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr});
            makePipeline(pass, words, false);
        };
        scene(pier, "pier.comp.spv", 6);
        scene(resolve, "resolve.comp.spv", 7);
    }

    void sdkPipeline(Pass& pass, const nrd::DispatchDesc& dispatch) {
        auto shader = plan->pipelines[dispatch.pipelineIndex].computeShaderSPIRV;
        require(shader.bytecode && shader.size && shader.size % 4 == 0, "NRD requires embedded SPIR-V");
        vector<uint32_t> words(shader.size / 4);
        memcpy(words.data(), shader.bytecode, shader.size);
        uint32_t sampled = plan->resourcesBaseRegisterIndex + lib->spirvBindingOffsets.textureOffset;
        uint32_t storage = plan->resourcesBaseRegisterIndex + lib->spirvBindingOffsets.storageTextureAndBufferOffset;
        for (uint32_t i = 0; i < dispatch.resourcesNum; ++i) {
            bool read = dispatch.resources[i].descriptorType == nrd::DescriptorType::TEXTURE;
            pass.bindings.push_back({read ? sampled++ : storage++,
                read ? VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE : VK_DESCRIPTOR_TYPE_STORAGE_IMAGE,
                1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr});
        }
        makePipeline(pass, words, true);
    }

    static void sync(VkCommandBuffer cmd, VkPipelineStageFlags before, VkAccessFlags src,
                     VkPipelineStageFlags after, VkAccessFlags dst) {
        VkMemoryBarrier barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        barrier.srcAccessMask = src;
        barrier.dstAccessMask = dst;
        vkCmdPipelineBarrier(cmd, before, after, 0, 1, &barrier, 0, nullptr, 0, nullptr);
    }

    void execute(const Pass& pass, const vector<Image*>& inputs, uint32_t x, uint32_t y,
                 const Camera* camera = nullptr, const VkDescriptorBufferInfo* slice = nullptr) {
        require(pass.bindings.size() == inputs.size(), "Pipeline bindings do not match inputs");
        VkDescriptorSetLayout layouts[]{pass.images, globals};
        VkDescriptorSet sets[2]{};
        VkDescriptorSetAllocateInfo alloc{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        alloc.descriptorPool = descriptors;
        alloc.descriptorSetCount = slice ? 2 : 1;
        alloc.pSetLayouts = layouts;
        TRY(vkAllocateDescriptorSets(device, &alloc, sets));
        vector<VkDescriptorImageInfo> views(inputs.size());
        vector<VkWriteDescriptorSet> updates(inputs.size() + (slice ? 1 : 0));
        for (size_t i = 0; i < inputs.size(); ++i) {
            views[i].imageView = inputs[i]->view;
            views[i].imageLayout = VK_IMAGE_LAYOUT_GENERAL;
            auto& write = updates[i];
            write.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
            write.dstSet = sets[0];
            write.dstBinding = pass.bindings[i].binding;
            write.descriptorType = pass.bindings[i].descriptorType;
            write.descriptorCount = 1;
            write.pImageInfo = &views[i];
        }
        if (slice) {
            auto& write = updates.back();
            write.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
            write.dstSet = sets[1];
            write.dstBinding = constantBinding;
            write.descriptorType = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
            write.descriptorCount = 1;
            write.pBufferInfo = slice;
        }
        vkUpdateDescriptorSets(device, updates.size(), updates.data(), 0, nullptr);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pass.pipeline);
        vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pass.layout, 0, alloc.descriptorSetCount, sets, 0, nullptr);
        if (camera) vkCmdPushConstants(cmd, pass.layout, VK_SHADER_STAGE_COMPUTE_BIT, 0, sizeof(Camera), camera);
        vkCmdDispatch(cmd, x, y, 1);
        sync(cmd, compute, VK_ACCESS_SHADER_WRITE_BIT, compute, VK_ACCESS_SHADER_READ_BIT | VK_ACCESS_SHADER_WRITE_BIT);
    }

    void denoise(const Camera& camera) {
        nrd::CommonSettings c{};
        // Column-major +Z perspective, matching the rays and UV motion in pier.comp.
        for (auto* m : {c.viewToClipMatrix, c.viewToClipMatrixPrev}) {
            m[0] = 1; m[5] = 2; m[10] = 100.f / 99.9f; m[11] = 1; m[14] = -.1f * m[10];
        }
        for (auto* m : {c.worldToViewMatrix, c.worldToViewMatrixPrev}) {
            m[0] = m[5] = m[10] = m[15] = 1;
            m[13] = -.96f;
        }
        c.worldToViewMatrix[12] = -camera.eyeX;
        c.worldToViewMatrixPrev[12] = -camera.prevX;
        for (auto* size : {c.resourceSize, c.resourceSizePrev, c.rectSize, c.rectSizePrev}) {
            size[0] = W;
            size[1] = H;
        }
        c.frameIndex = camera.tick;
        c.timeDeltaBetweenFrames = 1000.f / 60;
        c.denoisingRange = 100.f;
        c.accumulationMode = camera.tick ? nrd::AccumulationMode::CONTINUE : nrd::AccumulationMode::RESTART;
        TRY(nrd::SetCommonSettings(*relax, c));
        uint32_t count{};
        const nrd::DispatchDesc* list{};
        TRY(nrd::GetComputeDispatches(*relax, &id, 1, list, count));
        require(count && count <= maxDispatches, "Unexpected NRD dispatch count");
        bool writesOutput = false;
        for (uint32_t i = 0; i < count; ++i) {
            const auto& d = list[i];
            auto& pass = passes.at(d.pipelineIndex);
            if (!pass.pipeline) sdkPipeline(pass, d);
            vector<Image*> bound;
            for (uint32_t j = 0; j < d.resourcesNum; ++j) {
                auto* img = resource(d.resources[j]);
                bound.push_back(img);
                if (img == cleaned && d.resources[j].descriptorType == nrd::DescriptorType::STORAGE_TEXTURE)
                    writesOutput = true;
            }
            // Each dispatch keeps its constants until this command buffer finishes.
            VkDescriptorBufferInfo slice{constants.handle, i * stride, plan->constantBufferMaxDataSize};
            require(d.constantBufferDataSize <= slice.range, "Oversized NRD constants");
            if (d.constantBufferDataSize)
                memcpy(constants.data + slice.offset, d.constantBufferData, d.constantBufferDataSize);
            execute(pass, bound, d.gridWidth, d.gridHeight, nullptr, &slice);
        }
        require(writesOutput, "No NRD output dispatch");
        dispatchCount += count;
    }

    void clearHistory() {
        VkClearColorValue zero{};
        for (auto& i : images) {
            VkImageMemoryBarrier change{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
            change.oldLayout = VK_IMAGE_LAYOUT_UNDEFINED;
            change.newLayout = VK_IMAGE_LAYOUT_GENERAL;
            change.dstAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
            change.srcQueueFamilyIndex = change.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
            change.image = i.handle;
            change.subresourceRange = color;
            vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT,
                                 0, 0, nullptr, 0, nullptr, 1, &change);
            vkCmdClearColorImage(cmd, i.handle, VK_IMAGE_LAYOUT_GENERAL, &zero, 1, &color);
        }
        sync(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_ACCESS_TRANSFER_WRITE_BIT, compute,
             VK_ACCESS_SHADER_READ_BIT | VK_ACCESS_SHADER_WRITE_BIT);
    }

    void capture() {
        execute(resolve, {base, noisy, cleaned, reference, a, b, checkImage}, W / 8, H / 8);
        sync(cmd, compute, VK_ACCESS_SHADER_WRITE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_ACCESS_TRANSFER_READ_BIT);
        VkBufferImageCopy copy{};
        copy.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1};
        copy.imageExtent = {W, H, 1};
        for (auto* img : {a, b, checkImage}) {
            vkCmdCopyImageToBuffer(cmd, img->handle, VK_IMAGE_LAYOUT_GENERAL, readback.handle, 1, &copy);
            copy.bufferOffset += bytes;
        }
        sync(cmd, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_ACCESS_TRANSFER_WRITE_BIT,
             VK_PIPELINE_STAGE_HOST_BIT, VK_ACCESS_HOST_READ_BIT);
    }

    void validate() {
        const uint8_t* raw = readback.data;
        const uint8_t* clean = raw + bytes;
        const uint8_t* target = clean + bytes;
        require(!memcmp(raw, clean, bytes / 2), "The unreflected scene changed between panels");
        if (!rawStream.empty())
            require(memcmp(raw, rawStream.data() + rawStream.size() - bytes, bytes / 2), "Camera did not move");
        size_t samples{};
        double errorA{}, errorB{};
        for (size_t i = 0; i < bytes; i += 4) {
            if (raw[i+3] != 255 || clean[i+3] != 255)
                throw runtime_error("Invalid radiance at pixel " + to_string(i / 4));
            if (target[i+3] != 255) continue;
            ++samples;
            for (size_t k = i; k < i + 3; ++k) {
                int da = raw[k] - target[k], db = clean[k] - target[k];
                errorA += da * da;
                errorB += db * db;
            }
        }
        require(samples > 2500 && errorA > samples * 300 && errorB < errorA,
                "Reflection check failed, samples " + to_string(samples) + " SSE " + to_string(errorA) + " / " + to_string(errorB));
        checkedPixels += samples;
        rawError += errorA;
        cleanError += errorB;
        rawStream.insert(rawStream.end(), raw, raw + bytes);
        cleanStream.insert(cleanStream.end(), clean, clean + bytes);
    }

    void run(const filesystem::path& folder) {
        init();
        resources();
        pipelines();
        rawStream.reserve(bytes * frames);
        cleanStream.reserve(bytes * frames);
        auto eye = [](int t) { return -.84f * cosf((t - float(warmup)) * 3.14159265f / ((frames - 1) * interval)); };
        constexpr unsigned ticks = warmup + (frames - 1) * interval + 1;
        for (uint32_t tick = 0; tick < ticks; ++tick) {
            bool save = tick >= warmup && (tick - warmup) % interval == 0;
            Camera camera{tick, eye(tick), eye(tick ? tick - 1 : tick), uint32_t(save)};
            TRY(vkResetCommandPool(device, pool, 0));
            TRY(vkResetDescriptorPool(device, descriptors, 0));
            VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
            begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
            TRY(vkBeginCommandBuffer(cmd, &begin));
            if (!tick) clearHistory();
            execute(pier, {mv, normal, depth, noisy, base, reference}, W / 8, H / 8, &camera);
            denoise(camera);
            if (save) capture();
            TRY(vkEndCommandBuffer(cmd));
            VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
            submit.commandBufferCount = 1;
            submit.pCommandBuffers = &cmd;
            TRY(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
            TRY(vkQueueWaitIdle(queue));
            if (save) validate();
        }

        double rawRms = sqrt(rawError / (3 * checkedPixels)), cleanRms = sqrt(cleanError / (3 * checkedPixels));
        cout << "NRD 4.18.0 RELAX_SPECULAR on " << info.deviceName << ", " << dispatchCount
             << " SDK dispatches over " << ticks << " ticks at 60 Hz, " << warmup << " warmup ticks, "
             << frames << " frames at 12 fps. Display RGB RMSE against 64-ray checks at "
             << checkedPixels << " wet-floor pixels, noisy " << rawRms << ", RELAX " << cleanRms << '\n';
        require(cleanRms < .7 * rawRms, "Insufficient error reduction");
        auto write = [&](const char* name, const vector<uint8_t>& stream) {
            require(stream.size() == bytes * frames, "Incomplete frame sequence");
            ofstream output(folder / name, ios::binary);
            output.write(reinterpret_cast<const char*>(stream.data()), stream.size());
            output.close();
            require(bool(output), string("Failed writing ") + name);
        };
        write("a.rgba", rawStream);
        write("b.rgba", cleanStream);
    }
};
}

int main(int argc, char** argv) {
    try {
        require(argc == 3 && string(argv[2]) == "91", "Usage: demo OUTPUT_FOLDER 91");
        Run app;
        app.run(argv[1]);
        return 0;
    } catch (const exception& e) {
        cerr << "NRD capture failed: " << e.what() << '\n';
        return 1;
    }
}
