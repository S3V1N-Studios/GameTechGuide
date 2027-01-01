#include "runtime.h"
#include <EGL/eglext.h>
#include <algorithm>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <set>
#include <stdexcept>

namespace vox {
using Clock = std::chrono::steady_clock;
static GLuint target;
void check(bool ok, const std::string &why) {
    if (!ok)
        throw std::runtime_error(why);
}

void glcheck(const char *where) {
    auto error = glGetError();
    if (error != GL_NO_ERROR)
        throw std::runtime_error(std::string(where) + " GL error " + std::to_string(error));
}

static std::string gl_string(GLenum key) {
    auto p = glGetString(key);
    check(p != nullptr, "No OpenGL device string");
    return reinterpret_cast<const char *>(p);
}

Device::Device() {
    // A device platform avoids both desktop access and the software renderer
    // that a virtual X server can select on a hybrid system.
    auto enumerate = reinterpret_cast<PFNEGLQUERYDEVICESEXTPROC>(eglGetProcAddress("eglQueryDevicesEXT"));
    auto platform =
        reinterpret_cast<PFNEGLGETPLATFORMDISPLAYEXTPROC>(eglGetProcAddress("eglGetPlatformDisplayEXT"));
    auto extensions =
        reinterpret_cast<PFNEGLQUERYDEVICESTRINGEXTPROC>(eglGetProcAddress("eglQueryDeviceStringEXT"));
    EGLDeviceEXT devices[32];
    EGLint n = 0;
    check(enumerate && platform && extensions && enumerate(32, devices, &n), "EGL device enumeration failed");
    for (int i = 0; i < n; ++i) {
        const char *ext = extensions(devices[i], EGL_EXTENSIONS);
        if (!ext || std::string(ext).find("EGL_MESA_device_software") != std::string::npos)
            continue;
        EGLDisplay d = platform(EGL_PLATFORM_DEVICE_EXT, devices[i], nullptr);
        if (d == EGL_NO_DISPLAY || !eglInitialize(d, nullptr, nullptr))
            continue;
        const EGLint attributes[] = {EGL_SURFACE_TYPE,
                                     EGL_PBUFFER_BIT,
                                     EGL_RENDERABLE_TYPE,
                                     EGL_OPENGL_BIT,
                                     EGL_RED_SIZE,
                                     8,
                                     EGL_GREEN_SIZE,
                                     8,
                                     EGL_BLUE_SIZE,
                                     8,
                                     EGL_NONE};
        EGLConfig config;
        EGLint count = 0;
        if (eglBindAPI(EGL_OPENGL_API) && eglChooseConfig(d, attributes, &config, 1, &count) && count) {
            const EGLint version[] = {EGL_CONTEXT_MAJOR_VERSION,
                                      4,
                                      EGL_CONTEXT_MINOR_VERSION,
                                      5,
                                      EGL_CONTEXT_OPENGL_PROFILE_MASK,
                                      EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT,
                                      EGL_NONE};
            const EGLint size[] = {EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE};
            auto ctx = eglCreateContext(d, config, EGL_NO_CONTEXT, version);
            auto surf = eglCreatePbufferSurface(d, config, size);
            if (ctx && surf && eglMakeCurrent(d, surf, surf, ctx)) {
                const auto renderer = gl_string(GL_RENDERER);
                if (renderer.find("llvmpipe") == std::string::npos &&
                    renderer.find("softpipe") == std::string::npos &&
                    renderer.find("SwiftShader") == std::string::npos) {
                    display = d;
                    surface = surf;
                    context = ctx;
                    break;
                }
                eglMakeCurrent(d, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
            }
            if (ctx)
                eglDestroyContext(d, ctx);
            if (surf)
                eglDestroySurface(d, surf);
        }
        eglTerminate(d);
    }
    check(context != EGL_NO_CONTEXT, "Voxel comparisons require a hardware OpenGL 4.5 EGL device");
    std::cout << "Voxel GPU " << gl_string(GL_RENDERER) << "  " << gl_string(GL_VERSION) << '\n';
    glCreateFramebuffers(1, &target);
    glCreateRenderbuffers(1, &rgba);
    glNamedRenderbufferStorage(rgba, GL_RGBA8, W, H);
    glNamedFramebufferRenderbuffer(target, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, rgba);
    glCreateRenderbuffers(1, &depth);
    glNamedRenderbufferStorage(depth, GL_DEPTH_COMPONENT24, W, H);
    glNamedFramebufferRenderbuffer(target, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, depth);
    check(glCheckNamedFramebufferStatus(target, GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE,
          "Incomplete voxel framebuffer");
    canvas();
    glDisable(GL_DITHER);
    GLint bits = 0;
    glGetQueryiv(GL_TIME_ELAPSED, GL_QUERY_COUNTER_BITS, &bits);
    check(bits > 0, "No elapsed time queries on the selected GPU");
    glcheck("voxel setup");
}

Device::~Device() {
    glDeleteRenderbuffers(1, &rgba);
    glDeleteRenderbuffers(1, &depth);
    glDeleteFramebuffers(1, &target);
    target = 0;
    eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    eglDestroySurface(display, surface);
    eglDestroyContext(display, context);
    eglTerminate(display);
}

void canvas() {
    glBindFramebuffer(GL_FRAMEBUFFER, target);
    glViewport(0, 0, W, H);
}
Image read_pixels() {
    Image pixels(size_t(W) * H * 4);
    glReadPixels(0, 0, W, H, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
    glcheck("image readback");
    for (int y = 0; y < H / 2; ++y)
        std::swap_ranges(pixels.begin() + y * W * 4, pixels.begin() + (y + 1) * W * 4,
                         pixels.begin() + (H - 1 - y) * W * 4);
    return pixels;
}

static GLuint link(std::initializer_list<std::pair<GLenum, const char *>> sources) {
    GLuint p = glCreateProgram();
    for (auto source : sources) {
        GLuint shader = glCreateShader(source.first);
        glShaderSource(shader, 1, &source.second, nullptr);
        glCompileShader(shader);
        GLint ok = 0;
        glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
        if (!ok) {
            char log[4096] = {};
            glGetShaderInfoLog(shader, sizeof(log), nullptr, log);
            glDeleteShader(shader);
            glDeleteProgram(p);
            throw std::runtime_error(std::string("Shader failed: ") + log);
        }
        glAttachShader(p, shader);
        glDeleteShader(shader);
    }
    glLinkProgram(p);
    GLint ok = 0;
    glGetProgramiv(p, GL_LINK_STATUS, &ok);
    if (!ok) {
        char log[4096] = {};
        glGetProgramInfoLog(p, sizeof(log), nullptr, log);
        glDeleteProgram(p);
        throw std::runtime_error(std::string("Program failed: ") + log);
    }
    return p;
}
GLuint program(const char *vs, const char *fs) {
    return link({{GL_VERTEX_SHADER, vs}, {GL_FRAGMENT_SHADER, fs}});
}
GLuint compute(const char *cs) { return link({{GL_COMPUTE_SHADER, cs}}); }

// Nearest-rank percentiles match the guide's frame-time example.
static double percentile(std::vector<double> data, int pct) {
    auto it = data.begin() + ((data.size() * pct + 99) / 100 - 1);
    std::nth_element(data.begin(), it, data.end());
    return *it;
}
void Result::samples(std::string name, std::string unit, std::vector<double> a, std::vector<double> b) {
    check(!a.empty() && a.size() == b.size(), "Unpaired samples for " + name);
    metric(name, unit, percentile(a, 50), percentile(b, 50));
    series.push_back({name, unit, std::move(a), std::move(b)});
}
void Result::cpu(std::string name, const std::function<void(int)> &fn, int repeats, int warmups, bool drain) {
    std::vector<double> v[2];
    for (int pair = -warmups; pair < repeats; ++pair)
        for (int pass = 0; pass < 2; ++pass) {
            int side = (pair & 1) ^ pass;
            if (drain)
                glFinish();
            auto start = Clock::now();
            fn(side);
            auto end = Clock::now();
            if (pair >= 0)
                v[side].push_back(std::chrono::duration<double, std::milli>(end - start).count());
        }
    samples(name, "ms", std::move(v[0]), std::move(v[1]));
}
void Result::gpu(std::string name, const std::function<void(int)> &fn, int repeats, int warmups, int batch) {
    std::vector<double> v[2];
    for (int pair = 0; pair < warmups; ++pair)
        for (int pass = 0; pass < 2; ++pass)
            fn((pair & 1) ^ pass);
    glFinish();
    // Read the queries only after both alternatives have submitted all their work.
    std::vector<GLuint> q(repeats * 2);
    glGenQueries(GLsizei(q.size()), q.data());
    for (int pair = 0; pair < repeats; ++pair)
        for (int pass = 0; pass < 2; ++pass) {
            int side = (pair & 1) ^ pass;
            glBeginQuery(GL_TIME_ELAPSED, q[2 * pair + side]);
            for (int i = 0; i < batch; ++i)
                fn(side);
            glEndQuery(GL_TIME_ELAPSED);
        }
    for (int pair = 0; pair < repeats; ++pair)
        for (int side = 0; side < 2; ++side) {
            GLuint64 ns = 0;
            glGetQueryObjectui64v(q[2 * pair + side], GL_QUERY_RESULT, &ns);
            check(ns > 0, "GPU interval below timer resolution for " + name);
            v[side].push_back(double(ns) / 1e6 / batch);
        }
    glDeleteQueries(GLsizei(q.size()), q.data());
    glcheck("GPU time");
    samples(name, "ms", std::move(v[0]), std::move(v[1]));
}

std::string cpu_name() {
    std::string cpu = "unknown", line;
    std::ifstream info("/proc/cpuinfo");
    while (std::getline(info, line))
        if (line.find("model name") == 0 && line.find(": ") != std::string::npos) {
            cpu = line.substr(line.find(": ") + 2);
            break;
        }
    return cpu;
}

void save(const std::filesystem::path &out, int id, const Result &r) {
    glcheck("end of experiment");
    const auto n = r.frames[0].size();
    check(n > 0 && n <= 120 && n == r.frames[1].size(), "Invalid pair length");
    for (int s : {0, 1}) {
        std::ofstream f(out / ("side" + std::to_string(s) + ".rgba"), std::ios::binary);
        for (auto &img : r.frames[s]) {
            check(img.size() == W * H * 4, "Invalid pixel buffer");
            f.write(reinterpret_cast<const char *>(img.data()), img.size());
        }
        f.close();
        check(f.good(), "Cannot write voxel frames");
    }
    check(!r.series.empty() && !r.metrics.empty(), "Missing measurements");
    const auto cpu = cpu_name();
    std::ofstream f(out / "measurements.tsv");
    f << std::setprecision(15) << "case\tstatistic\tmetric\tunit\tA\tB\n";
    auto row = [&](const std::string &kind, const std::string &label, const std::string &unit, double a,
                   double b) {
        check(!label.empty() && label.find_first_of("\t\r\n") == std::string::npos && !unit.empty() &&
                  unit.find_first_of("\t\r\n") == std::string::npos && std::isfinite(a) && std::isfinite(b),
              "Invalid metric " + label);
        f << id << '\t' << kind << '\t' << label << '\t' << unit << '\t' << a << '\t' << b << '\n';
    };
    std::set<std::string> labels;
    for (const auto &m : r.metrics) {
        check(labels.insert(m.name).second, "Duplicate measurement " + m.name);
        auto series =
            std::find_if(r.series.begin(), r.series.end(), [&](const auto &s) { return s.name == m.name; });
        row(series == r.series.end() ? "value" : "median", m.name, m.unit, m.a, m.b);
        std::cout << m.name << "  " << m.a << " / " << m.b << " " << m.unit << '\n';
    }
    for (const auto &s : r.series) {
        check(labels.count(s.name) && s.a.size() == s.b.size() && !s.a.empty(), "Incomplete " + s.name);
        row(s.a.size() < 100 ? "max" : "p99", s.name, s.unit, percentile(s.a, 99), percentile(s.b, 99));
        for (size_t i = 0; i < s.a.size(); ++i)
            row(std::to_string(i + 1), s.name, s.unit, s.a[i], s.b[i]);
    }
    for (auto pair : {std::make_pair("CPU", cpu), std::make_pair("GPU", gl_string(GL_RENDERER)),
                      std::make_pair("OpenGL", gl_string(GL_VERSION))})
        f << id << "\tdevice\t" << pair.first << "\t-\t" << pair.second << '\t' << pair.second << '\n';
    f.close();
    check(f.good(), "Cannot write voxel measurements");
}
} // namespace vox
