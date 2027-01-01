#pragma once
#include "bench.h"

namespace vox {
// Resident mesh with a static directional shadow map. draw() writes the shared
// canvas. Use read_pixels() afterward if a CPU copy is needed.
class Landscape {
  public:
    explicit Landscape(const Triangles &mesh);
    Landscape(const Landscape &) = delete;
    Landscape &operator=(const Landscape &) = delete;
    ~Landscape();
    void draw(Camera camera, bool shadows = true, float fog = 1.f) const;

  private:
    GLuint vao = 0, buffer = 0, shadow = 0;
    GLsizei count = 0, lampCount = 0;
    V3 lamps[16]{};
};
Image render(const Triangles &mesh, Camera camera, bool shadows, float fog);
} // namespace vox
