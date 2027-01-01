#pragma once
#include "bench.h"
#include <EGL/egl.h>
#include <filesystem>

namespace vox {
class Device {
    EGLDisplay display = EGL_NO_DISPLAY;
    EGLContext context = EGL_NO_CONTEXT;
    EGLSurface surface = EGL_NO_SURFACE;
    GLuint depth = 0, rgba = 0;

  public:
    Device();
    ~Device();
    Device(const Device &) = delete;
    Device &operator=(const Device &) = delete;
};
std::string cpu_name();
void save(const std::filesystem::path &out, int id, const Result &r);
} // namespace vox
