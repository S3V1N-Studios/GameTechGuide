// #318. Render one identical set of game pictures on a physical GPU. Upload
// once, then change just XPresent's scheduling option. The virtual X server's
// completion timestamps and refresh counter do not measure physical scanout.
#include <vulkan/vulkan.h>
#include <xcb/present.h>
#include <array>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
constexpr unsigned width = 576, height = 176, frames = 25;
constexpr unsigned pixels = width * height;
constexpr size_t bytes = pixels * frames * sizeof(uint32_t);

void require(bool ok, const std::string& message) {
    if (!ok) throw std::runtime_error(message);
}
#define VK(call) do { VkResult r = (call); require(r == VK_SUCCESS, #call " failed, Vulkan status " + std::to_string(r)); } while (0)

struct Renderer {
    VkInstance instance{};
    VkPhysicalDevice gpu{};
    VkDevice device{};
    VkQueue queue{};
    VkBuffer buffer{};
    VkDeviceMemory memory{};
    VkDescriptorSetLayout setLayout{};
    VkDescriptorPool descriptors{};
    VkPipelineLayout layout{};
    VkShaderModule shader{};
    VkPipeline pipeline{};
    VkCommandPool pool{};

    ~Renderer() {
        if (device) {
            vkDeviceWaitIdle(device);
            vkDestroyCommandPool(device, pool, nullptr);
            vkDestroyPipeline(device, pipeline, nullptr);
            vkDestroyShaderModule(device, shader, nullptr);
            vkDestroyPipelineLayout(device, layout, nullptr);
            vkDestroyDescriptorPool(device, descriptors, nullptr);
            vkDestroyDescriptorSetLayout(device, setLayout, nullptr);
            vkDestroyBuffer(device, buffer, nullptr);
            vkFreeMemory(device, memory, nullptr);
            vkDestroyDevice(device, nullptr);
        }
        if (instance) vkDestroyInstance(instance, nullptr);
    }

    uint32_t init() {
        VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
        app.pApplicationName = "Beacon Run / XPresent";
        app.apiVersion = VK_API_VERSION_1_2;
        VkInstanceCreateInfo info{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
        info.pApplicationInfo = &app;
        VK(vkCreateInstance(&info, nullptr, &instance));
        uint32_t n = 0;
        VK(vkEnumeratePhysicalDevices(instance, &n, nullptr));
        std::vector<VkPhysicalDevice> devices(n);
        VK(vkEnumeratePhysicalDevices(instance, &n, devices.data()));
        uint32_t family = 0;
        for (auto d : devices) {
            VkPhysicalDeviceProperties p;
            vkGetPhysicalDeviceProperties(d, &p);
            if (p.apiVersion < VK_API_VERSION_1_2 ||
                (p.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU &&
                 p.deviceType != VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU)) continue;
            vkGetPhysicalDeviceQueueFamilyProperties(d, &n, nullptr);
            std::vector<VkQueueFamilyProperties> q(n);
            vkGetPhysicalDeviceQueueFamilyProperties(d, &n, q.data());
            for (family = 0; family < n; ++family) {
                if (q[family].queueCount && (q[family].queueFlags & VK_QUEUE_COMPUTE_BIT)) {
                    gpu = d;
                    break;
                }
            }
            if (gpu) {
                std::cout << "Vulkan scene rendered on " << p.deviceName << '\n';
                break;
            }
        }
        require(gpu, "A physical Vulkan 1.2 GPU is required");
        float priority = 1;
        VkDeviceQueueCreateInfo q{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
        q.queueCount = 1;
        q.queueFamilyIndex = family;
        q.pQueuePriorities = &priority;
        VkDeviceCreateInfo ci{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
        ci.queueCreateInfoCount = 1;
        ci.pQueueCreateInfos = &q;
        VK(vkCreateDevice(gpu, &ci, nullptr, &device));
        vkGetDeviceQueue(device, family, 0, &queue);
        return family;
    }

    VkDescriptorSet bindOutput() {
        VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
        bi.size = bytes;
        bi.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
        VK(vkCreateBuffer(device, &bi, nullptr, &buffer));
        VkMemoryRequirements req;
        VkPhysicalDeviceMemoryProperties props;
        vkGetBufferMemoryRequirements(device, buffer, &req);
        vkGetPhysicalDeviceMemoryProperties(gpu, &props);
        constexpr auto flags = VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT;
        for (uint32_t i = 0; i < props.memoryTypeCount; ++i) {
            if ((req.memoryTypeBits & (1u << i)) && (props.memoryTypes[i].propertyFlags & flags) == flags) {
                VkMemoryAllocateInfo ai{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
                ai.allocationSize = req.size;
                ai.memoryTypeIndex = i;
                VK(vkAllocateMemory(device, &ai, nullptr, &memory));
                break;
            }
        }
        require(memory, "No coherent Vulkan readback memory");
        VK(vkBindBufferMemory(device, buffer, memory, 0));
        VkDescriptorSetLayoutBinding binding{0, VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1, VK_SHADER_STAGE_COMPUTE_BIT, nullptr};
        VkDescriptorSetLayoutCreateInfo si{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
        si.bindingCount = 1;
        si.pBindings = &binding;
        VK(vkCreateDescriptorSetLayout(device, &si, nullptr, &setLayout));
        VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1};
        VkDescriptorPoolCreateInfo pi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
        pi.maxSets = pi.poolSizeCount = 1;
        pi.pPoolSizes = &size;
        VK(vkCreateDescriptorPool(device, &pi, nullptr, &descriptors));
        VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        ai.descriptorPool = descriptors;
        ai.descriptorSetCount = 1;
        ai.pSetLayouts = &setLayout;
        VkDescriptorSet set;
        VK(vkAllocateDescriptorSets(device, &ai, &set));
        VkDescriptorBufferInfo target{buffer, 0, bytes};
        VkWriteDescriptorSet write{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
        write.dstSet = set;
        write.descriptorCount = 1;
        write.descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
        write.pBufferInfo = &target;
        vkUpdateDescriptorSets(device, 1, &write, 0, nullptr);
        return set;
    }

    std::vector<uint32_t> run(const std::filesystem::path& path) {
        const auto family = init();
        const auto set = bindOutput();
        std::ifstream src(path, std::ios::binary | std::ios::ate);
        const std::streamoff len = src.tellg();
        require(len > 0 && len % 4 == 0, "Missing scene.comp.spv");
        std::vector<uint32_t> code(len / 4);
        src.seekg(0);
        require(bool(src.read(reinterpret_cast<char*>(code.data()), len)), "Truncated SPIR-V");
        VkShaderModuleCreateInfo mi{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        mi.codeSize = len;
        mi.pCode = code.data();
        VK(vkCreateShaderModule(device, &mi, nullptr, &shader));
        VkPipelineLayoutCreateInfo li{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
        li.setLayoutCount = 1;
        li.pSetLayouts = &setLayout;
        VK(vkCreatePipelineLayout(device, &li, nullptr, &layout));
        VkComputePipelineCreateInfo ci{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
        ci.stage.sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
        ci.stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
        ci.stage.module = shader;
        ci.stage.pName = "main";
        ci.layout = layout;
        VK(vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &ci, nullptr, &pipeline));
        VkCommandPoolCreateInfo pi{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
        pi.queueFamilyIndex = family;
        VK(vkCreateCommandPool(device, &pi, nullptr, &pool));
        VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        ai.commandBufferCount = 1;
        ai.commandPool = pool;
        VkCommandBuffer cmd;
        VK(vkAllocateCommandBuffers(device, &ai, &cmd));
        VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        VK(vkBeginCommandBuffer(cmd, &begin));
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
        vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, layout, 0, 1, &set, 0, nullptr);
        vkCmdDispatch(cmd, width / 16, height / 8, frames);
        VkMemoryBarrier barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        barrier.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT;
        barrier.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, VK_PIPELINE_STAGE_HOST_BIT,
                             0, 1, &barrier, 0, nullptr, 0, nullptr);
        VK(vkEndCommandBuffer(cmd));
        VkSubmitInfo submit{VK_STRUCTURE_TYPE_SUBMIT_INFO};
        submit.commandBufferCount = 1;
        submit.pCommandBuffers = &cmd;
        VK(vkQueueSubmit(queue, 1, &submit, VK_NULL_HANDLE));
        VK(vkQueueWaitIdle(queue));
        void* ptr;
        VK(vkMapMemory(device, memory, 0, bytes, 0, &ptr));
        std::vector<uint32_t> result(pixels * frames);
        std::memcpy(result.data(), ptr, bytes);
        vkUnmapMemory(device, memory);
        return result;
    }
};

template<class T> auto owned(T* ptr) {
    return std::unique_ptr<T, decltype(&std::free)>(ptr, &std::free);
}
struct Stamp { uint64_t us, refresh; };
using Trace = std::array<Stamp, frames>;

struct Server {
    xcb_connection_t* c{};
    xcb_window_t window{};
    xcb_present_event_t event{};
    uint8_t opcode{};
    std::array<xcb_pixmap_t, frames> image{};

    ~Server() { if (c) xcb_disconnect(c); }

    void setup(const std::vector<uint32_t>& data) {
        c = xcb_connect(nullptr, nullptr);
        require(c && !xcb_connection_has_error(c), "Cannot connect to private X server");
        const auto* ext = xcb_get_extension_data(c, &xcb_present_id);
        require(ext && ext->present, "X11 Present extension is unavailable");
        opcode = ext->major_opcode;
        auto* setup = xcb_get_setup(c);
        auto* s = xcb_setup_roots_iterator(setup).data;
        require(s && s->root_depth == 24 && setup->image_byte_order == XCB_IMAGE_ORDER_LSB_FIRST,
                "Xvfb must expose 24-bit little-endian TrueColor");
        window = xcb_generate_id(c);
        xcb_create_window(c, s->root_depth, window, s->root, 0, 0, width, height, 0,
                          XCB_WINDOW_CLASS_INPUT_OUTPUT, s->root_visual, 0, nullptr);
        xcb_map_window(c, window);
        auto gc = xcb_generate_id(c);
        xcb_create_gc(c, gc, window, 0, nullptr);
        event = xcb_generate_id(c);
        xcb_present_select_input(c, event, window, XCB_PRESENT_EVENT_MASK_COMPLETE_NOTIFY);
        auto caps = owned(xcb_present_query_capabilities_reply(c, xcb_present_query_capabilities(c, window), nullptr));
        require(bool(caps), "XPresent capability query failed");
        std::cout << "Xvfb XPresent capabilities " << caps->capabilities << " (copy mode)\n";
        for (unsigned i = 0; i < frames; ++i) {
            const auto* frame = data.data() + i * pixels;
            // The bright pole stripe advances by exactly 18 pixels per picture.
            require((frame[70 * width + 66 + i * 18] & 0xff0000) == 0xff0000,
                    "Missing rendered flagpole");
            image[i] = xcb_generate_id(c);
            xcb_create_pixmap(c, s->root_depth, image[i], window, width, height);
            // Stay below the X11 core request size even without BIG-REQUESTS.
            for (unsigned y = 0; y < height; y += height / 2) {
                xcb_put_image(c, XCB_IMAGE_FORMAT_Z_PIXMAP, image[i], gc, width, height / 2, 0, y,
                    0, s->root_depth, 4 * width * (height / 2),
                    reinterpret_cast<const uint8_t*>(frame + y * width));
            }
        }
    }

    Stamp present(bool synced, unsigned i, unsigned serial) {
        const uint32_t option = synced ? XCB_PRESENT_OPTION_NONE : XCB_PRESENT_OPTION_ASYNC;
        xcb_present_pixmap(c, window, image[i], serial, 0, 0, 0, 0, 0, 0, 0, option, 0, 0, 0, 0, nullptr);
        require(xcb_flush(c) > 0, "Cannot submit to Xvfb");
        while (true) {
            auto raw = owned(xcb_wait_for_event(c));
            require(bool(raw) && raw->response_type, "X11 presentation failed");
            if ((raw->response_type & 127) != XCB_GE_GENERIC) continue;
            auto* done = reinterpret_cast<xcb_present_complete_notify_event_t*>(raw.get());
            require(done->extension == opcode && done->event_type == XCB_PRESENT_COMPLETE_NOTIFY &&
                    done->kind == XCB_PRESENT_COMPLETE_KIND_PIXMAP && done->window == window &&
                    done->event == event && done->serial == serial && done->mode == XCB_PRESENT_COMPLETE_MODE_COPY,
                    "Unexpected Present event or skipped frame");
            return {done->ust, done->msc};
        }
    }

    void verifyWindow(const uint32_t* expected) {
        auto copy = owned(xcb_get_image_reply(c, xcb_get_image(c, XCB_IMAGE_FORMAT_Z_PIXMAP,
                          window, 0, 0, width, height, 0xffffff), nullptr));
        require(bool(copy) && xcb_get_image_data_length(copy.get()) == 4 * pixels,
                "Unexpected virtual display format");
        require(!std::memcmp(xcb_get_image_data(copy.get()), expected, pixels * 4),
                "Virtual window pixels differ from the submitted GPU picture");
    }

    Trace measure(bool synced, const std::vector<uint32_t>& data) {
        // Check every server-rendered copy in an untimed pass. Keep readback
        // out of both timed series and issue exactly one request at a time.
        for (unsigned i = 0; i < frames; ++i) {
            present(synced, i, 1 + i + 100 * synced);
            verifyWindow(data.data() + i * pixels);
        }
        Trace t;
        for (unsigned i = 0; i < frames; ++i) {
            t[i] = present(synced, i, 201 + i + 100 * synced);
            if (i) {
                require(t[i].us >= t[i-1].us && t[i].refresh >= t[i-1].refresh,
                        "Non-monotonic XPresent completion counters");
                require(!synced || t[i].refresh > t[i-1].refresh,
                        "Synchronized picture did not wait for a new refresh");
            }
        }
        verifyWindow(data.data() + (frames - 1) * pixels);
        std::cout << (synced ? "Synchronized" : "Asynchronous") << " 25 copies, first to last "
                  << t.back().us - t.front().us << " us, refresh delta "
                  << t.back().refresh - t.front().refresh << '\n';
        return t;
    }
};
} // namespace

int main(int argc, char** argv) {
    try {
        require(argc == 3 && std::string(argv[2]) == "318", "Expected output directory and ID 318");
        const auto* permission = std::getenv("PRIVATE_PRESENT");
        const auto* display = std::getenv("DISPLAY");
        require(permission && std::string(permission) == "1" && display && display[0] == ':' &&
                !std::getenv("WAYLAND_DISPLAY"), "Use the isolated Xvfb capture runner only");
        const std::filesystem::path out(argv[1]);
        auto data = Renderer().run(std::filesystem::path(argv[0]).parent_path() / "scene.comp.spv");
        Server server;
        server.setup(data);
        auto a = server.measure(false, data);
        auto b = server.measure(true, data);
        require(a.back().us > a.front().us && b.back().us > b.front().us,
                "Missing XPresent completion interval");
        std::ofstream events(out / "present.tsv");
        for (unsigned side = 0; side < 2; ++side) {
            auto& t = side ? b : a;
            for (unsigned i = 0; i < frames; ++i)
                events << side << '\t' << i << '\t' << t[i].us << '\t' << t[i].refresh << '\n';
        }
        std::vector<uint8_t> rgb(3 * frames * pixels);
        for (size_t i = 0; i < data.size(); ++i)
            for (int channel = 0; channel < 3; ++channel)
                rgb[i * 3 + channel] = uint8_t(data[i] >> (16 - channel * 8));
        std::ofstream stream(out / "scene.rgb", std::ios::binary);
        stream.write(reinterpret_cast<const char*>(rgb.data()), rgb.size());
        stream.close();
        events.close();
        require(bool(stream) && bool(events), "Failed to write presentation data");
        std::cout << "Verified 25 moving GPU pictures on both XPresent paths. Virtual display only.\n";
        return 0;
    } catch (const std::exception& e) {
        std::cerr << "#318: " << e.what() << '\n';
        return 1;
    }
}
