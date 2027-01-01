// Beacon Run 289. A single Vulkan offscreen render feeds both scalers.
// The runtime checks the actual GPU readbacks before exposing either image.
#include <vulkan/vulkan.h>
#include "NIS_Config.h"
#include <array>
#include <cstddef>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
using std::string;
using std::runtime_error;
namespace fs = std::filesystem;

constexpr uint32_t srcW = 288, srcH = 144, dstW = 576, dstH = 288;
constexpr float sharpness = 0.75f;
constexpr size_t srcBytes = 4 * srcW * srcH, dstBytes = 4 * dstW * dstH;
constexpr size_t scaleOffset = sizeof(NISConfig);
constexpr size_t usmOffset = scaleOffset + sizeof(coef_scale);
constexpr size_t uploadBytes = usmOffset + sizeof(coef_usm);
static_assert(offsetof(NISConfig, kScaleX) == 48 && offsetof(NISConfig, reserved1) == 108);
static_assert(kPhaseCount == 64 && kFilterSize == 8 && sizeof(float) == 4);
static_assert(dstW == srcW*2 && dstH == srcH*2 && dstW%32 == 0 && dstH%24 == 0);
static_assert(NISOptimizer().GetOptimalBlockWidth() == 32);
static_assert(NISOptimizer().GetOptimalBlockHeight() == 24);
static_assert(NISOptimizer().GetOptimalThreadGroupSize() == 128);

void require(bool ok, const string& why) {
    if (!ok) throw runtime_error(why);
}
void check(VkResult result, const char* call) {
    if (result != VK_SUCCESS)
        throw runtime_error(string(call) + " returned Vulkan result " + std::to_string(result));
}
#define VK_TRY(call) check((call), #call)

struct Buffer {
    VkBuffer handle{};
    VkDeviceMemory memory{};
    uint8_t* bytes{};
};
struct Image {
    VkImage handle{};
    VkImageView view{};
    VkDeviceMemory memory{};
    VkExtent3D extent{};
    VkImageLayout layout = VK_IMAGE_LAYOUT_UNDEFINED;
};
constexpr VkImageSubresourceRange allColor{VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1};

struct Run {
    VkInstance instance{};
    VkPhysicalDevice physical{};
    VkPhysicalDeviceMemoryProperties heaps{};
    uint32_t family{};
    string deviceName;
    VkDevice device{};
    VkQueue queue{};
    VkCommandPool pool{};
    VkCommandBuffer cmd{};
    VkDescriptorSetLayout setLayout{};
    VkDescriptorPool descriptors{};
    VkDescriptorSet set{};
    VkPipelineLayout layout{};
    VkSampler sampler{};
    VkPipeline render{}, linear{}, nis{};
    Buffer upload, readback;
    Image source, plain, scaled, kernel, sharpening;

    ~Run() {
        if (device) {
            vkDestroyCommandPool(device, pool, nullptr);
            for (auto pipe : {render, linear, nis}) vkDestroyPipeline(device, pipe, nullptr);
            vkDestroyPipelineLayout(device, layout, nullptr);
            vkDestroyDescriptorPool(device, descriptors, nullptr);
            vkDestroyDescriptorSetLayout(device, setLayout, nullptr);
            vkDestroySampler(device, sampler, nullptr);
            for (auto* i : {&source, &plain, &scaled, &kernel, &sharpening}) {
                vkDestroyImageView(device, i->view, nullptr);
                vkDestroyImage(device, i->handle, nullptr);
                vkFreeMemory(device, i->memory, nullptr);
            }
            for (auto* b : {&upload, &readback}) {
                if (b->bytes) vkUnmapMemory(device, b->memory);
                vkDestroyBuffer(device, b->handle, nullptr);
                vkFreeMemory(device, b->memory, nullptr);
            }
            vkDestroyDevice(device, nullptr);
        }
        if (instance) vkDestroyInstance(instance, nullptr);
    }

    void start() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon Run - NVIDIA Image Scaling";
        app.apiVersion = VK_API_VERSION_1_2;
        VkInstanceCreateInfo info{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        info.pApplicationInfo = &app;
        VK_TRY(vkCreateInstance(&info, nullptr, &instance));

        uint32_t n = 0;
        VK_TRY(vkEnumeratePhysicalDevices(instance, &n, nullptr));
        std::vector<VkPhysicalDevice> gpus(n);
        VK_TRY(vkEnumeratePhysicalDevices(instance, &n, gpus.data()));
        // Shared memory in the full precision NVScaler build, including its
        // luminance tile, two coefficient banks and edge direction map.
        constexpr size_t shared = 4 * (38*30 + 2*64*6 + 4*34*26);
        for (auto gpu : gpus) {
            VkPhysicalDeviceProperties p;
            vkGetPhysicalDeviceProperties(gpu, &p);
            if (p.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
                p.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU) continue;
            if (p.apiVersion < VK_API_VERSION_1_2 || p.limits.maxComputeSharedMemorySize < shared)
                continue;
            uint32_t count = 0;
            vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, nullptr);
            std::vector<VkQueueFamilyProperties> families(count);
            vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, families.data());
            for (uint32_t q = 0; q < count; ++q) {
                if (!(families[q].queueFlags & VK_QUEUE_COMPUTE_BIT)) continue;
                physical = gpu;
                family = q;
                deviceName = p.deviceName;
                break;
            }
            if (physical) break;
        }
        require(physical, "A physical Vulkan 1.2 compute GPU with enough shared memory is required.");
        vkGetPhysicalDeviceMemoryProperties(physical, &heaps);
        float priority = 1.f;
        VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        qi.queueFamilyIndex = family;
        qi.queueCount = 1;
        qi.pQueuePriorities = &priority;
        VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        di.queueCreateInfoCount = 1;
        di.pQueueCreateInfos = &qi;
        VK_TRY(vkCreateDevice(physical, &di, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        pi.queueFamilyIndex = family;
        VK_TRY(vkCreateCommandPool(device, &pi, nullptr, &pool));
        VkCommandBufferAllocateInfo ci{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        ci.commandPool = pool;
        ci.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
        ci.commandBufferCount = 1;
        VK_TRY(vkAllocateCommandBuffers(device, &ci, &cmd));
    }

    void allocate(VkMemoryRequirements req, VkMemoryPropertyFlags flags, VkDeviceMemory& memory) {
        VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
        ai.allocationSize = req.size;
        for (uint32_t i = 0; i < heaps.memoryTypeCount; ++i) {
            if (!(req.memoryTypeBits & (1u << i))) continue;
            if ((heaps.memoryTypes[i].propertyFlags & flags) != flags) continue;
            ai.memoryTypeIndex = i;
            VK_TRY(vkAllocateMemory(device, &ai, nullptr, &memory));
            return;
        }
        throw runtime_error("No memory type supports the requested Vulkan resource.");
    }

    void buffer(Buffer& b, VkDeviceSize size, VkBufferUsageFlags usage) {
        VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        bi.usage = usage;
        bi.size = size;
        VK_TRY(vkCreateBuffer(device, &bi, nullptr, &b.handle));
        VkMemoryRequirements req;
        vkGetBufferMemoryRequirements(device, b.handle, &req);
        allocate(req, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT,
                 b.memory);
        VK_TRY(vkBindBufferMemory(device, b.handle, b.memory, 0));
        void* mapped = nullptr;
        VK_TRY(vkMapMemory(device, b.memory, 0, size, 0, &mapped));
        b.bytes = static_cast<uint8_t*>(mapped);
    }

    void image(Image& img, uint32_t width, uint32_t height, VkFormat format,
               VkImageUsageFlags usage) {
        VkFormatProperties props;
        vkGetPhysicalDeviceFormatProperties(physical, format, &props);
        VkFormatFeatureFlags flags = 0;
        if (usage & VK_IMAGE_USAGE_STORAGE_BIT) flags |= VK_FORMAT_FEATURE_STORAGE_IMAGE_BIT;
        if (usage & VK_IMAGE_USAGE_SAMPLED_BIT)
            flags |= VK_FORMAT_FEATURE_SAMPLED_IMAGE_BIT | VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_LINEAR_BIT;
        if (usage & VK_IMAGE_USAGE_TRANSFER_SRC_BIT) flags |= VK_FORMAT_FEATURE_TRANSFER_SRC_BIT;
        if (usage & VK_IMAGE_USAGE_TRANSFER_DST_BIT) flags |= VK_FORMAT_FEATURE_TRANSFER_DST_BIT;
        require((props.optimalTilingFeatures & flags) == flags, "GPU lacks the required NIS texture format.");
        img.extent = {width, height, 1};
        VkImageCreateInfo ii{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        ii.imageType = VK_IMAGE_TYPE_2D;
        ii.format = format;
        ii.extent = img.extent;
        ii.mipLevels = ii.arrayLayers = 1;
        ii.samples = VK_SAMPLE_COUNT_1_BIT;
        ii.tiling = VK_IMAGE_TILING_OPTIMAL;
        ii.usage = usage;
        VK_TRY(vkCreateImage(device, &ii, nullptr, &img.handle));
        VkMemoryRequirements req;
        vkGetImageMemoryRequirements(device, img.handle, &req);
        allocate(req, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT, img.memory);
        VK_TRY(vkBindImageMemory(device, img.handle, img.memory, 0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image = img.handle;
        vi.viewType = VK_IMAGE_VIEW_TYPE_2D;
        vi.format = format;
        vi.subresourceRange = allColor;
        VK_TRY(vkCreateImageView(device, &vi, nullptr, &img.view));
    }

    void resources() {
        NISConfig config{};
        require(NVScalerUpdateConfig(config, sharpness, 0, 0, srcW, srcH, srcW, srcH,
                                     0, 0, dstW, dstH, dstW, dstH, NISHDRMode::None),
                "NVScalerUpdateConfig rejected the viewport.");
        buffer(upload, uploadBytes, VK_BUFFER_USAGE_TRANSFER_SRC_BIT | VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT);
        buffer(readback, srcBytes+2*dstBytes, VK_BUFFER_USAGE_TRANSFER_DST_BIT);
        std::memcpy(upload.bytes, &config, sizeof(config));
        std::memcpy(upload.bytes+scaleOffset, coef_scale, sizeof(coef_scale));
        std::memcpy(upload.bytes+usmOffset, coef_usm, sizeof(coef_usm));

        constexpr auto io = VK_IMAGE_USAGE_STORAGE_BIT | VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
        image(source, srcW, srcH, VK_FORMAT_R8G8B8A8_UNORM, io | VK_IMAGE_USAGE_SAMPLED_BIT);
        for (auto* im : {&plain, &scaled}) image(*im, dstW, dstH, VK_FORMAT_R8G8B8A8_UNORM, io);
        // Each phase occupies two RGBA32F texels (six weights plus padding).
        for (auto* im : {&kernel, &sharpening})
            image(*im, kFilterSize/4, kPhaseCount, VK_FORMAT_R32G32B32A32_SFLOAT,
                  VK_IMAGE_USAGE_TRANSFER_DST_BIT | VK_IMAGE_USAGE_SAMPLED_BIT);
        VkSamplerCreateInfo si{VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO};
        si.minFilter = si.magFilter = VK_FILTER_LINEAR;
        si.addressModeU = si.addressModeV = si.addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
        VK_TRY(vkCreateSampler(device, &si, nullptr, &sampler));
    }

    void bindings() {
        // 0-5 follow the SDK. Binding 6 renders into the exact image sampled
        // at 2, and 7 is the bilinear comparison target.
        constexpr VkDescriptorType uniformBuffer = VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
        constexpr VkDescriptorType sample = VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE;
        constexpr VkDescriptorType store = VK_DESCRIPTOR_TYPE_STORAGE_IMAGE;
        constexpr std::array<VkDescriptorType, 8> types{
            uniformBuffer, VK_DESCRIPTOR_TYPE_SAMPLER, sample, store, sample, sample, store, store};
        std::array<VkDescriptorSetLayoutBinding, 8> entries{};
        for (uint32_t i = 0; i < entries.size(); ++i)
            entries[i] = {i, types[i], 1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
        VkDescriptorSetLayoutCreateInfo si{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        si.bindingCount = entries.size();
        si.pBindings = entries.data();
        VK_TRY(vkCreateDescriptorSetLayout(device, &si, nullptr, &setLayout));
        const VkDescriptorPoolSize sizes[] = {
            {uniformBuffer,1}, {VK_DESCRIPTOR_TYPE_SAMPLER,1}, {sample,3}, {store,3}};
        VkDescriptorPoolCreateInfo pi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        pi.poolSizeCount = 4;
        pi.pPoolSizes = sizes;
        pi.maxSets = 1;
        VK_TRY(vkCreateDescriptorPool(device, &pi, nullptr, &descriptors));
        VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        ai.descriptorPool = descriptors;
        ai.descriptorSetCount = 1;
        ai.pSetLayouts = &setLayout;
        VK_TRY(vkAllocateDescriptorSets(device, &ai, &set));
        VkDescriptorBufferInfo input{upload.handle, 0, sizeof(NISConfig)};
        constexpr auto general = VK_IMAGE_LAYOUT_GENERAL;
        constexpr auto ro = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
        VkDescriptorImageInfo textures[8] = {
            {}, {sampler, VK_NULL_HANDLE, VK_IMAGE_LAYOUT_UNDEFINED},
            {VK_NULL_HANDLE, source.view, general}, {VK_NULL_HANDLE, scaled.view, general},
            {VK_NULL_HANDLE, kernel.view, ro}, {VK_NULL_HANDLE, sharpening.view, ro},
            {VK_NULL_HANDLE, source.view, general}, {VK_NULL_HANDLE, plain.view, general}};
        std::array<VkWriteDescriptorSet, 8> writes{};
        for (uint32_t i = 0; i < writes.size(); ++i) {
            auto& w = writes[i];
            w.sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
            w.dstSet = set;
            w.dstBinding = i;
            w.descriptorType = types[i];
            w.descriptorCount = 1;
            if (i == 0) w.pBufferInfo = &input;
            else w.pImageInfo = &textures[i];
        }
        vkUpdateDescriptorSets(device, writes.size(), writes.data(), 0, nullptr);
        VkPipelineLayoutCreateInfo li{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        li.setLayoutCount = 1;
        li.pSetLayouts = &setLayout;
        VK_TRY(vkCreatePipelineLayout(device, &li, nullptr, &layout));
    }

    void pipeline(const string& path, VkPipeline& result) {
        std::ifstream file(path, std::ios::binary | std::ios::ate);
        const auto size = static_cast<std::streamoff>(file.tellg());
        require(size > 0 && size % 4 == 0, "Bad SPIR-V file " + path);
        std::vector<uint32_t> words(size/4);
        file.seekg(0);
        require(bool(file.read(reinterpret_cast<char*>(words.data()), size)), "Could not read " + path);
        VkShaderModuleCreateInfo sm{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        sm.codeSize = size;
        sm.pCode = words.data();
        VkShaderModule module{};
        VK_TRY(vkCreateShaderModule(device, &sm, nullptr, &module));
        VkComputePipelineCreateInfo ci{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
        ci.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
        ci.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
        ci.stage.module = module;
        ci.stage.pName = "main";
        ci.layout = layout;
        auto status = vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &ci, nullptr, &result);
        vkDestroyShaderModule(device, module, nullptr);
        check(status, path.c_str());
    }

    void barrier(Image& i, VkImageLayout next, VkPipelineStageFlags before, VkAccessFlags src,
                 VkPipelineStageFlags after, VkAccessFlags dst) {
        VkImageMemoryBarrier b{VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER};
        b.oldLayout = i.layout;
        b.newLayout = next;
        b.srcQueueFamilyIndex = b.dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
        b.image = i.handle;
        b.subresourceRange = allColor;
        b.srcAccessMask = src;
        b.dstAccessMask = dst;
        vkCmdPipelineBarrier(cmd, before, after, 0, 0, nullptr, 0, nullptr, 1, &b);
        i.layout = next;
    }

    void transfer(Image& img, VkDeviceSize offset, bool toGPU) {
        VkBufferImageCopy region{};
        region.bufferOffset = offset;
        region.imageSubresource = {VK_IMAGE_ASPECT_COLOR_BIT,0,0,1};
        region.imageExtent = img.extent;
        if (toGPU)
            vkCmdCopyBufferToImage(cmd, upload.handle, img.handle, img.layout, 1, &region);
        else
            vkCmdCopyImageToBuffer(cmd, img.handle, img.layout, readback.handle, 1, &region);
    }

    void dispatch(VkPipeline pipe, uint32_t x, uint32_t y) {
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipe);
        vkCmdDispatch(cmd, x, y, 1);
    }

    void execute() {
        start();
        resources();
        bindings();
        pipeline("pier.comp.spv", render);
        pipeline("bilinear.comp.spv", linear);
        pipeline("nis.comp.spv", nis);
        constexpr auto begin = VK_PIPELINE_STAGE_TOP_OF_PIPE_BIT;
        constexpr auto compute = VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT;
        constexpr auto copy = VK_PIPELINE_STAGE_TRANSFER_BIT;
        constexpr auto write = VK_ACCESS_SHADER_WRITE_BIT;
        constexpr auto read = VK_ACCESS_SHADER_READ_BIT;
        VkCommandBufferBeginInfo info{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        info.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        VK_TRY(vkBeginCommandBuffer(cmd, &info));
        for (auto* i : {&kernel, &sharpening}) {
            barrier(*i, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, begin, 0, copy, VK_ACCESS_TRANSFER_WRITE_BIT);
            transfer(*i, i == &kernel ? scaleOffset : usmOffset, true);
            barrier(*i, VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL, copy, VK_ACCESS_TRANSFER_WRITE_BIT,
                    compute, read);
        }
        for (auto* i : {&source, &plain, &scaled})
            barrier(*i, VK_IMAGE_LAYOUT_GENERAL, begin, 0, compute, write);
        vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, layout, 0, 1, &set, 0, nullptr);
        dispatch(render, srcW/8, srcH/8);
        barrier(source, VK_IMAGE_LAYOUT_GENERAL, compute, write, compute, read);
        dispatch(linear, dstW/8, dstH/8);
        dispatch(nis, dstW/32, dstH/24);
        for (auto* i : {&source, &plain, &scaled})
            barrier(*i, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, compute, write | read, copy,
                    VK_ACCESS_TRANSFER_READ_BIT);
        transfer(source, 0, false);
        transfer(plain, srcBytes, false);
        transfer(scaled, srcBytes + dstBytes, false);
        VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        host.srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
        host.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, copy, VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &host, 0, nullptr, 0, nullptr);
        VK_TRY(vkEndCommandBuffer(cmd));
        VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        submit.commandBufferCount = 1;
        submit.pCommandBuffers = &cmd;
        VK_TRY(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
        VK_TRY(vkQueueWaitIdle(queue));
    }
};

void save(const fs::path& name, const uint8_t* pixels) {
    std::ofstream out(name, std::ios::binary);
    out.write(reinterpret_cast<const char*>(pixels), dstBytes);
    out.close();
    require(bool(out), "Failed to write " + name.string());
}

// Recompute the exact quarter-texel sample positions for 2x linear sampling.
// For SDR, NVScaler changes luminance with a common RGB offset before clamping.
// Verify both properties and that edges actually change in the magnified crop.
void verify(const Run& run, const fs::path& output) {
    const auto* src = run.readback.bytes;
    const auto* a = src + srcBytes;
    const auto* b = a + dstBytes;
    int changed = 0, cropChanged = 0, maxError = 0;
    uint64_t energyA = 0, energyB = 0;
    for (int y = 0; y < int(dstH); ++y) {
        int v = std::clamp(2*y-1, 0, int(4*(srcH-1)));
        int y0 = v/4, y1 = std::min(y0+1, int(srcH-1)), fy = v%4;
        for (int x = 0; x < int(dstW); ++x) {
            int u = std::clamp(2*x-1, 0, int(4*(srcW-1)));
            int x0 = u/4, x1 = std::min(x0+1, int(srcW-1)), fx = u%4;
            const size_t pos = 4*(y*dstW+x);
            require(a[pos+3] == 255 && b[pos+3] == 255, "Incomplete scaler output.");
            int biggest = 0, lo = 256, hi = -256;
            for (int k = 0; k < 3; ++k) {
                auto at = [&](int tx, int ty) { return src[4*(ty*srcW+tx)+k]; };
                int top = (4-fx)*at(x0,y0)+fx*at(x1,y0);
                int bottom = (4-fx)*at(x0,y1)+fx*at(x1,y1);
                int expected = ((4-fy)*top+fy*bottom+8)/16;
                maxError = std::max(maxError, std::abs(a[pos+k]-expected));
                const int delta = b[pos+k]-a[pos+k];
                biggest = std::max(biggest,std::abs(delta));
                if (b[pos+k] > 0 && b[pos+k] < 255) {
                    lo = std::min(lo,delta);
                    hi = std::max(hi,delta);
                }
            }
            require(hi-lo <= 2, "Unexpected NVScaler chroma difference.");
            changed += biggest >= 4;
            if (x >= 252 && x < 332 && y >= 38 && y < 78) {
                cropChanged += biggest >= 4;
                auto gradient = [pos](const uint8_t* px) {
                    const int h = px[pos+1]-px[pos+5];
                    const int v = px[pos+1]-px[pos+4*dstW+1];
                    return h*h + v*v;
                };
                energyA += gradient(a);
                energyB += gradient(b);
            }
        }
    }
    require(maxError <= 2, "Bilinear baseline disagrees with source texels.");
    require(cropChanged > 100 && energyA > 0 && energyB > energyA,
            "NVScaler did not sharpen the comparison crop.");
    save(output / "linear.rgba", a);
    save(output / "nis.rgba", b);
    std::cout << "GPU " << run.deviceName << ", NVScaler SDK 1.0.3, FP32 SDR, sharpness "
              << sharpness << ", " << srcW << 'x' << srcH << " to " << dstW << 'x' << dstH
              << ", bilinear max channel error " << maxError << ", pixels changed by >=4/255 "
              << changed << ", of which " << cropChanged << " in P/I close-up, green gradient energy "
              << energyA << " to " << energyB << '\n';
}
} // namespace

int main(int argc, char** argv) {
    try {
        require(argc == 3 && string(argv[2]) == "289" && fs::is_directory(argv[1]),
                "Expected demo OUTPUT_DIRECTORY 289");
        Run run;
        run.execute();
        verify(run, argv[1]);
        return 0;
    } catch (const std::exception& e) {
        std::cerr << "NIS comparison failed: " << e.what() << '\n';
        return 1;
    }
}
