[Home](README.md) · [Find a problem](INDEX.md#find-a-problem) · [Run a comparison](game/README.md)

# Which examples run the real technique?

Of the 201 examples originally marked as teaching models, **183 now run new implementations** and **13 already ran the technique and passed additional checks**. The remaining **5** are listed first. Each link opens the comparison.

Try [#79 Hardware Ray Tracing](wiki/lighting/rays.md#item-79) for hardware reflections, [#289 NVIDIA Image Scaling (NIS)](wiki/picture/upscaling.md#item-289) for NVIDIA’s actual scaling shader, [#324 Frame debugger (RenderDoc)](wiki/speed/measure.md#item-324) for a mistake caught in a recorded frame, or [#573 Adaptive Music](wiki/sound/mix.md#item-573) to hear the music change on the beat.

**NVIDIA comparisons** · [DLSS Super Resolution](wiki/picture/upscaling.md#item-215) · [DLAA](wiki/picture/jaggies.md#item-291) · [Ray Reconstruction](wiki/lighting/noise.md#item-292) · [NRD](wiki/lighting/noise.md#item-91) · [Setup and credits](game/README.md#nvidia-sdk-examples)

**Presentation and loading** · [VSync](wiki/speed/display.md#item-318) · [Low latency](wiki/speed/display.md#item-322) · [DirectStorage](wiki/speed/loading.md#item-329)

**Windows libraries on Linux** · [HBAO+](wiki/lighting/contact.md#item-58) · [XeSS](wiki/picture/upscaling.md#item-217) · [Setup and credits](game/README.md#windows-sdk-examples)

## First-person audio

All [56 listening tests](wiki/acoustics/README.md) run [native code](game/native/acoustics/main.cpp). Each one renders both sides to stereo. The [Godot replay](game/acoustics.gd) switches at the same sample position, displays both channel envelopes and exports the measured recordings.

| Tests | How to check the change |
| --- | --- |
| [624–633](game/native/acoustics/paths.cpp) | Trace air paths, opening size, wall thickness, loss by frequency, arrival direction and delay in voxel grids. |
| [634–641](game/native/acoustics/echoes.cpp) | Count valid reflection paths and exposed faces, measure connected volume and listen to decays across a doorway. |
| [642–649](game/native/acoustics/spatial.cpp) | Compare measured KEMAR ear responses, a selectable listener profile and scripted turns. Inspect the six discrete channels in 649. |
| [650–659](game/native/acoustics/impacts.cpp) | Change tool materials, virtual mass, fracture timing and loads. Follow the secondary impacts of falling fragments. |
| [660–665](game/native/acoustics/motion.cpp) | Move across different surfaces and compare contact timing, pack motion, breathing and falls. |
| [666–671](game/native/acoustics/nature.cpp) | Change habitats, gusts, rainfall surfaces, animal behavior and depth. |
| [672–679](game/native/acoustics/mix.cpp) | Compare priority, filtering, distant voices, worker scheduling, edit caching, clustering, trace overhead and a simulated uneven output. |

The [first-person benchmark](game/README.md#first-person-audio-benchmark) reruns a seeded path through ten scenes. The [mixer](game/native/acoustics/tour.cpp) and [frame timing](game/native/acoustics/frames.cpp) have separate controls. The [optional software loopback](game/native/acoustics/loopback/runner.py) records actual callback timing and lost returns. The examples use synthesized sound effects, approximate materials and a scripted listener. Human localization accuracy and hardware latency remain unmeasured.

## Voxel experiments

All [40 voxel comparisons](wiki/voxel/README.md) run native algorithms. The [benchmark program](game/native/voxel/main.cpp) renders each side with OpenGL, records measured intervals and checks the results. [Godot](game/voxel.gd) replays the saved frames with matching numbers. The original 201-model inventory above is unchanged.

| Examples | What the program checks |
| --- | --- |
| [584–588 and 591](game/native/voxel/terrain.cpp) | Reconstructs exposed faces with their materials, checks changed chunks against full rebuilds and verifies that the worker actually runs on a different thread. |
| [589, 597 and 612–614](game/native/voxel/gpu_geometry.cpp) | Compares pixels, checks GPU-generated face records against the CPU and times actual draw, mapping and allocation operations. |
| [590, 592–596 and 615](game/native/voxel/storage.cpp) | Checks cave visibility, reconstructed cells, box overlaps, first hits and scalar versus SIMD output. |
| [598–601](game/native/voxel/lighting.cpp) | Tests corner occlusion, light propagation around solid cells, colored channels and sky directions. |
| [602–607](game/native/voxel/materials.cpp) | Checks wall and trim geometry, texture coverage, variation, material blending and agreement along water edges. |
| [608–611](game/native/voxel/smooth.cpp) | Measures surface placement error, counts unmatched seam edges and checks the coarse grid and triangle count. |
| [616–617 and 621–623](game/native/voxel/profiling.cpp) | Reads device timestamps, adjusts shadow sampling, compares reordered shader results, validates copied IDs and isolates static mesh preparation. |
| [618–620](game/native/voxel/effects.cpp) | Measures shadow movement and foliage coverage. Checks every frame with temporal culling against the same view drawn using only camera bounds. |

The [reusable route](game/README.md#voxel-benchmark) compares unit faces with merged rectangles. The [raw frame log](comparisons/measurements/valley/frames.tsv) records CPU submission, GPU drawing and edit work alongside the total time including the wait for completion. The recorded results apply to the specified workloads and hardware.

## Remaining teaching models

These limits apply to this game and capture setup. A lookalike can explain the goal, but it cannot establish what a specific product would draw, how fast it would run or what a device would feel like.

### Unreal Engine

| Comparison | What you can see now | What is missing and why |
| --- | --- | --- |
| <a name="model-12"></a>[#12 Lumen-style Hybrid GI](wiki/lighting/indirect.md#item-12) | A mirror checks the screen and follows one ray when it misses. | A [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-global-illumination-and-reflections-in-unreal-engine) comparison needs the Unreal renderer, its scene representation and its lighting history. A single fallback ray cannot demonstrate the full lighting system. |
| <a name="model-38"></a>[#38 MegaLights-style Stochastic Lighting](wiki/lighting/many.md#item-38) | Eight lamps share a small shadow budget. | [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) needs a supported Unreal rendering configuration. The local sampler cannot establish which lights that renderer picks or how it filters their shadows. |

### Apple hardware

| Comparison | What you can see now | What is missing and why |
| --- | --- | --- |
| <a name="model-290"></a>[#290 MetalFX upscaling](wiki/picture/upscaling.md#item-290) | A spatial filter enlarges one small frame. | [MetalFX](https://developer.apple.com/documentation/metalfx) requires an Apple Metal environment. This Linux Vulkan capture cannot run that framework. |

### Displays

| Comparison | What you can see now | What is missing and why |
| --- | --- | --- |
| <a name="model-298"></a>[#298 HDR display output (HDR10, scRGB)](wiki/picture/brightness.md#item-298) | An SDR preview illustrates the loss of bright detail. | The saved PNG and GIF path cannot establish HDR10 or scRGB presentation. A real test needs an HDR output chain, a suitable display and a way to verify its brightness. |
| <a name="model-319"></a>[#319 Variable refresh rate (VRR, FreeSync, G-SYNC)](wiki/speed/display.md#item-319) | A timeline compares fixed and variable refresh intervals. | A private virtual display and fixed-rate GIF cannot demonstrate a panel changing its refresh. A VRR display and measured presentation intervals are needed. |

## How to interpret the working examples

**A working technique can be small.** For example, [#10 Voxel GI (VXGI)](wiki/lighting/indirect.md#item-10) uses a small voxel grid and [#432 Rollback netcode (GGPO)](wiki/logic/lag.md#item-432) exchanges actual serialized commands inside one process. They show how the algorithm changes the result. They cannot predict a large scene’s frame rate or a network connection’s delay.

**Check the product name.** The examples for [#140 Virtual Geometry (Nanite-style)](wiki/speed/distance.md#item-140), [#293 Multi Frame Generation (MFG)](wiki/speed/display.md#item-293) and [#503 Niagara-style VFX](wiki/art/effects.md#item-503) use original implementations of the underlying techniques. They do not run Unreal Nanite, NVIDIA DLSS Multi Frame Generation or the Niagara editor. The same distinction applies to the independent voxel and rollback code.

**Look at the evidence.** The Vulkan cases record GPU results. A count of shader runs covers a particular draw. It does not measure the whole frame. The [replay guide](game/README.md#native-vulkan-examples) lists hardware and build requirements.

## Existing implementations checked

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#25 IES Light Profiles](wiki/lighting/direction.md#item-25) | The photometric lookup reproduces the measured 1 and 1609 candela directions and the wall’s dark band between lobes. | [Game](game/illumination.gd) |
| [#35 Tiled Lighting](wiki/lighting/many.md#item-35) | The outlined tile keeps 8 of 18 lights and the check compares all 8640 shaded pixels with the complete light sum. | [Game](game/illumination.gd) |
| [#36 Many-Light Sampling](wiki/lighting/many.md#item-36) | The count drops from 93312 to 31104 light evaluations and the check compares both the mean color and pixel errors with the full sum. | [Game](game/illumination.gd) |
| [#78 Specular Anti-Aliasing](wiki/lighting/mirrors.md#item-78) | The shader averages a five by five grid of subpixel specular samples, and an independent highlight probe checks the reduction in peak energy. | [Game](game/occlusion.gd) |
| [#81 BVH (Bounding Volume Hierarchy)](wiki/lighting/rays.md#item-81) | The hierarchy skips entire groups of triangles, and the nearest hit agrees with an exhaustive search at every replay step. | [Game](game/occlusion.gd) |
| [#93 Blue Noise Sampling](wiki/lighting/noise.md#item-93) | The best-candidate sampler feeds the ramp and a Fourier check confirms weaker low-frequency clustering at the same 124-point coverage. | [Game](game/occlusion.gd) |
| [#146 Impostors](wiki/speed/distance.md#item-146) | The software projection bakes a transparent view of the same tree mesh, with a checked cutout and a two-triangle card in place of 378 source triangles. | [Game](game/streaming.gd) |
| [#263 Texture compression (BCn, ASTC, ETC2)](wiki/speed/storage.md#item-263) | Godot encodes RGB channels as BC1 and the test checks the 18432-byte compressed payload, 110592-byte source and nonzero decoded crop error. | [Game](game/streaming.gd) |
| [#331 glTF / GLB](wiki/speed/storage.md#item-331) | Godot imports a generated GLB and the checks confirm the binary header, embedded image, two named nodes and an interpolated translation sample. | [Game](game/streaming.gd) |
| [#332 KTX2 and Basis Universal](wiki/speed/storage.md#item-332) | The KTX2 data format descriptor confirms Basis UASTC and the software output blocks are checked as actual BC1 and ETC2 RGB with 8192 bytes each. | [Game](game/streaming.gd) |
| [#333 Mesh compression and quantization](wiki/speed/storage.md#item-333) | The byte array falls from 120 position bytes to 30 and reconstruction verifies both seam widening and the three-axis rounding bound. | [Game](game/streaming.gd) |
| [#385 Perlin and simplex noise](wiki/world/generation.md#item-385) | Godot samples Perlin and OpenSimplex2 fields directly and a replay check recomputes every height and checks the size of neighboring changes. | [Game](game/layout.gd) |
| [#386 Fractal Brownian motion (fBm)](wiki/world/generation.md#item-386) | The replay adds seeded Perlin octaves and checks the layer order, the sum at every grid point and the displayed height map. | [Game](game/layout.gd) |

## New implementations

### Light and shadow

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#3 Baked GI](wiki/lighting/bounce.md#item-3) | The ceiling texture integrates 312 sunlit patches and the check compares its brightest region with the opposite end. | [Game](game/illumination.gd) |
| [#4 Lightmaps](wiki/lighting/bounce.md#item-4) | The check finds shadows at all four projected feet and more than 500 partially shaded texels around the bench. | [Game](game/illumination.gd) |
| [#5 Light Probes](wiki/lighting/bounce.md#item-5) | The courier visits all eight probes and the final coat matches the blue window reading only with sampling enabled. | [Game](game/illumination.gd) |
| [#6 Irradiance Volumes](wiki/lighting/bounce.md#item-6) | The headless replay verifies normalized trilinear weights and independently recomputes the final color from the four corners of the blue face. | [Game](game/illumination.gd) |
| [#7 DDGI (Dynamic Diffuse Global Illumination)](wiki/lighting/indirect.md#item-7) | Ray hits, distance moments and temporal filtering drive the wall texture, which darkens only when probes keep updating. | [Game](game/illumination.gd) |
| [#8 Radiance Cache](wiki/lighting/indirect.md#item-8) | The cache serves seven return visits after eight integrations and every reused color matches a fresh evaluation of all 96 window patches. | [Game](game/illumination.gd) |
| [#9 Surfel GI](wiki/lighting/indirect.md#item-9) | The transfer uses patch area, facing direction and distance, with a stronger red channel near the wall than at the far end of the desk. | [Game](game/illumination.gd) |
| [#10 Voxel GI (VXGI)](wiki/lighting/indirect.md#item-10) | The partition blocks direct light on the far floor while cone tracing through three radiance resolutions brightens the sphere. | [Game](game/illumination.gd) |
| [#16 Skylight Occlusion](wiki/lighting/bounce.md#item-16) | Rays intersect the roof, wall and posts, with the floor texture checked against measured sky visibility under the roof and in the open. | [Game](game/room.gd) |
| [#17 Bent Normals](wiki/lighting/indirect.md#item-17) | The floor bake checks that the average direction bends toward the opening and that its blue contribution reaches the texture. | [Game](game/room.gd) |
| [#18 Spherical Harmonics (SH) Lighting](wiki/lighting/indirect.md#item-18) | The coefficients are convolved with a diffuse response and the check confirms the cool top and warm underside of the helmet. | [Game](game/illumination.gd) |
| [#21 Physical Sun & Sky](wiki/lighting/lamps.md#item-21) | The sun and sky share a spherical atmosphere table whose vertical depths match both density profiles and whose low sun loses more blue light. | [Game](game/harbor.gd) |
| [#33 Light Portals](wiki/lighting/indirect.md#item-33) | Portal sampling sends all 221184 rays through the opening and the check confirms reduced corner variance at the same mean exposure. | [Game](game/illumination.gd) |
| [#34 Clustered Forward / Deferred Lighting](wiki/lighting/many.md#item-34) | The marked cell uses 8 of 18 lamps and a CPU check matches the packed shader lists to all-light shading at 162 points across two depths. | [Game](game/room.gd) |
| [#37 ReSTIR](wiki/lighting/many.md#item-37) | Seeded uniform proposals and weighted reservoir merges transfer the fourth lamp to the marked neighbor on all three lit updates and reject it after switch off. | [Game](game/illumination.gd) |
| [#44 Cascaded Shadow Maps (CSM)](wiki/lighting/shadows.md#item-44) | The check confirms the native shadow modes, ordered splits and the intersection of a ray from the marked slat with the visible deck. | [Game](game/harbor.gd) |
| [#45 Cascade Blending](wiki/lighting/shadows.md#item-45) | Godot blends its directional shadow splits only in B and the checked rail shadow crosses the first split within the enlarged view. | [Game](game/harbor.gd) |
| [#46 Virtual Shadow Maps](wiki/lighting/shadows.md#item-46) | The check finds nine allocated pages out of 30 and resolves all ten projected tread blocks and the gaps after them. | [Game](game/illumination.gd) |
| [#49 Contact Shadows](wiki/lighting/contact.md#item-49) | Thirteen light directions project the eleven moving tread faces, and the check sees partial contact before all eleven reach the floor. | [Game](game/occlusion.gd) |
| [#50 Screen-Space Shadows](wiki/lighting/blockers.md#item-50) | The shader marches through a rasterized height buffer, and a test ray loses its blocker when the rail leaves the buffer. | [Game](game/occlusion.gd) |
| [#51 Distance Field Shadows](wiki/lighting/blockers.md#item-51) | The camera and shadow rays march the same tree distance field, with a test ray through a crown and another through open space. | [Game](game/occlusion.gd) |
| [#52 Capsule Shadows](wiki/lighting/blockers.md#item-52) | The software pass projects swept spheres and merges their silhouettes for each light sample, with a coverage test below the elbow. | [Game](game/occlusion.gd) |
| [#58 HBAO+](wiki/lighting/contact.md#item-58) | The D3D11 scene sends the same depth and projection to NVIDIA HBAO+. A probe checks that the groove below the crystal darkens while the raised edge stays bright. | [Game](game/winhbao.gd) · [Native code](game/native/winhbao/main.cpp) |
| [#59 GTAO](wiki/lighting/contact.md#item-59) | The fragment shader integrates cosine-weighted sky visibility to the horizon in twelve directions, and measured horizon slopes increase across all five slots. | [Game](game/occlusion.gd) |
| [#61 Distance Field AO](wiki/lighting/contact.md#item-61) | Twenty cosine-distributed cones sample a signed box distance field, and the wall gap check distinguishes the moving crate from an empty span. | [Game](game/occlusion.gd) |
| [#62 Baked AO](wiki/lighting/contact.md#item-62) | The setup pass integrates the horizons on both sides of each flute and verifies that the baked groove receives less sky light than a ridge. | [Game](game/occlusion.gd) |
| [#64 Micro-Shadowing](wiki/lighting/contact.md#item-64) | The shader takes normals and light-ray intersections from one height texture, and its sampled rim blocks a grazing ray from the pit. | [Game](game/occlusion.gd) |
| [#65 Horizon-Based Occlusion](wiki/lighting/contact.md#item-65) | The probe integrates blocked sky over 64 directions from the valley profile and its visibility falls as the ridge rises. | [Game](game/occlusion.gd) |
| [#67 Hi-Z SSR](wiki/lighting/mirrors.md#item-67) | The reflected ray traverses a minimum-depth pyramid and returns the same color cell as a linear scan with fewer reads. | [Game](game/occlusion.gd) |
| [#73 Hybrid Reflections (SSR + RT Fallback)](wiki/lighting/mirrors.md#item-73) | The shader samples a rasterized color and depth buffer first, then intersects the lantern plane on misses to recover offscreen pixels. | [Game](game/occlusion.gd) |
| [#74 Stochastic SSR](wiki/lighting/mirrors.md#item-74) | Jittered rays step through the rendered shoreline depth buffer and average actual hits, with distinct depth samples for the tower and sky. | [Game](game/occlusion.gd) |
| [#79 Hardware Ray Tracing](wiki/lighting/rays.md#item-79) | The Vulkan shader traces reflected directions against a triangle acceleration structure and checks each result against a separate scan of the triangles. | [Game](game/vkrays.gd) · [Vulkan](game/native/vkrays/main.cpp) |
| [#80 Ray Queries / Inline Ray Tracing](wiki/lighting/rays.md#item-80) | A Vulkan inline ray query inside the shading pass determines visibility to the sun and the GPU checks hit distances against an independent triangle loop. | [Game](game/vkrays.gd) · [Vulkan](game/native/vkrays/main.cpp) |
| [#82 TLAS / BLAS](wiki/lighting/rays.md#item-82) | A shared triangle hierarchy and an instance hierarchy perform the ray search, with a fixed mesh checksum and hits matching the world triangles. | [Game](game/occlusion.gd) |
| [#87 RT Caustics](wiki/lighting/rays.md#item-87) | Refracted rays intersect the pool floor from the animated wave surface, and the measured ray footprint both contracts and expands. | [Game](game/occlusion.gd) |
| [#90 SVGF / Temporal Denoiser](wiki/lighting/noise.md#item-90) | The temporal pass reprojects earlier moments and rejects disoccluded pixels, with lower measured illumination noise before variance-guided filtering. | [Game](game/occlusion.gd) |
| [#91 NRD (NVIDIA Real-Time Denoisers)](wiki/lighting/noise.md#item-91) | NRD 4.18.0 runs RELAX on a moving wet-floor reflection. The check compares both views to separately traced samples and verifies that the scene above the floor stays identical. | [Game](game/vknrd.gd) · [Vulkan](game/native/vknrd/main.cpp) |
| [#92 Importance Sampling](wiki/lighting/noise.md#item-92) | Dividing each diffuse sample by its angular probability density gives a measured error of 54.1% versus 2.9% across 133 floor positions in this replay. | [Game](game/trace.gd) |
| [#176 Cloud Shadow Projection](wiki/lighting/blockers.md#item-176) | The shader projects a cloud thickness texture along the scene sun direction and its dense center passes less than one fifth of the direct light. | [Game](game/harbor.gd) |
| [#274 Inverse-square falloff](wiki/lighting/lamps.md#item-274) | The scene checks separate lighting masks and a doubled lamp distance, yielding a relative center intensity of 0.25 with inverse-square attenuation. | [Game](game/room.gd) |
| [#278 Light propagation volumes (LPV)](wiki/lighting/indirect.md#item-278) | The volume carries four spherical harmonic coefficients per cell and the twelfth propagation reaches column 12 while column 13 stays dark. | [Game](game/illumination.gd) |
| [#281 Variance shadow maps](wiki/lighting/shadows.md#item-281) | Independent sums at the interior seam match both filtered moments and the bright leak predicted by the variance bound. | [Game](game/illumination.gd) |
| [#284 Screen-space directional occlusion (SSDO)](wiki/lighting/contact.md#item-284) | A 32-direction screen search weights blocked light by direction and uses the first hit color for the bounce from the moving crate. | [Game](game/occlusion.gd) |
| [#292 Ray Reconstruction (DLSS RR)](wiki/lighting/noise.md#item-292) | NGX reconstructs the harbor at native resolution using the same one-ray input as A. The test checks for less variation between frames in the reflected light. | [Game](game/vkngx.gd) · [Vulkan](game/native/vkngx/main.cpp) |

### Materials and textures

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#94 PBR (Physically Based Rendering)](wiki/surfaces/finish.md#item-94) | The shader evaluates Schlick Fresnel and GGX with correlated Smith visibility using the three material inputs and the moving scene light. | [Game](game/surfaces.gd) |
| [#99 Roughness Maps](wiki/surfaces/finish.md#item-99) | The glass shader integrates 128 light samples with a GGX width from the displayed map and the check compares the roughest fingerprint ridge with the border. | [Game](game/surfaces.gd) |
| [#110 Clear Coat](wiki/surfaces/coatings.md#item-110) | A second GGX layer attenuates the base by Fresnel transmission and reflects the same 128 softbox samples with a smaller roughness. | [Game](game/surfaces.gd) |
| [#111 Anisotropy](wiki/surfaces/coatings.md#item-111) | The rotating tangent frame controls anisotropic GGX and Smith masking and the check verifies a constant product of the two slope widths. | [Game](game/surfaces.gd) |
| [#112 Sheen](wiki/surfaces/coatings.md#item-112) | The shader uses the folded mesh normals and moving lamp to evaluate Charlie sheen and the check confirms lit samples at both grazing and frontal angles. | [Game](game/surfaces.gd) |
| [#114 Subsurface Scattering (SSS)](wiki/surfaces/coatings.md#item-114) | Eight depths and 32 incident directions integrate single scattering in the wax with wavelength dependent extinction on both legs of each path. | [Game](game/surfaces.gd) |
| [#115 Screen-Space Subsurface Scattering](wiki/surfaces/coatings.md#item-115) | Each filter reads a fresh framebuffer copy and the check verifies their order, perpendicular axes, shared mask and normalized channel weights. | [Game](game/surfaces.gd) |
| [#116 Translucency](wiki/surfaces/coatings.md#item-116) | A 32 point disk integral accounts for distance and both surface angles before diffuse transmission and the check evaluates the on axis received fraction. | [Game](game/surfaces.gd) |
| [#118 Transmission](wiki/surfaces/coatings.md#item-118) | The same absorption lookup feeds the beam and the card and the check verifies that triple thickness cubes each color’s transmittance. | [Game](game/surfaces.gd) |
| [#119 Multi-Scatter Energy Compensation](wiki/surfaces/finish.md#item-119) | The Kulla–Conty correction restores unit white-room reflectance at four angles and the roughest single reflection agrees with the exact result of 1 minus ln 2. | [Game](game/texture.gd) |
| [#120 GGX / Microfacet BRDF](wiki/surfaces/finish.md#item-120) | The BRDF and graph share a Blinn or GGX table and the check integrates it over projected solid angle and compares the tail. | [Game](game/surfaces.gd) |
| [#128 Deferred Decals](wiki/surfaces/markings.md#item-128) | The CPU reconstructs each visible point from depth, clips the decal to its volume and verifies that the recessed seam stays unpainted before the lighting shader runs. | [Game](game/surfaces.gd) |
| [#133 Curvature Maps](wiki/surfaces/age.md#item-133) | Signed mean curvature passes tests on a dome, a bowl and a plane, and the hatch check confirms that flat paint stays unchanged. | [Game](game/texture.gd) |
| [#267 Weighted blended order-independent transparency (OIT)](wiki/surfaces/alpha.md#item-267) | The shader accumulates weighted color and transmittance at each pane intersection, and reversing the input leaves both unchanged across 117 test points. | [Game](game/texture.gd) |
| [#268 Depth peeling](wiki/surfaces/alpha.md#item-268) | Three CPU depth buffers retain all 52,437 visible fragments and the composite agrees with an independent per-pixel sort at sampled points. | [Game](game/texture.gd) |
| [#271 Diffuse reflection](wiki/surfaces/finish.md#item-271) | The orbit changes the view direction independently of the fixed scene light and the check verifies diffuse and specular gains on both samples. | [Game](game/surfaces.gd) |
| [#272 Lambert shading](wiki/surfaces/finish.md#item-272) | The card keeps its base color while Godot evaluates Lambert lighting and the check verifies its normal at 75 degrees with ambient and specular light disabled. | [Game](game/surfaces.gd) |

### Picture quality and camera

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#215 DLSS Super Resolution](wiki/picture/upscaling.md#item-215) | NVIDIA DLSS Performance mode reconstructs 576 × 288 from 288 × 144. A uses bilinear enlargement. The check rejects missing, nonfinite or unchanged results. | [Game](game/vkngx.gd) · [Vulkan](game/native/vkngx/main.cpp) |
| [#217 XeSS](wiki/picture/upscaling.md#item-217) | Intel XeSS-SR Balanced reconstructs the tram at twice the input width and height. Both views start with the same motion and geometry. The runner verifies the requested size, SDK mode and all 236 evaluations. | [Game](game/winxess.gd) · [Native code](game/native/winxess/main.cpp) |
| [#221 Temporal Reprojection](wiki/picture/ghosting.md#item-221) | Per-pixel lookup uses the previous image and surface transforms. Checks recover every static color while the flashing lamp retains its weighted history. | [Game](game/lens.gd) |
| [#223 Motion Vectors](wiki/picture/ghosting.md#item-223) | The shader projects each mesh at two successive ticks and three motion samples agree with independent camera projections within 0.001 pixel. | [Game](game/optics.gd) |
| [#289 NVIDIA Image Scaling (NIS)](wiki/picture/upscaling.md#item-289) | The official NIS 1.0.3 shader uses both NVIDIA coefficient tables and the native program checks the enlarged sign against bilinear output from the same frame. | [Game](game/vknis.gd) · [Vulkan](game/native/vknis/main.cpp) |
| [#291 DLAA (Deep Learning Anti-Aliasing)](wiki/picture/jaggies.md#item-291) | NGX runs in DLAA mode with matching 576 × 288 input and output. Both views show the same moving wires. The inset copies the resulting pixels at 3×. | [Game](game/vkngx.gd) · [Vulkan](game/native/vkngx/main.cpp) |
| [#297 Contrast Adaptive Sharpening (CAS)](wiki/picture/upscaling.md#item-297) | The CPU filter produces the expected 0.75 red value on a known input, increases weave contrast and leaves the black seam unchanged. | [Game](game/screen.gd) |
| [#444 Auto-Exposure / Eye Adaptation](wiki/picture/brightness.md#item-444) | The log average of 384 linear color samples on the displayed card drives exposure and restores brightness to within four percent of the starting level. | [Game](game/optics.gd) |
| [#445 EV100 Exposure](wiki/picture/brightness.md#item-445) | The exposure calculation reads aperture, shutter time and ISO from the camera and the EV10 to EV9 change doubles the gain before display. | [Game](game/optics.gd) |
| [#446 Local Exposure](wiki/picture/brightness.md#item-446) | A filter measures nearby brightness and adjusts the actual pixels, with checks that the gain follows a mirrored input while the sun and sea stay unchanged. | [Game](game/screen.gd) |
| [#451 Bokeh](wiki/picture/lens.md#item-451) | Depth sets the blur radius and the two equal-area sample patterns pass checks for centering, shape and radial spread. | [Game](game/optics.gd) |
| [#463 White Balance](wiki/picture/color.md#item-463) | The game averages 1,920 rendered card pixels to set the shader gains. The same estimator neutralizes warm and cool test patches and rejects black ones. | [Game](game/lens.gd) |

### Worlds, sky and water

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#165 Physical Sky Atmosphere](wiki/world/sky.md#item-165) | The camera reaches 18 kilometres and the integrated vertical air column above it falls below 13 percent of the sea level column. | [Game](game/harbor.gd) |
| [#166 Rayleigh Scattering](wiki/world/sky.md#item-166) | The shader integrates the Rayleigh phase and extinction along 32 viewing segments using zero or wavelength-dependent molecular scattering coefficients. | [Game](game/harbor.gd) |
| [#167 Mie Scattering](wiki/world/sky.md#item-167) | A numerical Mie calculation supplies the angular scattering table and its integral over all directions is within one percent of unity. | [Game](game/harbor.gd) |
| [#168 Aerial Perspective](wiki/world/sky.md#item-168) | The check confirms native aerial perspective in B and predicts less than half the near ridge contrast at the far ridge from the configured fog density. | [Game](game/harbor.gd) |
| [#169 Height Fog](wiki/world/fog.md#item-169) | The accumulated vertical density used for sloping views agrees with 128 independent samples along both a high and a low path. | [Game](game/harbor.gd) |
| [#170 Exponential Height Fog](wiki/world/fog.md#item-170) | The density table verifies a linear decline or exponential decay and its path integrals agree with independent samples at two heights. | [Game](game/harbor.gd) |
| [#172 Froxel Fog](wiki/world/fog.md#item-172) | The ten layers accumulate scattered light and transmission in a texture, and each boundary matches a separate sum through the debug slice. | [Game](game/optics.gd) |
| [#174 Crepuscular Rays](wiki/world/fog.md#item-174) | Ray tests from the fog volume find four openings in the canopy and only B receives direct sunlight inside the volume. | [Game](game/harbor.gd) |
| [#182 Wind System](wiki/world/weather.md#item-182) | A shared air velocity drives blade springs, flag joints and particle motion and the final check measures their agreement during a rightward gust. | [Game](game/harbor.gd) |
| [#187 Water Caustics](wiki/world/underwater.md#item-187) | Snell’s law redirects 25,600 samples per frame and the check confirms that moving bright spots preserve the same total energy as the flat surface. | [Game](game/water.gd) |
| [#191 Shoreline Waves](wiki/world/water.md#item-191) | A conservative shallow-water solver advances depth and momentum over the ramp and checks that still water remains level while driven waves wet and uncover the beach. | [Game](game/water.gd) |
| [#199 Pivot Painter](wiki/world/weather.md#item-199) | The Blender add-on exported six branch UVs and a floating-point texture whose packed parent links drive the tree through three hinge levels. | [Game](game/land.gd) · [Blender exporter](game/native/pivot/export_tree.py) · [Pivot Painter for Blender](https://github.com/Gvgeo/Pivot-Painter-for-Blender) |
| [#203 Foliage Translucency](wiki/world/plants.md#item-203) | Disk lighting uses Beer-Lambert absorption along each path through the leaf and the check verifies that doubling the path squares each color’s transmission. | [Game](game/water.gd) |
| [#367 Buoyancy](wiki/world/water.md#item-367) | The game integrates submerged hull slices to compute lift and torque and checks the volume against the hull geometry and the lift against displaced water weight. | [Game](game/water.gd) |
| [#387 Voronoi / cellular noise](wiki/world/generation.md#item-387) | A moving probe selects the closest seed or blends nearby colors and replay checks compare its winners and colors with the shader inputs. | [Game](game/layout.gd) |
| [#390 Hydraulic erosion](wiki/world/terrain.md#item-390) | The droplet solver samples the changing slope and conserves sediment while moving deposits downhill. | [Game](game/land.gd) |
| [#391 Heightfield terrain](wiki/world/terrain.md#item-391) | A nine by six height grid builds a Godot mesh and collision surface and the replay checks all 54 submitted vertices against the collision samples. | [Game](game/layout.gd) |
| [#394 3D Gaussian splatting](wiki/world/terrain.md#item-394) | The renderer projects 2,427 oriented 3D Gaussians into ellipses, sorts them by depth and blends them from back to front. | [Game](game/land.gd) |
| [#395 Geometry clipmaps](wiki/world/terrain.md#item-395) | Three scrolling height caches feed stitched mesh rings that cover every ground cell exactly once. | [Game](game/land.gd) |
| [#476 Photogrammetry Realism](wiki/world/terrain.md#item-476) | Triangulation of 1,929 stereo matches produces a 4,320-triangle mesh. Reprojection checks the consistency of the matches. | [Game](game/land.gd) |
| [#506 Fluid Simulation](wiki/world/water.md#item-506) | A staggered velocity grid advects the flow and the pressure step reduces divergence while tracers stay outside the post. | [Game](game/land.gd) |
| [#549 Landscape Sculpting](wiki/world/terrain.md#item-549) | The brush edits a live height field and physics ray tests confirmed the marked ground falls from 29.5 to 2.36 meters while samples outside the stroke stay fixed. | [Game](game/layout.gd) |

### 2D, art direction and effects

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#305 Integer scaling and pixel snapping](wiki/art/pixel.md#item-305) | The upper image has runs of two and three pixels in A and uniform pairs in B, and all 141 snapped sprite positions align with the grid. | [Game](game/pixels.gd) |
| [#503 Niagara-style VFX](wiki/art/effects.md#item-503) | An editable stack sends one event per slow spark to a smoke emitter. The check verifies the parent speed threshold, origin and tick. | [Game](game/artlab.gd) |
| [#507 Smoke / Fire Simulation](wiki/art/effects.md#item-507) | A pressure solver drives the airflow and a local reaction consumes fuel, with checks for transport, blocked flow at the beam and smoke moving downwind. | [Game](game/artlab.gd) |
| [#524 Haptics / Rumble](wiki/art/impact.md#item-524) | The game sends two pulses through Godot’s vibration API. Replay checks both strengths and durations. An SDL virtual controller received both pulses and both stops. Physical rumble is opt-in and untested. | [Game](game/artlab.gd) · [Controller test](game/native/rumble/check.cpp) |

### Movement, animation and physics

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#356 Sleeping bodies](wiki/movement/physics.md#item-356) | The swept hammer wakes one sleeping crate and the replay verifies that all six sleep again. | [Game](game/motion.gd) |
| [#360 Motion capture (mocap)](wiki/movement/rig.md#item-360) | The game projects 18 measured joints per pose and verifies matching wrist endpoints, limb lengths and the different 1.1 m crossing times of 1.42 and 1.72 seconds. | [Game](game/mocap.gd) |
| [#366 Inertialization](wiki/movement/feet.md#item-366) | A critically damped offset preserves wrist speed at the cut and decays to less than one pixel. | [Game](game/motion.gd) |
| [#480 Full-Body IK](wiki/movement/feet.md#item-480) | A constrained joint solver reaches two tested hand targets with fixed boots and unchanged bone lengths. | [Game](game/motion.gd) |
| [#482 Motion Matching](wiki/movement/feet.md#item-482) | The search scores 144 candidate frames and reduces the second foot jump from about 71 pixels to under one. | [Game](game/motion.gd) |
| [#484 Blend Spaces](wiki/movement/feet.md#item-484) | The triangular blend space produces idle and forward poses at the corners and a 72 percent sidestep contribution in the final pose. | [Game](game/motion.gd) |
| [#487 Motion Warping](wiki/movement/feet.md#item-487) | The root warp closes a gap of 105 pixels while preserving takeoff and also reaches a test target at a different height. | [Game](game/motion.gd) |
| [#490 Ragdoll](wiki/movement/personality.md#item-490) | A jointed particle solver changes the distance from hip to ankle by over 20 pixels while keeping individual bone lengths within two pixels. | [Game](game/motion.gd) |
| [#491 Physical Animation](wiki/movement/personality.md#item-491) | The shoulder follows its target before contact, deflects over 45 pixels and recovers to within a pixel. | [Game](game/motion.gd) |
| [#493 Hair / Groom](wiki/movement/personality.md#item-493) | Geometry checks confirm all 680 hair roots sit on the scalp and each bundle narrows toward its guide only in the styled groom. | [Game](game/rig.gd) |
| [#494 Strand Hair](wiki/movement/personality.md#item-494) | Lighting follows the local hair direction and mesh checks confirm 252 separate tapered tubes with no triangles joining neighboring strands. | [Game](game/rig.gd) |
| [#496 Blend Shapes / Morph Targets](wiki/movement/personality.md#item-496) | The mesh blends 50 vertex offsets and the replay checks every vertex at half weight against the two endpoint poses. | [Game](game/motion.gd) |
| [#497 Eye Shading](wiki/movement/personality.md#item-497) | The sphere shader refracts rays to the iris and the reflection check confirms that the glint sends incoming light toward the camera. | [Game](game/rig.gd) |
| [#498 Skin Shading](wiki/movement/personality.md#item-498) | The shader uses surface normals, 17 diffusion samples and a tested thickness lookup that attenuates blue faster than red. | [Game](game/motion.gd) |
| [#500 Retargeting](wiki/movement/rig.md#item-500) | The solver transfers joint rotations between two arm lengths and corrects a gap of over 20 pixels at the rung. | [Game](game/motion.gd) |
| [#509 Fracture](wiki/movement/physics.md#item-509) | The projectile determines 28 clipped Voronoi cells whose areas sum to the intact pane and stay constant as the pieces rotate. | [Game](game/motion.gd) |
| [#511 Vehicle Physics](wiki/movement/physics.md#item-511) | Two damped suspension forces drive vertical motion and pitch, with over 12 pixels of measured front wheel travel. | [Game](game/motion.gd) |
| [#512 Soft Body](wiki/movement/physics.md#item-512) | The particle solver compresses the shell by over 20 pixels and preserves at least 85 percent of its area. Its vertical diameter then stretches beyond the starting size. | [Game](game/motion.gd) |

### Controls, game feel and accessibility

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#399 Gyro aiming](wiki/play/input.md#item-399) | Twelve measured phone gyroscope readings produce a net turn of 7.97 degrees and the check compares each replay interval against the original samples. | [Game](game/strategy.gd) |
| [#403 Input glyph switching](wiki/play/interface.md#item-403) | Godot dispatched both jump presses through each viewport and the device change signal switched only the adaptive hint. | [Game](game/pixels.gd) |
| [#538 Emergent Gameplay / Systemic Physics](wiki/play/challenge.md#item-538) | Wind transports heat from the cart to the support, which ignites on tick 60 and fails on tick 84, while reversing the wind prevents ignition. | [Game](game/strategy.gd) |
| [#542 Traversal & Parkour Flow](wiki/play/challenge.md#item-542) | The collision solver rejects a blocked landing, and the clear vault holds hand contact for 15 ticks and exits at 216 pixels per second. | [Game](game/strategy.gd) |

### Enemies and online play

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#374 Local avoidance / RVO](wiki/logic/routes.md#item-374) | The reciprocal velocity test keeps the centers 41.2 pixels apart at the closest pass with 39-pixel bodies and both couriers reach their rings. | [Game](game/maze.gd) |
| [#382 Environment query system (EQS)](wiki/logic/decisions.md#item-382) | Crate intersections and travel costs steer the courier to spot 1, while removing the crate changes the winner to spot 2. | [Game](game/strategy.gd) |
| [#424 Server authority](wiki/logic/network.md#item-424) | The server decodes the 226-pixel request and its reply confirms either the requested position or the previous one. | [Game](game/maze.gd) |
| [#425 Tick rate](wiki/logic/network.md#item-425) | Both clients receive 51 positions including the start and finish at the same distance after 10 or 50 server steps. | [Game](game/maze.gd) |
| [#426 State replication](wiki/logic/network.md#item-426) | The observer keeps its own gate closed until it decodes the opening message exactly 14 ticks after the switch fires. | [Game](game/maze.gd) |
| [#427 Client-side prediction](wiki/logic/lag.md#item-427) | The first move appears on tick 20 with prediction and on tick 34 when the client waits for the reply. | [Game](game/maze.gd) |
| [#428 Server reconciliation](wiki/logic/lag.md#item-428) | Replaying the 14 newer inputs restores the server position during the reversal even while the last reply still places the courier at the wall. | [Game](game/maze.gd) |
| [#429 Snapshot interpolation](wiki/logic/lag.md#item-429) | The receiver decodes eight samples and finishes halfway between the last two while the unfiltered client holds the latest one. | [Game](game/maze.gd) |
| [#430 Extrapolation](wiki/logic/lag.md#item-430) | The estimate runs 90.3 pixels past the stop on tick 85 and matches the server after two samples confirm the stop. | [Game](game/maze.gd) |
| [#431 Lag compensation / server rewind](wiki/logic/lag.md#item-431) | A shot sent on tick 60 reaches the server on tick 74 and the returned verdict changes from a miss to a hit when the server checks tick 60. | [Game](game/maze.gd) |
| [#432 Rollback netcode (GGPO)](wiki/logic/lag.md#item-432) | The receiving peer detects the wrong input, restores tick 44 and replays 36 ticks until its entire saved history matches the other peer. | [Game](game/maze.gd) |
| [#433 Deterministic lockstep](wiki/logic/network.md#item-433) | Delaying command 40 makes both synchronized peers wait 35 ticks and resume at equal positions while independent play leaves one peer ahead. | [Game](game/maze.gd) |
| [#434 Delta compression](wiki/logic/network.md#item-434) | All 14 decoded updates match the sender and the total state payload falls from 448 to 162 bytes. | [Game](game/maze.gd) |
| [#436 Matchmaking](wiki/logic/network.md#item-436) | The matcher finds two teams of 180 points after the last ping improves and rejects a party larger than a team. | [Game](game/strategy.gd) |

### Audio and music

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#573 Adaptive Music](wiki/sound/mix.md#item-573) | The mixer gates the plucked part on beat boundaries, and the exported samples match exactly outside beats 3 through 5. | [Game](game/ears.gd) |

### Performance and loading

| Comparison | What the code does or checks | Source |
| --- | --- | --- |
| [#140 Virtual Geometry (Nanite-style)](wiki/speed/distance.md#item-140) | Disk-backed 3D patches change resolution with projected width, with 240 to 1224 resident triangles during the zoom versus 4096 at full detail. | [Game](game/streaming.gd) |
| [#141 Meshlets / Cluster Culling](wiki/speed/distance.md#item-141) | A conservative facing test rejects fully hidden sectors while the surviving patches each provide eight triangles from stored vertices. | [Game](game/streaming.gd) |
| [#143 Indirect Draw](wiki/speed/rendering.md#item-143) | The Vulkan draw uses draw_list_draw_indirect with a 16-byte argument buffer and the HUD decodes that same GPU buffer after submission. | [Game](game/pipeline.gd) |
| [#145 Hierarchical Instanced Meshes](wiki/speed/distance.md#item-145) | Each leaf owns a Godot MultiMesh of three tree transforms and bounds from the shared triangle mesh, with covered subtrees excluded before submission. | [Game](game/streaming.gd) |
| [#147 Octahedral Impostors](wiki/speed/distance.md#item-147) | Thirteen mesh views form a hemispherical octahedral atlas and the camera direction selects a triangle of tiles with weights that sum to one. | [Game](game/streaming.gd) |
| [#157 Occlusion Culling](wiki/speed/visibility.md#item-157) | The moving wall encloses full chair bounds before draw submission and releases the second chair as the wall passes it. | [Game](game/streaming.gd) |
| [#158 Hi-Z Occlusion](wiki/speed/visibility.md#item-158) | The max-depth pyramid resolves the same covered rectangle with one probe versus 64, and both paths preserve a test object spanning a hole. | [Game](game/streaming.gd) |
| [#160 Streaming](wiki/speed/loading.md#item-160) | The file supplies three 32 KiB RGBA scenery strips and the single-zone path releases two old textures before the trip ends. | [Game](game/streaming.gd) |
| [#161 Virtual Texturing](wiki/speed/storage.md#item-161) | The file stores sixty separate RGB pages and the camera selects at most thirty, with tests checking exact coverage and removal of hidden pages. | [Game](game/streaming.gd) |
| [#162 Runtime Virtual Texturing](wiki/speed/storage.md#item-162) | A cache miss composites grass, dirt, tire marks and stone colors directly into a page, with subsequent views reusing it until eviction. | [Game](game/streaming.gd) |
| [#164 Texture Streaming](wiki/speed/storage.md#item-164) | Three signs fetch independent image levels from a file and release old copies, with RGB byte counts checked against texture dimensions. | [Game](game/streaming.gd) |
| [#206 Dithered LOD Transition](wiki/speed/distance.md#item-206) | At the held midpoint a four-by-four threshold matrix takes exactly 20000 of 40000 samples from the coarse tree while the abrupt path takes all 40000. | [Game](game/streaming.gd) |
| [#225 Frame Generation](wiki/speed/display.md#item-225) | Two rendered image buffers supply each motion-compensated midpoint. Checks confirm seven rendered images and six distinct inserts. | [Game](game/budget.gd) |
| [#229 Async Compute](wiki/speed/hardware.md#item-229) | Vulkan draws hills and computes dust on one or two queue families. Six device timestamps measure the passes and a readback check requires identical combined pixels. | [Game](game/vkqueue.gd) · [Vulkan](game/native/vkqueue/main.cpp) |
| [#231 PSO Precaching](wiki/speed/hardware.md#item-231) | The game creates real compute pipelines at different times and checks the two sunset images for matching pixels. | [Game](game/budget.gd) |
| [#232 Variable Rate Shading](wiki/speed/hardware.md#item-232) | VK_KHR_fragment_shading_rate drives a single triangle covering the view. The renderer checks the returned shading rates, shared block colors and invocation query against a full rate draw. | [Game](game/vkrate.gd) · [Vulkan](game/native/vkrate/main.cpp) |
| [#233 Overdraw Reduction](wiki/speed/visibility.md#item-233) | Color evaluation runs inside the depth-tested fragment loop, with 4959 calls versus 12264 and every opaque pixel checked against its nearest material. | [Game](game/streaming.gd) |
| [#234 Memory Streaming](wiki/speed/loading.md#item-234) | A 64 KiB texture budget blocks the third file read until the oldest strip is evicted, then the new scenery replaces the fallback. | [Game](game/streaming.gd) |
| [#235 Bindless Rendering](wiki/speed/rendering.md#item-235) | The fragment shader indexes four independent Vulkan image descriptors with a per-draw index and the coat pass records one bind instead of eight. | [Game](game/pipeline.gd) |
| [#236 Render Graph](wiki/speed/rendering.md#item-236) | A topological sort groups independent image passes and reuses the sky after its last read with pixel equality checked against a serial reference. | [Game](game/pipeline.gd) |
| [#244 Reversed Z](wiki/speed/drawing.md#item-244) | The Vulkan pass changes the projection, depth clear value and comparison direction on a D32F attachment and counts front-sign pixels in a row above the arrow. | [Game](game/pipeline.gd) |
| [#245 Stencil buffer](wiki/speed/drawing.md#item-245) | The first draw replaces stencil values inside the arch and the second uses an equal-to-one test on both triangle orientations. | [Game](game/pipeline.gd) |
| [#247 Depth prepass / Z-prepass](wiki/speed/visibility.md#item-247) | A Vulkan depth-only draw precedes the same color draw on B. Per-pixel atomics counted 576448 and 135936 color shader runs, with identical color and depth at all 135936 pixels. | [Game](game/vkdepth.gd) · [Vulkan](game/native/vkdepth/main.cpp) |
| [#248 Early Z](wiki/speed/visibility.md#item-248) | The late shader writes the incoming depth and the early shader requests early fragment tests. GPU counters match the expected coverage at every pixel and both renders have identical color and depth. | [Game](game/vkdepth.gd) · [Vulkan](game/native/vkdepth/main.cpp) |
| [#250 Forward rendering](wiki/speed/rendering.md#item-250) | The software forward path lights depth-tested fragments during each draw and checks its final image against the deferred pass within one color value. | [Game](game/pipeline.gd) |
| [#251 Deferred shading and G-buffer](wiki/speed/rendering.md#item-251) | The deferred pass reads only depth, albedo and normals and its light evaluation count matches the number of visible pixels. | [Game](game/pipeline.gd) |
| [#252 Forward+](wiki/speed/rendering.md#item-252) | The center list shrinks from fifteen lamps to four and a CPU check reproduces the full lighting sum at 713 floor points. | [Game](game/optics.gd) |
| [#253 Visibility buffer](wiki/speed/rendering.md#item-253) | Ten overlapping facets are depth tested and reconstructing attributes from winning 16-bit triangle IDs produces byte-identical pixels to storing full attributes. | [Game](game/pipeline.gd) |
| [#276 Signed distance field (SDF)](wiki/speed/drawing.md#item-276) | A stored 576 by 324 signed distance field drives the contours and probe, with checks at a rounded corner, the center and the projected zero line. | [Game](game/trace.gd) |
| [#277 Sphere tracing / distance-field ray marching](wiki/speed/drawing.md#item-277) | The same 3D distance solver drives the inset and slice, with the guided ray hitting the gate at x = 288 and an offset ray matching the analytic sphere intersection within half a pixel. | [Game](game/trace.gd) |
| [#293 Multi Frame Generation (MFG)](wiki/speed/display.md#item-293) | Bidirectional warping inserts three images per interval. The test checks all thirteen output images and the contraction of the first rotating midpoint. | [Game](game/budget.gd) |
| [#299 Foveated rendering](wiki/speed/hardware.md#item-299) | Vulkan renders 25 distinct rate maps centered along a scripted path. Each draw checks full detail pixels against the reference and measures fragment shader invocations. | [Game](game/vkrate.gd) · [Vulkan](game/native/vkrate/main.cpp) |
| [#300 Stereo rendering and multiview](wiki/speed/hardware.md#item-300) | One two-layer framebuffer and a shader view index replace two draws. The game compares each layer byte for byte with its matching single-eye output. | [Game](game/budget.gd) |
| [#318 Vertical synchronization (VSync)](wiki/speed/display.md#item-318) | The GPU produces 25 moving pictures. X11 Present reports the refresh counter and completion time of each copy on a private virtual display. Each pair of pictures matches byte for byte. | [Game](game/xpresent.gd) · [Native code](game/native/xpresent/main.cpp) · [Data](comparisons/measurements/318.tsv) |
| [#320 Double and triple buffering](wiki/speed/display.md#item-320) | A producer paints six bands into each image. Slot ownership and ordered frame checks show one queued image with two slots and two with three slots at tick 38. | [Game](game/budget.gd) |
| [#322 Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](wiki/speed/display.md#item-322) | A samples before the previous frame is presented. B samples later and uses NVIDIA Vulkan pacing. Driver timestamps measure input to GPU completion for identical laser shots. The experiment combines both changes and excludes the physical display. | [Game](game/vklatency.gd) · [Native code](game/native/vklatency/main.cpp) · [Data](comparisons/measurements/322.tsv) |
| [#324 Frame debugger (RenderDoc)](wiki/speed/measure.md#item-324) | A native Vulkan capture yielded six RenderDoc draw events. Only draw five bound the alternate image. Every replayed tile matched its bound texture and the final replay matched all 129024 original pixels. | [Game](game/vkframe.gd) · [Vulkan](game/native/vkframe/main.cpp) |
| [#327 Asynchronous loading](wiki/speed/loading.md#item-327) | The main thread calls the foreground reader directly or polls a background job, and all 45 rows are checked for their executing thread and decoded content. | [Game](game/streaming.gd) |
| [#328 Prefetching](wiki/speed/loading.md#item-328) | The worker reads and decompresses 45 Zstd blocks off the main thread with the request scheduled either before arrival or at the door. | [Game](game/streaming.gd) |
| [#329 DirectStorage and GPU decompression](wiki/speed/loading.md#item-329) | DirectStorage reports the CPU and GPU paths used for the same GDeflate file. Both paths decode 12 tiles. The test reads the results back and compares every byte. | [Game](game/windstorage.gd) · [Native code](game/native/windstorage/main.cpp) · [Data](comparisons/measurements/329.tsv) |
| [#330 Asset cooking](wiki/speed/storage.md#item-330) | A separate build run serialized positions and indices into an embedded binary asset, and the runtime loader reads those arrays without parsing the OBJ. | [Game](game/streaming.gd) |
| [#334 Vertex cache optimization](wiki/speed/storage.md#item-334) | Reordering the six faces reduces transforms from 18 to 8 for the processed strip, excluding the guide, and every output triangle is checked. | [Game](game/streaming.gd) |
| [#337 Data-oriented design](wiki/speed/organizing.md#item-337) | The movement loop records actual float32 field offsets and the checks confirm matched movement with a 32-byte span instead of 200 bytes. | [Game](game/pipeline.gd) |
| [#340 Floating origin / origin rebasing](wiki/speed/loading.md#item-340) | The pan measures the error after subtraction of coordinates rounded to 32 bits and verifies that a nearby origin preserves the flag offset. | [Game](game/streaming.gd) |
| [#341 Portal and room culling](wiki/speed/visibility.md#item-341) | A connected-room traversal clips each doorway to the current opening and tests that a closed or misaligned portal excludes downstream rooms. | [Game](game/streaming.gd) |
| [#544 World Partition / Streaming](wiki/speed/loading.md#item-544) | Each cell has terrain and local tree records in a file and the moving neighborhood keeps at most nine while dropping out-of-range records. | [Game](game/streaming.gd) |
| [#545 Open World Streaming](wiki/speed/loading.md#item-545) | Both runs reach the boundary at tick 80 and verify all 45 worker rows, with any wait measured from actual area activation in simulation ticks. | [Game](game/streaming.gd) |
