// Offscreen Direct3D 12 run. source.cpp supplies the same camera, shuttle
// motion and 2x bilinear reference as the other temporal upscaling example.
#include "storage.hpp"
#include <xess/xess_d3d12.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <vector>

namespace {
constexpr UINT width = 288, height = 144, outW = 576, outH = 288;
constexpr int warmup = 120, samples = 24, stride = 5;
constexpr int ticks = warmup + (samples - 1) * stride + 1;
constexpr size_t inPixels = width * height, outBytes = outW * outH * 4;

void checkXe(xess_result_t code, const char* name) {
    if (code != XESS_RESULT_SUCCESS)
        throw std::runtime_error(std::string(name) + " returned XeSS error " + std::to_string(code));
}
#define XE(call) checkXe((call), #call)

struct XeSS {
    HMODULE dll{};
    xess_context_handle_t context{};
    decltype(&xessD3D12Execute) execute{};
    decltype(&xessDestroyContext) destroy{};

    ~XeSS() {
        if (context) destroy(context);
        if (dll) FreeLibrary(dll);
    }

    template<class T> T get(const char* name) {
        auto proc = GetProcAddress(dll, name);
        require(proc != nullptr, std::string("Missing Intel XeSS-SR export ") + name);
        return reinterpret_cast<T>(proc);
    }
    void start(ID3D12Device* device) {
        // Load only the runtime installed next to this executable.
        wchar_t path[32768]{};
        const auto n = GetModuleFileNameW(nullptr, path, 32768);
        require(n > 0 && n < 32768, "Cannot locate the XeSS runner");
        std::wstring file(path, n);
        file = file.substr(0, file.find_last_of(L"\\/") + 1) + L"libxess.dll";
        dll = LoadLibraryW(file.c_str());
        if (!dll) throw std::runtime_error("Cannot load libxess.dll, Win32 " + std::to_string(GetLastError()));
#define INTEL(name) get<decltype(&name)>(#name)
        execute = INTEL(xessD3D12Execute);
        destroy = INTEL(xessDestroyContext);
        xess_version_t version{};
        XE(INTEL(xessGetVersion)(&version));
        std::printf("Intel XeSS-SR runtime %u.%u.%u\n", version.major, version.minor, version.patch);
        XE(INTEL(xessD3D12CreateContext)(device, &context));
        require(context != nullptr, "Missing XeSS context");
        XE(INTEL(xessSetLoggingCallback)(context, XESS_LOGGING_LEVEL_WARNING,
            [](const char* msg, xess_logging_level_t level) {
                std::fprintf(stderr, "Intel XeSS log %d %s\n", int(level), msg);
            }));
        xess_d3d12_init_params_t init{};
        init.outputResolution = {outW, outH};
        init.qualitySetting = XESS_QUALITY_SETTING_BALANCED;
        init.creationNodeMask = init.visibleNodeMask = 1;
        // Linear light, direct exposure, conventional depth, undilated motion
        // at input resolution. No frame generation or driver sharpening.
        // Use the default HDR path. Our FP16 tram uses linear scRGB in [0,2].
        init.initFlags = XESS_INIT_FLAG_NONE;
        xess_2d_t optimal{}, minSize{}, maxSize{};
        XE(INTEL(xessGetOptimalInputResolution)(context, &init.outputResolution, init.qualitySetting,
                                               &optimal, &minSize, &maxSize));
        std::printf("Balanced recommended %u x %u, range %u x %u to %u x %u\n",
                    optimal.x, optimal.y, minSize.x, minSize.y, maxSize.x, maxSize.y);
        require(optimal.x == width && optimal.y == height,
                "XeSS preset does not match the 288 x 144 tram stream");
        XE(INTEL(xessD3D12Init)(context, &init));
        xess_d3d12_init_params_t actual{};
        XE(INTEL(xessD3D12GetInitParams)(context, &actual));
        require(actual.outputResolution.x == outW && actual.outputResolution.y == outH &&
                actual.qualitySetting == init.qualitySetting && actual.initFlags == init.initFlags,
                "Unexpected XeSS initialization parameters");
        std::printf("Initialized Intel XeSS-SR Balanced at %u x %u -> %u x %u\n",
                    width, height, outW, outH);
#undef INTEL
    }

    void close() {
        auto finalStatus = destroy(context);
        context = nullptr;
        XE(finalStatus);
    }
};

// Decode binary16 only after XeSS has written the complete output. Match
// present.comp's linear-to-sRGB transform without adding a sharpening pass.
struct Display {
    std::array<uint8_t, 65536> srgb{};
    Display() {
        for (int h = 1; h <= 0x7bff; ++h) {
            int exponent = h >> 10;
            float v = std::ldexp(float((h & 1023) + (exponent ? 1024 : 0)),
                                 exponent ? exponent - 25 : -24);
            v = std::min(v * .5f, 1.f); // Same SDR conversion as source.comp.
            float c = v < .0031308f ? 12.92f * v : 1.055f * std::pow(v, 1.f / 2.4f) - .055f;
            srgb[h] = static_cast<uint8_t>(std::lround(255.f * c));
        }
    }
    void convert(Texture& t, uint8_t* dest) const {
        uint8_t* bytes = nullptr;
        const D3D12_RANGE read{0, SIZE_T(t.totalBytes)};
        DX(t.readback->Map(0, &read, reinterpret_cast<void**>(&bytes)));
        bool finite = true;
        for (UINT y = 0; y < outH; ++y) {
            const auto* src = reinterpret_cast<const uint16_t*>(
                bytes + t.footprint.Offset + y * t.footprint.Footprint.RowPitch);
            for (UINT x = 0; x < outW; ++x) {
                for (int c = 0; c < 3; ++c) {
                    uint16_t h = src[x * 4 + c];
                    finite &= (h & 0x7c00) != 0x7c00;
                    *dest++ = srgb[h];
                }
                *dest++ = 255;
            }
        }
        const D3D12_RANGE noWrite{0, 0};
        t.readback->Unmap(0, &noWrite);
        require(finite, "Non-finite or unwritten XeSS color output");
    }
};

struct Audit {
    uint64_t changed = 0;
    int frameCount = 0;
    std::vector<uint8_t> last;
    void inspect(const std::vector<uint8_t>& a, const std::vector<uint8_t>& b) {
        unsigned different = 0, peakMotion = 0, error = 0;
        int dark = 255, light = 0;
        for (size_t i = 0; i < outBytes; i += 4) {
            int delta = 0;
            for (int c = 0; c < 3; ++c) {
                int d = std::abs(int(a[i+c]) - int(b[i+c]));
                delta = std::max(delta, d);
                error += d;
                if (!last.empty())
                    peakMotion = std::max(peakMotion, unsigned(std::abs(int(last[i+c]) - int(b[i+c]))));
            }
            different += delta > 4;
            int luma = (b[i] + 2 * b[i+1] + b[i+2]) / 4;
            dark = std::min(dark, luma);
            light = std::max(light, luma);
        }
        require(light - dark > 60 && different > 100, "Blank output or no XeSS contribution");
        require(error < (outBytes / 4) * 3 * 40, "Reconstruction no longer matches the input scene");
        require(last.empty() || peakMotion > 8, "Frozen output");
        last = b;
        changed += different;
        ++frameCount;
    }
};
} // namespace

int main() try {
    std::setvbuf(stdout, nullptr, _IONBF, 0);
    Commands gpu;
    gpu.start();
    Texture color, motion, depth, result;
    XeSS engine;
    engine.start(gpu.device.Get());
    color.make(gpu.device.Get(), width, height, DXGI_FORMAT_R16G16B16A16_FLOAT);
    motion.make(gpu.device.Get(), width, height, DXGI_FORMAT_R16G16_FLOAT);
    depth.make(gpu.device.Get(), width, height, DXGI_FORMAT_R32_FLOAT);
    result.make(gpu.device.Get(), outW, outH, DXGI_FORMAT_R16G16B16A16_FLOAT, true);
    std::ifstream source("tram.bin", std::ios::binary | std::ios::ate);
    std::ifstream reference("a.rgba", std::ios::binary | std::ios::ate);
    require(source.tellg() == std::streamoff(ticks * (8 + 16 * inPixels)), "Missing or incomplete tram.bin");
    require(reference.tellg() == std::streamoff(samples * outBytes), "Invalid bilinear reference");
    source.seekg(0);
    reference.seekg(0);
    source.exceptions(std::ios::badbit | std::ios::failbit);
    reference.exceptions(std::ios::badbit | std::ios::failbit);
    std::ofstream output("b.rgba", std::ios::binary);
    output.exceptions(std::ios::badbit | std::ios::failbit);
    std::vector<uint8_t> payload(16 * inPixels), a(outBytes), b(outBytes);
    Display display;
    Audit audit;
    for (int tick = 0; tick < ticks; ++tick) {
        const bool save = tick >= warmup && (tick - warmup) % stride == 0;
        float jitter[2];
        source.read(reinterpret_cast<char*>(jitter), sizeof(jitter));
        source.read(reinterpret_cast<char*>(payload.data()), payload.size());
        require(std::abs(jitter[0]) <= .5f && std::abs(jitter[1]) <= .5f, "Invalid temporal jitter");
        gpu.begin();
        auto* cmd = gpu.list.Get();
        color.send(cmd, payload.data());
        motion.send(cmd, payload.data() + 8 * inPixels);
        depth.send(cmd, payload.data() + 12 * inPixels);
        result.copy(cmd, false);
        xess_d3d12_execute_params_t exec{};
        exec.pColorTexture = color.image.Get();
        exec.pVelocityTexture = motion.image.Get();
        exec.pDepthTexture = depth.image.Get();
        exec.pOutputTexture = result.image.Get();
        // A projected shift of +j means the input sample was evaluated at
        // center - j. Velocity maps the current pixel to the previous frame
        // in input pixels and intentionally excludes this subpixel shift.
        exec.jitterOffsetX = jitter[0];
        exec.jitterOffsetY = jitter[1];
        exec.inputWidth = width;
        exec.inputHeight = height;
        exec.exposureScale = 1.f;
        exec.resetHistory = tick == 0;
        XE(engine.execute(engine.context, cmd, &exec));
        if (save) result.copy(cmd, true);
        gpu.submitAndWait();
        if (!save) continue;
        display.convert(result, b.data());
        reference.read(reinterpret_cast<char*>(a.data()), a.size());
        audit.inspect(a, b);
        output.write(reinterpret_cast<const char*>(b.data()), b.size());
    }
    output.close();
    engine.close();
    require(audit.frameCount == samples, "Incomplete XeSS readback");
    std::printf("%d XeSS-SR evaluations including %d warmup, %d verified pairs, "
                "%llu pixels changed across the pairs\n", ticks, warmup, samples,
                static_cast<unsigned long long>(audit.changed));
    return 0;
} catch (const std::exception& e) {
    std::fprintf(stderr, "XeSS-SR demo failed: %s\n", e.what());
    return 1;
}
