[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Stop trails behind moving objects

**Try this.** Run past a bright wall. Pause on the spot the character just uncovered. Look for leftover colors, especially behind hair, glass or sparks.

## On this page

[Temporal Reprojection](#item-221) · [Jitter](#item-222) · [Motion Vectors](#item-223) · [Disocclusion detection](#item-294) · [History rejection and clamping](#item-295) · [Reactive masks](#item-296)

<a name="item-221"></a>

## Temporal Reprojection

**In short** — Works out where a visible point was in the last picture so its old color or lighting can help now.

![Temporal Reprojection GIF. Without on the left, with on the right.](../../comparisons/221.gif)

<!-- capture 221 -->
**Game capture** · [Replay 221](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Compare Godot temporal AA during the camera pan.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#temporal-reprojection) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-222"></a>

## Jitter

**In short** — Shifts the camera’s sampling position by a fraction of a pixel each frame to gather different clues.

![Jitter GIF. Without on the left, with on the right.](../../comparisons/222.gif)

<!-- capture 222 -->
**Game capture** · [Replay 222](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

The camera alternates between two subpixel sample positions.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#jitter) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-223"></a>

## Motion Vectors

**In short** — Give pixels little arrows showing how far and which way things moved between frames.

![Motion Vectors GIF. Without on the left, with on the right.](../../comparisons/223.gif)

<!-- capture 223 -->
**Game capture** · [Replay 223](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The right view shows Godot’s motion vectors.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#motion-vectors) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-294"></a>

## Disocclusion detection

**In short** — Spots newly revealed areas, like the wall behind a moving car, so old car pixels don’t stick to the wall.

![Disocclusion detection. Without — Old pose covers the wall. With — Reveal the wall after movement.](../../comparisons/294.png)

<!-- capture 294 -->
*Illustration* · [Contribute footage for 294](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-295"></a>

## History rejection and clamping

**In short** — Throws out or limits old pixel colors when they disagree with the new picture, reducing trails.

![History rejection and clamping. Without — Stale colors leave a trail. With — Limit old colors.](../../comparisons/295.png)

<!-- capture 295 -->
*Illustration* · [Contribute footage for 295](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-296"></a>

## Reactive masks

**In short** — Flag pixels like sparks or glass where an upscaler should trust the current picture more than older ones.

![Reactive masks. Without — Moving detail sticks around. With — Favor new pixels in marked areas.](../../comparisons/296.png)

<!-- capture 296 -->
*Illustration* · [Contribute footage for 296](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [XeSS](https://github.com/intel/xess) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Draw fewer pixels and keep the picture sharp](upscaling.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [See inside a dark room and out the window →](brightness.md)
