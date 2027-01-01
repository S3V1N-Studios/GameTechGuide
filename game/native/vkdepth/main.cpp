// Offscreen Vulkan depth comparisons. Sprite coverage is simple enough that
// every counter and every stored depth can be checked independently on the CPU.
#include <vulkan/vulkan.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs = std::filesystem;
constexpr uint32_t W = 576, H = 236, pixels = W * H, bytes = pixels * 4;
constexpr uint32_t sampleX = 169, sampleY = 145;
constexpr uint32_t ink = 0x122539;
constexpr VkFormat rgba = VK_FORMAT_R8G8B8A8_UNORM;
constexpr VkFormat depth = VK_FORMAT_D32_SFLOAT;

void require(bool ok, const std::string &message) {
    if (!ok) throw std::runtime_error(message);
}

#define CHECK(call) do { VkResult result = (call); \
    if (result != VK_SUCCESS) throw std::runtime_error( \
        std::string(#call) + " returned " + std::to_string(result)); } while (false)

struct Quad {
    int32_t x0, y0, x1, y1;
    uint32_t paint, layer;
};
static_assert(sizeof(Quad) == 24);
using Scene = std::vector<Quad>;

// Build a hand-drawn platform level from opaque quads. Positions are in
// two-pixel tiles. Layers are unique so there is one nearest sample per pixel.
Scene fortress() {
    Scene blocks;
    auto rect = [&](int x, int y, int w, int h, uint32_t color) {
        int left = std::max(0, x * 2), top = std::max(0, y * 2);
        int right = std::min(int(W), (x + w) * 2), bottom = std::min(int(H), (y + h) * 2);
        if (left < right && top < bottom)
            blocks.push_back({left, top, right, bottom, color, uint32_t(blocks.size() + 1)});
    };
    auto disc = [&](int x, int y, int radius, uint32_t color) {
        for (int dy = -radius; dy <= radius; ++dy) {
            int dx = int(std::sqrt(radius * radius - dy * dy));
            rect(x-dx, y+dy, dx*2+1, 1, color);
        }
    };
    rect(0, 0, 288, 118, 0x01295489);
    disc(82, 28, 16, 0xffe397);
    disc(82, 28, 14, 0xfff0bb);
    for (int x : {7, 62, 119, 188, 253}) {
        int y = 9 + (x * 19) % 21;
        rect(x, y, 37, 2, 0xffccaa);
        rect(x+6, y-2, 22, 2, 0xffdfbc);
        rect(x+9, y-4, 12, 2, 0xffdfbc);
    }
    for (int x = 0; x < 288; x += 2) {
        int a = 29 + int(std::abs(x % 62 - 29) * 0.92) + (x / 62 % 3) * 6;
        int b = 45 + int(std::abs(x % 85 - 38) * .63);
        int c = 72 + int(7 * std::sin(.047 * x));
        rect(x, a, 2, 118-a, x % 62 <= 29 ? 0x927991 : 0x635e83);
        rect(x, b, 2, 118-b, x % 85 < 38 ? 0x515d81 : 0x394b71);
        rect(x, c, 2, 118-c, 0x163e56);
    }
    for (int x = 0; x < 288; x += 11) {
        int y = 49 + 17 * std::abs(9 - x%19) / 9;
        for (int j=0; j<6; ++j) rect(x-j, y+4*j, 2*j+1, 8, 0x215460);
    }
    // The curtain wall and its two towers hide most of the distant scenery.
    rect(38, 49, 210, 52, 0x02485c78);
    for (int x = 48; x < 236; x += 14) rect(x, 43, 9, 7, 0x02657791);
    rect(43, 49, 200, 3, 0x95a2b8);
    rect(43, 52, 200, 3, 0x243953);
    for (int x : {27, 217}) {
        rect(x-2, 25, 46, 76, ink);
        rect(x, 25, 42, 75, 0x02647791);
        rect(x+35, 25, 7, 75, 0x02425571);
        rect(x-4, 24, 50, 6, 0x364865);
        rect(x-4, 23, 50, 3, 0xa7b3c3);
        for (int k=0; k<4; ++k) {
            rect(x-4+13*k, 14, 11, 9, 0x027d8da2);
            rect(x-4+13*k, 14, 11, 2, 0xb2c0ce);
        }
        rect(x+9, 32, 22, 2, 0xfdc467);
        rect(x+11, 34, 18, 25, 0x0313a999);
        for (int i=0; i<9; ++i) rect(x+11+i, 59+i, 18-2*i, 1, 0x0313a999);
        for (int i=-5; i<=5; ++i)
            rect(x+20-5+std::abs(i), 47+i, 11-2*std::abs(i), 1, 0xffcc65);
        for (int k : {7, 28}) rect(x+k, 75, 4, 12, 0x1b2b43);
    }
    for (int x : {83, 201}) {
        rect(x-2, 58, 6, 10, 0x1b2b43);
        rect(x-3, 67, 8, 2, 0x7c8ca4);
    }
    // Arch, recessed door and lanterns.
    for (int k = 0; k < 3; ++k) {
        const uint32_t colors[] = {ink, 0x02798ca0, 0x122136};
        int r = 26 - 3*k;
        disc(144, 72, r, colors[k]);
        rect(144-r, 72, 2*r+1, 26, colors[k]);
    }
    rect(139, 43, 11, 11, 0xdda664);
    rect(140, 43, 9, 2, 0xffd891);
    for (int x : {114, 174}) {
        rect(x-2, 70, 4, 11, 0x442f39);
        rect(x-4, 70, 8, 4, 0x1a263a);
        disc(x, 68, 3, 0xff862c);
        rect(x-1, 61, 2, 7, 0xff862c);
        rect(x-1, 66, 3, 5, 0xffec91);
    }
    for (int x : {130, 144, 158}) {
        int y = x == 144 ? 67 : 76;
        disc(x, y, 4, 0xb15f31);
        disc(x, y, 3, 0xffc340);
        rect(x-1, y-2, 2, 4, 0xfff292);
    }
    rect(0, 96, 288, 22, 0x02283953);
    rect(0, 96, 288, 5, 0x286d65);
    rect(0, 96, 288, 2, 0x69ce90);
    for (int x = 0; x < 288; x += 9) {
        rect(x, 100, 5, 2+x%3, 0x286d65);
        if (x < 85 || x > 175) rect(x, 93, 2, 4, 0x59b87d);
    }
    // Original courier sprite. Each horizontal run becomes a real draw primitive.
    const char *sprite[] = {
        "    ######   ", "   #yyyyyy#  ", "  #yyyyyyyy# ", "  #y#########",
        "  #y#ttt#tt# ", "  #y#######  ", "  ##rrrrr#   ", " rr#rrrrrr#  ",
        "rr #rrryrr#  ", "  #trrrr#y#  ", "  ##tttt##   ", "   #dd#dd#   ",
        "  #ddd#ddd#  ", "  #### ####  "};
    for (int y=0; y<14; ++y) {
        for (int x=0; x<13; ) {
            int end = x+1;
            char c = sprite[y][x];
            while (end<13 && sprite[y][end]==c) ++end;
            uint32_t tint = c=='y' ? 0xffbe36 : c=='t' ? 0x4de4d5 :
                            c=='r' ? 0xe74e32 : c=='d' ? 0x455a6d : ink;
            if (c != ' ') rect(85+x*2, 68+y*2, (end-x)*2, 2, tint);
            x = end;
        }
    }
    require(blocks.size()<65536, "depth values exhausted");
    return blocks;
}

struct Reference {
    std::vector<uint32_t> coverage = std::vector<uint32_t>(pixels);
    std::vector<float> nearest = std::vector<float>(pixels, 1.f);
    explicit Reference(const Scene &scene) {
        for (const Quad &q : scene) {
            for (int y=q.y0; y<q.y1; ++y) {
                for (int x=q.x0; x<q.x1; ++x) {
                    auto i = y*W+x;
                    ++coverage[i];
                    nearest[i] = std::min(nearest[i], 1.f - float(q.layer)/65536.f);
                }
            }
        }
        require(*std::min_element(coverage.begin(), coverage.end()) >= 1, "incomplete sprite coverage");
        require(coverage[sampleY*W+sampleX] >= 3, "probe misses occluded surfaces");
    }
};

struct Result {
    std::vector<uint8_t> color = std::vector<uint8_t>(bytes);
    std::vector<uint32_t> counts = std::vector<uint32_t>(pixels);
    uint64_t total() const {return std::accumulate(counts.begin(), counts.end(), uint64_t(0));}
};

struct Image {
    VkImage image{};
    VkDeviceMemory memory{};
    VkImageView view{};
};
struct Buffer {
    VkBuffer buffer{};
    VkDeviceMemory memory{};
    void *mapped{};
};

struct Demo {
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkDevice device{};
    VkQueue queue{};
    uint32_t family{};
    VkPhysicalDeviceMemoryProperties mem{};
    VkCommandPool pool{};
    VkCommandBuffer cmd{};
    Image colorImage, depthImage;
    Buffer instances, counts, readback;
    VkDescriptorSetLayout descriptorLayout{};
    VkDescriptorPool descriptorPool{};
    VkDescriptorSet descriptors{};
    VkPipelineLayout layout{};
    VkRenderPass renderPass{};
    VkFramebuffer target{};
    VkPipeline early{}, late{}, prepass{};
    std::string gpuName;
    ~Demo() {
        if (device) {
            for (auto p : {early, late, prepass}) vkDestroyPipeline(device,p,nullptr);
            vkDestroyFramebuffer(device,target,nullptr);
            vkDestroyRenderPass(device,renderPass,nullptr);
            vkDestroyPipelineLayout(device,layout,nullptr);
            vkDestroyDescriptorPool(device,descriptorPool,nullptr);
            vkDestroyDescriptorSetLayout(device,descriptorLayout,nullptr);
            for (auto b : {instances, counts, readback}) {
                if (b.mapped) vkUnmapMemory(device,b.memory);
                vkDestroyBuffer(device,b.buffer,nullptr);
                vkFreeMemory(device,b.memory,nullptr);
            }
            for (auto a : {colorImage, depthImage}) {
                vkDestroyImageView(device,a.view,nullptr);
                vkDestroyImage(device,a.image,nullptr);
                vkFreeMemory(device,a.memory,nullptr);
            }
            vkDestroyCommandPool(device,pool,nullptr);
            vkDestroyDevice(device,nullptr);
        }
        if (instance) vkDestroyInstance(instance,nullptr);
    }
    void open() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.apiVersion=VK_API_VERSION_1_2;
        app.pApplicationName="Beacon Run - depth tests";
        VkInstanceCreateInfo info{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        info.pApplicationInfo=&app;
        CHECK(vkCreateInstance(&info,nullptr,&instance));
        uint32_t n=0;
        CHECK(vkEnumeratePhysicalDevices(instance,&n,nullptr));
        require(n>0, "Vulkan device missing");
        std::vector<VkPhysicalDevice> devices(n);
        CHECK(vkEnumeratePhysicalDevices(instance,&n,devices.data()));
        for (auto candidate : devices) {
            VkPhysicalDeviceProperties props;
            VkPhysicalDeviceFeatures features;
            vkGetPhysicalDeviceProperties(candidate,&props);
            vkGetPhysicalDeviceFeatures(candidate,&features);
            if (props.apiVersion<VK_API_VERSION_1_2 || !features.fragmentStoresAndAtomics) continue;
            if (props.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
                props.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU) continue;
            VkFormatProperties fmt;
            vkGetPhysicalDeviceFormatProperties(candidate,depth,&fmt);
            constexpr auto flags=VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT|VK_FORMAT_FEATURE_TRANSFER_SRC_BIT;
            if ((fmt.optimalTilingFeatures & flags)!=flags) continue;
            vkGetPhysicalDeviceQueueFamilyProperties(candidate,&n,nullptr);
            std::vector<VkQueueFamilyProperties> families(n);
            vkGetPhysicalDeviceQueueFamilyProperties(candidate,&n,families.data());
            for (uint32_t i=0; i<n; ++i) if (families[i].queueFlags&VK_QUEUE_GRAPHICS_BIT) {
                family=i;
                gpu=candidate;
                gpuName=props.deviceName;
                break;
            }
            if (gpu==candidate && props.deviceType==VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU) break;
        }
        require(gpu, "A hardware Vulkan 1.2 graphics queue with fragment atomics and D32 readback is required");
        float priority=1;
        VkDeviceQueueCreateInfo queues{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        queues.queueFamilyIndex=family;
        queues.queueCount=1;
        queues.pQueuePriorities=&priority;
        VkPhysicalDeviceFeatures features{};
        features.fragmentStoresAndAtomics=VK_TRUE;
        VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        di.queueCreateInfoCount=1;
        di.pQueueCreateInfos=&queues;
        di.pEnabledFeatures=&features;
        CHECK(vkCreateDevice(gpu,&di,nullptr,&device));
        vkGetDeviceQueue(device,family,0,&queue);
        vkGetPhysicalDeviceMemoryProperties(gpu,&mem);
        VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        pi.queueFamilyIndex=family;
        pi.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
        CHECK(vkCreateCommandPool(device,&pi,nullptr,&pool));
        VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        ai.commandPool=pool;
        ai.level=VK_COMMAND_BUFFER_LEVEL_PRIMARY;
        ai.commandBufferCount=1;
        CHECK(vkAllocateCommandBuffers(device,&ai,&cmd));
    }
    VkDeviceMemory allocate(VkMemoryRequirements req, VkMemoryPropertyFlags flags) {
        for (uint32_t i=0; i<mem.memoryTypeCount; ++i) {
            if ((req.memoryTypeBits&(1u<<i)) && (mem.memoryTypes[i].propertyFlags&flags)==flags) {
                VkMemoryAllocateInfo info{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
                info.memoryTypeIndex=i;
                info.allocationSize=req.size;
                VkDeviceMemory m;
                CHECK(vkAllocateMemory(device,&info,nullptr,&m));
                return m;
            }
        }
        throw std::runtime_error("Required memory type missing");
    }
    void image(Image &out, VkFormat format, VkImageUsageFlags usage, VkImageAspectFlags aspect) {
        VkImageCreateInfo info{VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO};
        info.imageType=VK_IMAGE_TYPE_2D;
        info.format=format;
        info.extent={W,H,1};
        info.mipLevels=info.arrayLayers=1;
        info.samples=VK_SAMPLE_COUNT_1_BIT;
        info.usage=usage|VK_IMAGE_USAGE_TRANSFER_SRC_BIT;
        CHECK(vkCreateImage(device,&info,nullptr,&out.image));
        VkMemoryRequirements req;
        vkGetImageMemoryRequirements(device,out.image,&req);
        out.memory=allocate(req,VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
        CHECK(vkBindImageMemory(device,out.image,out.memory,0));
        VkImageViewCreateInfo vi{VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO};
        vi.image=out.image;
        vi.viewType=VK_IMAGE_VIEW_TYPE_2D;
        vi.format=format;
        vi.subresourceRange={aspect,0,1,0,1};
        CHECK(vkCreateImageView(device,&vi,nullptr,&out.view));
    }
    void buffer(Buffer &out,VkDeviceSize size,VkBufferUsageFlags usage) {
        VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        bi.size=size;
        bi.usage=usage;
        CHECK(vkCreateBuffer(device,&bi,nullptr,&out.buffer));
        VkMemoryRequirements req;
        vkGetBufferMemoryRequirements(device,out.buffer,&req);
        out.memory=allocate(req,VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
        CHECK(vkBindBufferMemory(device,out.buffer,out.memory,0));
        CHECK(vkMapMemory(device,out.memory,0,size,0,&out.mapped));
    }
    void setup(const Scene &scene) {
        image(colorImage,rgba,VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT,VK_IMAGE_ASPECT_COLOR_BIT);
        image(depthImage,depth,VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT,VK_IMAGE_ASPECT_DEPTH_BIT);
        buffer(instances,scene.size()*sizeof(Quad),VK_BUFFER_USAGE_VERTEX_BUFFER_BIT);
        buffer(counts,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
        buffer(readback,2*bytes,VK_BUFFER_USAGE_TRANSFER_DST_BIT);
        std::memcpy(instances.mapped,scene.data(),scene.size()*sizeof(Quad));

        VkDescriptorSetLayoutBinding binding{0,VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,1,VK_SHADER_STAGE_FRAGMENT_BIT,nullptr};
        VkDescriptorSetLayoutCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        di.bindingCount=1;
        di.pBindings=&binding;
        CHECK(vkCreateDescriptorSetLayout(device,&di,nullptr,&descriptorLayout));
        VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,1};
        VkDescriptorPoolCreateInfo dpi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        dpi.maxSets=dpi.poolSizeCount=1;
        dpi.pPoolSizes=&size;
        CHECK(vkCreateDescriptorPool(device,&dpi,nullptr,&descriptorPool));
        VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        ai.descriptorPool=descriptorPool;
        ai.descriptorSetCount=1;
        ai.pSetLayouts=&descriptorLayout;
        CHECK(vkAllocateDescriptorSets(device,&ai,&descriptors));
        VkDescriptorBufferInfo counters{counts.buffer,0,bytes};
        VkWriteDescriptorSet wr{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
        wr.dstSet=descriptors;
        wr.descriptorCount=1;
        wr.descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
        wr.pBufferInfo=&counters;
        vkUpdateDescriptorSets(device,1,&wr,0,nullptr);
        VkPipelineLayoutCreateInfo li{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        li.setLayoutCount=1;
        li.pSetLayouts=&descriptorLayout;
        CHECK(vkCreatePipelineLayout(device,&li,nullptr,&layout));

        VkAttachmentDescription attachments[2]{};
        for (int i=0; i<2; ++i) {
            auto &a=attachments[i];
            a.format=i ? depth : rgba;
            a.samples=VK_SAMPLE_COUNT_1_BIT;
            a.loadOp=VK_ATTACHMENT_LOAD_OP_CLEAR;
            a.storeOp=VK_ATTACHMENT_STORE_OP_STORE;
            a.stencilLoadOp=VK_ATTACHMENT_LOAD_OP_DONT_CARE;
            a.stencilStoreOp=VK_ATTACHMENT_STORE_OP_DONT_CARE;
            a.initialLayout=VK_IMAGE_LAYOUT_UNDEFINED;
            a.finalLayout=VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
        }
        VkAttachmentReference colorRef{0,VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
        VkAttachmentReference depthRef{1,VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL};
        VkSubpassDescription sub{};
        sub.pipelineBindPoint=VK_PIPELINE_BIND_POINT_GRAPHICS;
        sub.colorAttachmentCount=1;
        sub.pColorAttachments=&colorRef;
        sub.pDepthStencilAttachment=&depthRef;
        VkSubpassDependency toCopy{};
        toCopy.srcSubpass=0;
        toCopy.dstSubpass=VK_SUBPASS_EXTERNAL;
        toCopy.srcStageMask=VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT |
                            VK_PIPELINE_STAGE_EARLY_FRAGMENT_TESTS_BIT |
                            VK_PIPELINE_STAGE_LATE_FRAGMENT_TESTS_BIT;
        toCopy.srcAccessMask=VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT|VK_ACCESS_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT;
        toCopy.dstStageMask=VK_PIPELINE_STAGE_TRANSFER_BIT;
        toCopy.dstAccessMask=VK_ACCESS_TRANSFER_READ_BIT;
        VkRenderPassCreateInfo ri{VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO};
        ri.attachmentCount=2;
        ri.pAttachments=attachments;
        ri.subpassCount=1;
        ri.pSubpasses=&sub;
        ri.dependencyCount=1;
        ri.pDependencies=&toCopy;
        CHECK(vkCreateRenderPass(device,&ri,nullptr,&renderPass));
        VkImageView views[2]={colorImage.view,depthImage.view};
        VkFramebufferCreateInfo fi{VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO};
        fi.renderPass=renderPass;
        fi.attachmentCount=2;
        fi.pAttachments=views;
        fi.width=W;
        fi.height=H;
        fi.layers=1;
        CHECK(vkCreateFramebuffer(device,&fi,nullptr,&target));
        pipeline(early,"early.frag.spv");
        pipeline(late,"late.frag.spv");
        pipeline(prepass,nullptr);
    }

    VkShaderModule shader(const std::string &file) {
        std::ifstream in(file,std::ios::binary|std::ios::ate);
        auto size=in.tellg();
        require(size>0 && size%4==0,"Failed to load "+file);
        std::vector<uint32_t> code(size/4);
        in.seekg(0);
        in.read(reinterpret_cast<char*>(code.data()),size);
        require(in.good(),"Failed to read "+file);
        VkShaderModuleCreateInfo info{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        info.codeSize=size;
        info.pCode=code.data();
        VkShaderModule module;
        CHECK(vkCreateShaderModule(device,&info,nullptr,&module));
        return module;
    }

    void pipeline(VkPipeline &out, const char *fragment) {
        VkVertexInputBindingDescription binding{0,sizeof(Quad),VK_VERTEX_INPUT_RATE_INSTANCE};
        VkVertexInputAttributeDescription attrs[]={
            {0,0,VK_FORMAT_R32G32B32A32_SINT,0},
            {1,0,VK_FORMAT_R32G32_UINT,offsetof(Quad,paint)}
        };
        VkPipelineVertexInputStateCreateInfo vertex{VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
        vertex.vertexBindingDescriptionCount=1;
        vertex.pVertexBindingDescriptions=&binding;
        vertex.vertexAttributeDescriptionCount=2;
        vertex.pVertexAttributeDescriptions=attrs;
        VkPipelineInputAssemblyStateCreateInfo assembly{VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO};
        assembly.topology=VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP;
        VkViewport vp{0,0,float(W),float(H),0,1};
        VkRect2D scissor{{0,0},{W,H}};
        VkPipelineViewportStateCreateInfo viewport{VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO};
        viewport.viewportCount=viewport.scissorCount=1;
        viewport.pViewports=&vp;
        viewport.pScissors=&scissor;
        VkPipelineRasterizationStateCreateInfo raster{VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO};
        raster.polygonMode=VK_POLYGON_MODE_FILL;
        raster.lineWidth=1;
        VkPipelineMultisampleStateCreateInfo msaa{VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO};
        msaa.rasterizationSamples=VK_SAMPLE_COUNT_1_BIT;
        VkPipelineDepthStencilStateCreateInfo test{VK_STRUCTURE_TYPE_PIPELINE_DEPTH_STENCIL_STATE_CREATE_INFO};
        test.depthTestEnable=test.depthWriteEnable=VK_TRUE;
        // In #247 equality permits the nearest instance to shade after the
        // depth draw. Every quad has a distinct representable depth.
        test.depthCompareOp=VK_COMPARE_OP_LESS_OR_EQUAL;
        VkPipelineColorBlendAttachmentState mask{};
        mask.colorWriteMask=fragment ? 0xf : 0;
        VkPipelineColorBlendStateCreateInfo blend{VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO};
        blend.attachmentCount=1;
        blend.pAttachments=&mask;
        VkPipelineShaderStageCreateInfo stages[2]{};
        for (int i=0; i<2; ++i) {
            stages[i].sType=VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
            stages[i].pName="main";
            stages[i].stage=i ? VK_SHADER_STAGE_FRAGMENT_BIT : VK_SHADER_STAGE_VERTEX_BIT;
        }
        stages[0].module=shader("scene.vert.spv");
        try {
            if (fragment) stages[1].module=shader(fragment);
            VkGraphicsPipelineCreateInfo pi{VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO};
            pi.stageCount=fragment ? 2 : 1;
            pi.pStages=stages;
            pi.pVertexInputState=&vertex;
            pi.pInputAssemblyState=&assembly;
            pi.pViewportState=&viewport;
            pi.pRasterizationState=&raster;
            pi.pMultisampleState=&msaa;
            pi.pDepthStencilState=&test;
            pi.pColorBlendState=&blend;
            pi.layout=layout;
            pi.renderPass=renderPass;
            CHECK(vkCreateGraphicsPipelines(device,VK_NULL_HANDLE,1,&pi,nullptr,&out));
        } catch (...) {
            for (auto &stage: stages) vkDestroyShaderModule(device,stage.module,nullptr);
            throw;
        }
        for (auto &stage: stages) vkDestroyShaderModule(device,stage.module,nullptr);
    }

    Result draw(int id, bool enabled, uint32_t n, const Reference &reference) {
        std::memset(counts.mapped,0,bytes);
        CHECK(vkResetCommandBuffer(cmd,0));
        VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        bi.flags=VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        CHECK(vkBeginCommandBuffer(cmd,&bi));
        VkClearValue clear[2]{};
        clear[1].depthStencil={1,0};
        VkRenderPassBeginInfo ri{VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO};
        ri.renderPass=renderPass;
        ri.framebuffer=target;
        ri.renderArea.extent={W,H};
        ri.clearValueCount=2;
        ri.pClearValues=clear;
        vkCmdBeginRenderPass(cmd,&ri,VK_SUBPASS_CONTENTS_INLINE);
        VkDeviceSize offset=0;
        vkCmdBindVertexBuffers(cmd,0,1,&instances.buffer,&offset);
        vkCmdBindDescriptorSets(cmd,VK_PIPELINE_BIND_POINT_GRAPHICS,layout,0,1,&descriptors,0,nullptr);

        // Depth and color attachment operations are in rasterization order
        // within this subpass. The prepass replays the exact same geometry.
        if (id==247 && enabled) {
            vkCmdBindPipeline(cmd,VK_PIPELINE_BIND_POINT_GRAPHICS,prepass);
            vkCmdDraw(cmd,4,n,0,0);
        }
        VkPipeline shade = id==248 && !enabled ? late : early;
        vkCmdBindPipeline(cmd,VK_PIPELINE_BIND_POINT_GRAPHICS,shade);
        vkCmdDraw(cmd,4,n,0,0);
        vkCmdEndRenderPass(cmd);

        VkBufferImageCopy copy{};
        copy.imageExtent={W,H,1};
        copy.imageSubresource={VK_IMAGE_ASPECT_COLOR_BIT,0,0,1};
        vkCmdCopyImageToBuffer(cmd,colorImage.image,VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,readback.buffer,1,&copy);
        copy.bufferOffset=bytes;
        copy.imageSubresource.aspectMask=VK_IMAGE_ASPECT_DEPTH_BIT;
        vkCmdCopyImageToBuffer(cmd,depthImage.image,VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,readback.buffer,1,&copy);
        VkMemoryBarrier host{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        host.srcAccessMask=VK_ACCESS_TRANSFER_WRITE_BIT|VK_ACCESS_SHADER_WRITE_BIT;
        host.dstAccessMask=VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd,VK_PIPELINE_STAGE_TRANSFER_BIT|VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
                             VK_PIPELINE_STAGE_HOST_BIT,0,1,&host,0,nullptr,0,nullptr);
        CHECK(vkEndCommandBuffer(cmd));
        VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        submit.commandBufferCount=1;
        submit.pCommandBuffers=&cmd;
        CHECK(vkQueueSubmit(queue,1,&submit,VK_NULL_HANDLE));
        CHECK(vkQueueWaitIdle(queue));

        Result result;
        std::memcpy(result.color.data(),readback.mapped,bytes);
        std::memcpy(result.counts.data(),counts.mapped,bytes);
        auto z=static_cast<const float*>(readback.mapped)+pixels;
        for (uint32_t i=0; i<pixels; ++i) {
            uint32_t expected=enabled ? 1u : reference.coverage[i];
            if (result.counts[i]!=expected)
                throw std::runtime_error("Pixel "+std::to_string(i)+" ran the fragment shader "+
                   std::to_string(result.counts[i])+" times, expected "+std::to_string(expected));
            if (z[i]!=reference.nearest[i] || result.color[i*4+3]!=255)
                throw std::runtime_error("Wrong depth or coverage at pixel "+std::to_string(i));
        }
        return result;
    }
};

void save(const fs::path &file, const std::vector<uint8_t> &data) {
    std::ofstream out(file,std::ios::binary);
    out.write(reinterpret_cast<const char*>(data.data()),data.size());
    out.close();
    require(out.good(),"Cannot write "+file.string());
}

int main(int argc,char **argv) {
    try {
        require(argc==3, "Usage: demo OUTPUT_DIRECTORY 247|248");
        fs::path output=argv[1];
        int id=std::stoi(argv[2]);
        require(id==247 || id==248,"Unsupported comparison");
        Scene scene=fortress();
        Reference reference(scene);
        // Far to near makes the extra depth pass useful. Near to far is
        // essential in #248 to expose late shading on already hidden pixels.
        if (id==248) std::reverse(scene.begin(),scene.end());
        Demo demo;
        demo.open();
        demo.setup(scene);
        auto a=demo.draw(id,false,uint32_t(scene.size()),reference);
        auto b=demo.draw(id,true,uint32_t(scene.size()),reference);
        require(a.color==b.color,"Final Vulkan colors differ");
        require(a.total()>b.total() && b.total()==pixels,"No hidden work was eliminated");
        require(a.color[0]!=a.color[4*W*(H-1)],"Missing scene contrast");

        fs::create_directories(output);
        save(output/"a.rgba",a.color);
        save(output/"b.rgba",b.color);
        // Keep one byte per invocation count for the in-game workload map.
        for (const auto *result: {&a,&b}) {
            require(*std::max_element(result->counts.begin(),result->counts.end())<=255,"Counter map overflow");
            save(output/(result==&a ? "a.work" : "b.work"),
                 {result->counts.begin(),result->counts.end()});
        }
        std::ofstream metrics(output/"counts.tsv");
        metrics<<id<<'\t'<<a.total()<<'\t'<<b.total()<<'\t'<<sampleX<<'\t'<<sampleY<<'\n';
        metrics.close();
        require(metrics.good(),"Cannot save counts.tsv");
        std::cout<<"Vulkan "<<id<<" on "<<demo.gpuName<<" | "<<scene.size()<<" quads | "
                 <<(id==247 ? "far-to-near, extra depth-only draw on B" : "near-to-far, late vs early fragment tests")
                 <<" | fragment atomic totals "<<a.total()<<" / "<<b.total()
                 <<" | probe "<<a.counts[sampleY*W+sampleX]<<" / "<<b.counts[sampleY*W+sampleX]
                 <<" | "<<pixels<<" matching RGBA and D32 pixels, per-pixel coverage verified\n";
        return 0;
    } catch (const std::exception &e) {
        std::cerr<<"Depth demo failed: "<<e.what()<<'\n';
        return 1;
    }
}
