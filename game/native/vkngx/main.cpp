#include "images.hpp"

// Each process owns one NGX feature and one history. All comparisons run at
// a fixed 60 Hz simulation step. Keep one frame in five for the wiki GIF.
static void create(Device &gpu, Images &img, int id) {
  const int flags = NVSDK_NGX_DLSS_Feature_Flags_IsHDR |
                    NVSDK_NGX_DLSS_Feature_Flags_MVLowRes |
                    (id == 292 ? 0 : NVSDK_NGX_DLSS_Feature_Flags_AutoExposure);
  // Request supported transformer presets explicitly. With SDK 310.9.16 the
  // automatic Performance and RR choices reported internal Vulkan layout
  // diagnostics on our Linux test driver. Preserve the requested scale mode.
  if (id == 292) {
    gpu.params->Set(
        NVSDK_NGX_Parameter_RayReconstruction_Hint_Render_Preset_DLAA,
        unsigned(NVSDK_NGX_RayReconstruction_Hint_Render_Preset_E));
  } else {
    gpu.params->Set(
        id == 215 ? NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_Performance
                  : NVSDK_NGX_Parameter_DLSS_Hint_Render_Preset_DLAA,
        unsigned(NVSDK_NGX_DLSS_Hint_Render_Preset_K));
  }
  gpu.begin();
  if (id == 292) {
    NVSDK_NGX_DLSSD_Create_Params c{};
    c.InDenoiseMode = NVSDK_NGX_DLSS_Denoise_Mode_DLUnified;
    c.InRoughnessMode = NVSDK_NGX_DLSS_Roughness_Mode_Packed;
    c.InUseHWDepth = NVSDK_NGX_DLSS_Depth_Type_HW;
    c.InWidth = img.width;
    c.InHeight = img.height;
    c.InTargetWidth = W;
    c.InTargetHeight = H;
    c.InPerfQualityValue = NVSDK_NGX_PerfQuality_Value_DLAA;
    c.InFeatureCreateFlags = flags;
    NGX_OK(NGX_VULKAN_CREATE_DLSSD_EXT1(gpu.dev, gpu.cmd, 1, 1, &gpu.handle,
                                        gpu.params, &c));
  } else {
    NVSDK_NGX_DLSS_Create_Params c{};
    c.Feature.InWidth = img.width;
    c.Feature.InHeight = img.height;
    c.Feature.InTargetWidth = W;
    c.Feature.InTargetHeight = H;
    c.Feature.InPerfQualityValue = id == 215
                                       ? NVSDK_NGX_PerfQuality_Value_MaxPerf
                                       : NVSDK_NGX_PerfQuality_Value_DLAA;
    c.InFeatureCreateFlags = flags;
    NGX_OK(NGX_VULKAN_CREATE_DLSS_EXT1(gpu.dev, gpu.cmd, 1, 1, &gpu.handle,
                                       gpu.params, &c));
  }
  require(gpu.handle, "NGX returned no feature handle");
  gpu.submit();
  std::cout << "NGX created "
            << (id == 215   ? "Super Resolution (Performance)"
                : id == 291 ? "DLAA"
                            : "Ray Reconstruction (native)")
            << " " << img.width << "x" << img.height << " -> " << W << "x" << H
            << std::endl;
}

template <class T> static void history(T &e, Images &img, const Frame &f) {
  e.pInDepth = img.input(Depth);
  e.pInMotionVectors = img.input(Motion);
  e.InMVScaleX = e.InMVScaleY = 1.0f;
  e.InJitterOffsetX = f.jitter[0];
  e.InJitterOffsetY = f.jitter[1];
  e.InReset = f.tick == 0;
  e.InRenderSubrectDimensions = {img.width, img.height};
  e.InFrameTimeDeltaInMsec = 1000.f / 60;
  e.InPreExposure = e.InExposureScale = 1.f;
}

static void evaluate(Device &gpu, Images &img, const Frame &f) {
  if (f.id == 292) {
    // The +Z camera is fixed at the origin. Row-vector matrices match
    // the focal length and the [0,1] near/far depth in the input pass.
    constexpr float nearZ = .1f, farZ = 1000.f, k = farZ / (farZ - nearZ);
    float view[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    float clip[16] = {600.f / W, 0, 0, 0, 0, 600.f / H, 0,          0,
                      0,         0, k, 1, 0, 0,         -k * nearZ, 0};
    NVSDK_NGX_VK_DLSSD_Eval_Params e{};
    history(e, img, f);
    e.pInColor = img.input(Color);
    e.pInOutput = img.input(Reconstructed);
    e.pInDiffuseAlbedo = img.input(Diffuse);
    e.pInSpecularAlbedo = img.input(Specular);
    e.pInNormals = img.input(Normals);
    e.pInSpecularHitDistance = img.input(Hit);
    e.pInWorldToViewMatrix = view;
    e.pInViewToClipMatrix = clip;
    NGX_OK(NGX_VULKAN_EVALUATE_DLSSD_EXT(gpu.cmd, gpu.handle, gpu.params, &e));
  } else {
    NVSDK_NGX_VK_DLSS_Eval_Params e{};
    history(e, img, f);
    e.Feature.pInColor = img.input(Color);
    e.Feature.pInOutput = img.input(Reconstructed);
    NGX_OK(NGX_VULKAN_EVALUATE_DLSS_EXT(gpu.cmd, gpu.handle, gpu.params, &e));
  }
}

static float halton(int i, int base) {
  float f = 1, number = 0;
  while (i) {
    f /= base;
    number += f * (i % base);
    i /= base;
  }
  return number - .5f;
}

struct Audit {
  uint64_t changed = 0, leftNoise = 0, rightNoise = 0;
  std::vector<uint8_t> previous;
  void add(const uint8_t *pair, int id) {
    unsigned different = 0;
    std::array<unsigned, 2> lo{255, 255}, hi{};
    for (size_t i = 0; i < bytes; i += 4) {
      unsigned peak = 0;
      for (size_t side = 0; side < 2; ++side) {
        const auto *p = pair + i + side * bytes;
        if (p[3] != 255)
          throw std::runtime_error("Unwritten or nonfinite output pixel");
        unsigned luma = (p[0] + 2 * p[1] + p[2]) / 4;
        lo[side] = std::min(lo[side], luma);
        hi[side] = std::max(hi[side], luma);
      }
      for (int c = 0; c < 3; ++c)
        peak = std::max(
            peak, unsigned(std::abs(int(pair[i + c]) - pair[bytes + i + c])));
      if (peak > 4)
        ++different;
      if (id == 292 && i >= bytes * 2 / 3 && !previous.empty()) {
        leftNoise += std::abs(int(pair[i + 1]) - previous[i + 1]);
        rightNoise +=
            std::abs(int(pair[i + bytes + 1]) - previous[i + bytes + 1]);
      }
    }
    for (int s : {0, 1})
      require(hi[s] - lo[s] > 60, "Degenerate image");
    require(different > 100, "No measurable feature contribution");
    changed += different;
    if (id == 292)
      previous.assign(pair, pair + bytes * 2);
  }
};

int main(int argc, char **argv) try {
  require(argc == 3, "Expected an output folder and an example number");
  int id = std::stoi(argv[2]);
  require(id == 215 || id == 291 || id == 292, "Not an NGX comparison");
  const fs::path out = argv[1];
  Device gpu;
  gpu.start(out, id == 292);
  Images img(gpu, id == 215);
  img.initialize();
  create(gpu, img, id);
  std::ofstream a(out / "a.rgba", std::ios::binary),
      b(out / "b.rgba", std::ios::binary);
  a.exceptions(std::ios::failbit | std::ios::badbit);
  b.exceptions(std::ios::failbit | std::ios::badbit);
  const int frames = id == 292 ? 17 : 24;
  const int warmup = id == 292 ? 40 : 120;
  const int ticks = warmup + 5 * (frames - 1) + 1;
  Audit audit;
  int saved = 0;
  for (int tick = 0; tick < ticks; tick++) {
    const bool save = tick >= warmup && (tick - warmup) % 5 == 0;
    const int phase = tick % (id == 291 ? 8 : 32) + 1;
    Frame state{{halton(phase, 2), halton(phase, 3)}, tick, id};
    gpu.begin();
    img.draw(state);
    evaluate(gpu, img, state);
    if (save)
      img.readback();
    gpu.submit();
    if (!save)
      continue;
    const auto *pair = img.pixels();
    audit.add(pair, id);
    a.write(reinterpret_cast<const char *>(pair), bytes);
    b.write(reinterpret_cast<const char *>(pair + bytes), bytes);
    ++saved;
  }
  a.close();
  b.close();
  require(saved == frames, "Incomplete NGX output");
  std::cout << ticks << " successful NGX evaluations at 60 Hz simulation, "
            << saved << " recorded pairs, " << audit.changed
            << " changed pixels across captured frames\n";
  if (id == 292) {
    std::cout << "Bottom third interframe green-channel absolute change, noisy "
                 "/ reconstructed "
              << audit.leftNoise << " / " << audit.rightNoise << std::endl;
    require(audit.rightNoise > 0 && audit.rightNoise < audit.leftNoise,
            "Reflected light did not stabilize");
  }
  NGX_OK(NVSDK_NGX_VULKAN_ReleaseFeature(gpu.handle));
  gpu.handle = nullptr;
  return 0;
} catch (const std::exception &e) {
  std::cerr << e.what() << '\n';
  return 1;
}
