#pragma once
// Offscreen Vulkan context shared by the NGX examples. The SDK is installed
// locally. No swapchain, desktop surface, software adapter or fallback filter.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
#include <sstream>
#include <stdexcept>
#include <vector>

// The SDK declares wrappers around Vulkan types and expects them first.
#include <vulkan/vulkan.h>

#include <nvsdk_ngx_helpers_vk.h>

#include <nvsdk_ngx_helpers_dlssd_vk.h>

namespace fs = std::filesystem;

inline void vkCheck(VkResult result, const char *call) {
  if (result != VK_SUCCESS)
    throw std::runtime_error(std::string(call) + " failed: Vulkan " +
                             std::to_string(result));
}
inline void ngxCheck(NVSDK_NGX_Result result, const char *call) {
  if (NVSDK_NGX_FAILED(result)) {
    std::ostringstream reason;
    reason << call << " failed: NGX 0x" << std::hex << result;
    throw std::runtime_error(reason.str());
  }
}
#define VK_OK(call) vkCheck((call), #call)
#define NGX_OK(call) ngxCheck((call), #call)
inline void require(bool ok, const std::string &reason) {
  if (!ok)
    throw std::runtime_error(reason);
}

struct Device {
  VkInstance instance{};
  VkPhysicalDevice adapter{};
  VkDevice dev{};
  VkQueue queue{};
  VkCommandPool pool{};
  VkCommandBuffer cmd{};
  NVSDK_NGX_Parameter *params{};
  NVSDK_NGX_Handle *handle{};
  bool initialized{};
  std::wstring data, runtime;
  const wchar_t *search{};
  NVSDK_NGX_FeatureCommonInfo common{};
  NVSDK_NGX_FeatureDiscoveryInfo discovery{};

  static constexpr const char *project = "3e227509-992e-4e87-9481-7e28694f7326";
  static constexpr const char *version = "1.0.0";
  Device() = default;
  Device(const Device &) = delete;
  Device &operator=(const Device &) = delete;

  void start(const fs::path &output, bool rays) {
    data = fs::absolute(output).wstring();
    runtime = fs::current_path().wstring();
    search = runtime.c_str();
    common.PathListInfo = {&search, 1};
    discovery.SDKVersion = NVSDK_NGX_Version_API;
    discovery.FeatureID = rays ? NVSDK_NGX_Feature_RayReconstruction
                               : NVSDK_NGX_Feature_SuperSampling;
    discovery.Identifier.IdentifierType =
        NVSDK_NGX_Application_Identifier_Type_Project_Id;
    discovery.Identifier.v.ProjectDesc = {project, NVSDK_NGX_ENGINE_TYPE_CUSTOM,
                                          version};
    discovery.ApplicationDataPath = data.c_str();
    discovery.FeatureInfo = &common;
    auto extensions = [&](bool device) {
      uint32_t count = 0;
      VkExtensionProperties *props = nullptr;
      if (device)
        NGX_OK(NVSDK_NGX_VULKAN_GetFeatureDeviceExtensionRequirements(
            instance, adapter, &discovery, &count, &props));
      else
        NGX_OK(NVSDK_NGX_VULKAN_GetFeatureInstanceExtensionRequirements(
            &discovery, &count, &props));
      std::vector<const char *> result;
      for (uint32_t i = 0; i < count; ++i)
        result.push_back(props[i].extensionName);
      return result;
    };
    VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
    app.pApplicationName = "Beacon Run";
    app.apiVersion = VK_API_VERSION_1_2;
    auto instExt = extensions(false);
    VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
    ci.pApplicationInfo = &app;
    ci.enabledExtensionCount = instExt.size();
    ci.ppEnabledExtensionNames = instExt.data();
    VK_OK(vkCreateInstance(&ci, nullptr, &instance));
    uint32_t count = 0;
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, nullptr));
    std::vector<VkPhysicalDevice> cards(count);
    VK_OK(vkEnumeratePhysicalDevices(instance, &count, cards.data()));
    uint32_t family = 0;
    for (auto gpu : cards) {
      VkPhysicalDeviceProperties props{};
      vkGetPhysicalDeviceProperties(gpu, &props);
      if (props.vendorID != 0x10de ||
          props.deviceType != VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU ||
          props.apiVersion < VK_API_VERSION_1_2)
        continue;
      NVSDK_NGX_FeatureRequirement req{};
      auto checked = NVSDK_NGX_VULKAN_GetFeatureRequirements(instance, gpu,
                                                             &discovery, &req);
      std::cout << "NGX feature " << discovery.FeatureID << " on "
                << props.deviceName << " support query 0x" << std::hex
                << checked << ", flags 0x" << req.FeatureSupported << std::dec
                << std::endl;
      if (NVSDK_NGX_FAILED(checked) ||
          req.FeatureSupported != NVSDK_NGX_FeatureSupportResult_Supported)
        continue;
      vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, nullptr);
      std::vector<VkQueueFamilyProperties> families(count);
      vkGetPhysicalDeviceQueueFamilyProperties(gpu, &count, families.data());
      constexpr auto flags = VK_QUEUE_COMPUTE_BIT | VK_QUEUE_GRAPHICS_BIT;
      for (uint32_t j = 0; j < count; ++j)
        if ((families[j].queueFlags & flags) == flags) {
          adapter = gpu;
          family = j;
          break;
        }
      if (adapter)
        break;
    }
    require(adapter != VK_NULL_HANDLE,
            "No supported NVIDIA GPU and driver for this NGX feature");
    const float priority = 1.f;
    VkDeviceQueueCreateInfo queueCI{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
    queueCI.queueFamilyIndex = family;
    queueCI.queueCount = 1;
    queueCI.pQueuePriorities = &priority;
    auto devExt = extensions(true);
    VkPhysicalDeviceFeatures features{};
    features.shaderStorageImageExtendedFormats = VK_TRUE;
    features.shaderStorageImageWriteWithoutFormat = VK_TRUE;
    VkPhysicalDeviceBufferDeviceAddressFeatures addr{
        VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_BUFFER_DEVICE_ADDRESS_FEATURES};
    addr.bufferDeviceAddress = VK_TRUE;
    VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO, &addr};
    di.queueCreateInfoCount = 1;
    di.pQueueCreateInfos = &queueCI;
    di.pEnabledFeatures = &features;
    di.enabledExtensionCount = devExt.size();
    di.ppEnabledExtensionNames = devExt.data();
    VK_OK(vkCreateDevice(adapter, &di, nullptr, &dev));
    vkGetDeviceQueue(dev, family, 0, &queue);
    VkCommandPoolCreateInfo pc{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pc.queueFamilyIndex = family;
    pc.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    VK_OK(vkCreateCommandPool(dev, &pc, nullptr, &pool));
    VkCommandBufferAllocateInfo ca{
        VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
    ca.commandPool = pool;
    ca.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    ca.commandBufferCount = 1;
    VK_OK(vkAllocateCommandBuffers(dev, &ca, &cmd));
    NGX_OK(NVSDK_NGX_VULKAN_Init_with_ProjectID(
        project, NVSDK_NGX_ENGINE_TYPE_CUSTOM, version, data.c_str(), instance,
        adapter, dev, vkGetInstanceProcAddr, vkGetDeviceProcAddr, &common));
    initialized = true;
    NGX_OK(NVSDK_NGX_VULKAN_GetCapabilityParameters(&params));
    int available = 0;
    NGX_OK(
        params->Get(rays ? NVSDK_NGX_Parameter_SuperSamplingDenoising_Available
                         : NVSDK_NGX_Parameter_SuperSampling_Available,
                    &available));
    require(
        available == 1,
        "NGX feature unavailable. Check the SDK runtime and NVIDIA driver.");
    std::cout << "NGX capabilities confirmed for "
              << (rays ? "Ray Reconstruction" : "Super Resolution / DLAA")
              << std::endl;
  }
  void begin() {
    VK_OK(vkResetCommandBuffer(cmd, 0));
    VkCommandBufferBeginInfo b{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
    b.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    VK_OK(vkBeginCommandBuffer(cmd, &b));
  }
  void submit() {
    VK_OK(vkEndCommandBuffer(cmd));
    VkSubmitInfo s{VK_STRUCTURE_TYPE_SUBMIT_INFO};
    s.commandBufferCount = 1;
    s.pCommandBuffers = &cmd;
    VK_OK(vkQueueSubmit(queue, 1, &s, VK_NULL_HANDLE));
    VK_OK(vkQueueWaitIdle(queue));
  }
  uint32_t memory(uint32_t bits, VkMemoryPropertyFlags flags) {
    VkPhysicalDeviceMemoryProperties m{};
    vkGetPhysicalDeviceMemoryProperties(adapter, &m);
    for (uint32_t i = 0; i < m.memoryTypeCount; ++i)
      if ((bits & (1u << i)) &&
          (m.memoryTypes[i].propertyFlags & flags) == flags)
        return i;
    throw std::runtime_error("No suitable Vulkan memory type");
  }
  ~Device() {
    if (dev)
      vkDeviceWaitIdle(dev);
    if (handle)
      NVSDK_NGX_VULKAN_ReleaseFeature(handle);
    if (params)
      NVSDK_NGX_VULKAN_DestroyParameters(params);
    if (initialized)
      NVSDK_NGX_VULKAN_Shutdown1(dev);
    if (pool)
      vkDestroyCommandPool(dev, pool, nullptr);
    if (dev)
      vkDestroyDevice(dev, nullptr);
    if (instance)
      vkDestroyInstance(instance, nullptr);
  }
};
