[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Stop trails behind moving objects

**Try this.** Run past a bright wall. Pause on the spot the character just uncovered. Look for leftover colors, especially behind hair, glass or sparks.

## On this page

**Try first** · [Ghost trails follow a moving object](#item-221) — Temporal Reprojection

**If the problem persists** · [A hidden surface reappears](#item-294) — Disocclusion detection

**Go deeper** · [Reset history for changing pixels](#item-296) — Reactive masks

[Temporal Reprojection](#item-221) · [Jitter](#item-222) · [Motion Vectors](#item-223) · [Disocclusion detection](#item-294) · [History rejection and clamping](#item-295) · [Reactive masks](#item-296)

<a name="item-221"></a>

## Temporal Reprojection

**In short** — Works out where a visible point was in the last picture so its old color or lighting can help now.

[![Temporal Reprojection. A, left — Old colors trail behind the boat when the blend reads the same screen position. B, right — The renderer looks up each point’s previous position, keeping the hull and windows sharp.](../../comparisons/previews/221.png)](../../comparisons/221.gif)

<!-- capture 221 -->
**Gameplay** · [Watch the GIF](../../comparisons/221.gif)

| A · Reuse the same pixel | B · Reproject the previous frame |
| --- | --- |
| Old colors trail behind the boat when the blend reads the same screen position. | The renderer looks up each point’s previous position, keeping the hull and windows sharp. |

Compare the white sample boxes above and the moving boat in the blend below. A software renderer blends 58% history with 42% current color and discards hidden samples when reprojecting.

`./capture --play 221` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#temporal-reprojection) · [↑ All options](#on-this-page)

<a name="item-222"></a>

## Jitter

**In short** — Shifts the sample points by a fraction of a pixel each frame. Combining those samples helps reveal thin edges that a fixed pattern can miss.

[![Jitter. A, left — Every frame samples each pixel at its center. B, right — The projection shifts the sample by a quarter pixel along each axis.](../../comparisons/previews/222.png)](../../comparisons/222.gif)

<!-- capture 222 -->
**Gameplay** · [Watch the GIF](../../comparisons/222.gif)

| A · Fixed pixel centers | B · Four projection offsets |
| --- | --- |
| Every frame samples each pixel at its center. | The projection shifts the sample by a quarter pixel along each axis. |

Watch the gold dots move inside the grid as the rail edge changes coverage. The replay holds each position for inspection and shows individual samples before averaging.

`./capture --play 222` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#jitter) · [↑ All options](#on-this-page)

<a name="item-223"></a>

## Motion Vectors

**In short** — Give pixels little arrows showing how far and which way things moved between frames.

[![Motion Vectors. A, left — The courier runs past a fixed crate. B, right — Mint marks motion to the right and pink marks motion to the left.](../../comparisons/previews/223.png)](../../comparisons/223.gif)

<!-- capture 223 -->
**Gameplay** · [Watch the GIF](../../comparisons/223.gif)

| A · Courier crossing the workshop | B · Pixel motion and arrows |
| --- | --- |
| The courier runs past a fixed crate. | Mint marks motion to the right and pink marks motion to the left. |

Watch the boot arrow change length and direction while the head arrow stays steady. Color shows which way each visible part moves and the arrows magnify one tick of movement twenty times.

`./capture --play 223` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#motion-vectors) · [↑ All options](#on-this-page)

<a name="item-294"></a>

## Disocclusion detection

**In short** — Detects areas that have just come into view so colors from a moving character don’t linger on the wall behind it.

[![Disocclusion detection. A, left — As the courier moves right, old helmet and scarf colors linger on the wall. B, right — Only the newly exposed bricks drop the old color.](../../comparisons/previews/294.png)](../../comparisons/294.gif)

<!-- capture 294 -->
**Gameplay** · [Watch the GIF](../../comparisons/294.gif)

| A · Old color kept | B · New wall pixels cleared |
| --- | --- |
| As the courier moves right, old helmet and scarf colors linger on the wall. | Only the newly exposed bricks drop the old color. |

On the final frame, match the gold mask above to the patch just behind the courier. The mask compares two courier silhouettes nine ticks apart and the left side retains 70 percent of the old color there.

`./capture --play 294` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-295"></a>

## History rejection and clamping

**In short** — Throws out or limits old pixel colors when they disagree with the new picture, reducing trails.

[![History rejection and clamping. A, left — The lower panel keeps a faded copy of the previous gold stripe. B, right — Old colors stay within the range of three neighboring pixels in the current strip.](../../comparisons/previews/295.png)](../../comparisons/295.gif)

<!-- capture 295 -->
**Gameplay** · [Watch the GIF](../../comparisons/295.gif)

| A · Old light lingers | B · Old colors limited |
| --- | --- |
| The lower panel keeps a faded copy of the previous gold stripe. | Old colors stay within the range of three neighboring pixels in the current strip. |

Compare the trailing edge on the lower panel with the current light directly above it. Only the emitted color moves across this fixed panel, so the test isolates color changes on one surface.

`./capture --play 295` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-296"></a>

## Reactive masks

**In short** — Flag pixels like sparks or glass where an upscaler should trust the current picture more than older ones.

[![Reactive masks. A, left — Reusing older light leaves trails behind the sparks. B, right — Pixels marked white take the current spark color immediately.](../../comparisons/previews/296.png)](../../comparisons/296.gif)

<!-- capture 296 -->
**Gameplay** · [Watch the GIF](../../comparisons/296.gif)

| A · Sparks reuse earlier light | B · Sparks favor the new frame |
| --- | --- |
| Reusing older light leaves trails behind the sparks. | Pixels marked white take the current spark color immediately. |

Track a spark across the dark wall and check that the stationary ring stays sharp on both sides. The mask covers each spark and its last position so vacated pixels can clear immediately.

`./capture --play 296` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [XeSS](https://github.com/intel/xess) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Draw fewer pixels and keep the picture sharp](upscaling.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [See inside a dark room and out the window →](brightness.md)
