[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Smooth motion without adding control lag

**Try this.** Pan across a fence and then stop abruptly. Compare tearing, smoothness and how fast stopping feels. Extra pictures alone cannot make input arrive sooner.

## On this page

**Try first** · [The picture tears during movement](#item-318) — Vertical synchronization (VSync)

**If the problem persists** · [Controls feel slow](#item-321) — Input latency / input-to-photon latency

**Go deeper** · [Match screen updates to delivery](#item-319) — Variable refresh rate (VRR, FreeSync, G-SYNC)

[Frame rate cap / FPS limiter](#item-317) · [Vertical synchronization (VSync)](#item-318) · [Variable refresh rate (VRR, FreeSync, G-SYNC)](#item-319) · [Double and triple buffering](#item-320) · [Input latency / input-to-photon latency](#item-321) · [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](#item-322) · [Frame Generation](#item-225) · [Multi Frame Generation (MFG)](#item-293)

<a name="item-317"></a>

## Frame rate cap / FPS limiter

**In short** — Sets a top speed for drawing frames, which can leave spare processing power and reduce heat.

[![Frame rate cap / FPS limiter. A, left — Eight CPU frames finish in a short cluster. B, right — The limiter holds successive updates ten milliseconds apart.](../../comparisons/previews/317.png)](../../comparisons/317.gif)

<!-- capture 317 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/317.gif)

| A · Uncapped CPU loop | B · 100 fps limit |
| --- | --- |
| Eight CPU frames finish in a short cluster. | The limiter holds successive updates ten milliseconds apart. |

Read the measured intervals and compare their spacing with the unchanged 60 Hz row. The replay measures a CPU limiter and uses a separate reference clock to represent the display.

`./capture --play 317` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-318"></a>

## Vertical synchronization (VSync)

**In short** — Waits for the screen to refresh before swapping pictures so the top and bottom stay together. Waiting can add delay.

[![Vertical synchronization (VSync). A, left — The 25 pictures finish in a tight cluster. B, right — Each picture waits for a new virtual refresh.](../../comparisons/previews/318.png)](../../comparisons/318.gif)

<!-- capture 318 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/318.gif) · [Measurements (TSV)](../../comparisons/measurements/318.tsv)

| A · Present when ready | B · Wait for refresh |
| --- | --- |
| The 25 pictures finish in a tight cluster. | Each picture waits for a new virtual refresh. |

Follow the flagpole and compare how the dots climb from the first picture to the last. The graph plots real X11 Present completion times on a virtual display. Both sides replay the same 25 GPU images at equal speed. The graph shows the waiting time. Physical screen tearing is outside this test.

`./capture --play 318` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/xpresent.gd) · [Vulkan source](../../game/native/xpresent/main.cpp)

[How the timing test works](../../game/README.md#presentation-and-latency)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-319"></a>

## Variable refresh rate (VRR, FreeSync, G-SYNC)

**In short** — Lets a compatible screen follow the game’s changing frame rate within a supported range, reducing tearing and judder.

[![Variable refresh rate (VRR, FreeSync, G-SYNC). A, left — Some fixed refreshes show the same drone twice. B, right — Every refresh follows a new picture within the modeled range.](../../comparisons/previews/319.png)](../../comparisons/319.gif)

<!-- capture 319 -->
**Teaching model** · [Watch the GIF](../../comparisons/319.gif)

| A · Fixed 100 Hz | B · Refresh when ready |
| --- | --- |
| Some fixed refreshes show the same drone twice. | Every refresh follows a new picture within the modeled range. |

Watch the playhead cross gold repeats and compare the gaps in the upper row. This model schedules ready times 12 to 19 ms apart within a 50 to 100 Hz range and cannot switch your screen into VRR.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-319)

`./capture --play 319` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-320"></a>

## Double and triple buffering

**In short** — Keep two or three image slots so one can be displayed while another is drawn. Queuing more finished frames can add delay.

[![Double and triple buffering. A, left — Drawing waits while the second slot holds a finished picture. B, right — A third slot lets drawing continue and can increase the age of displayed input.](../../comparisons/previews/320.png)](../../comparisons/320.gif)

<!-- capture 320 -->
**Gameplay** · [Watch the GIF](../../comparisons/320.gif)

| A · Two image slots | B · Three image slots |
| --- | --- |
| Drawing waits while the second slot holds a finished picture. | A third slot lets drawing continue and can increase the age of displayed input. |

After the second refresh compare slot states, queue depth and input age. Software image buffers exchange finished pictures every ten ticks. The displayed age counts replay ticks and excludes physical screen delay.

`./capture --play 320` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-321"></a>

## Input latency / input-to-photon latency

**In short** — The time from pressing a button to seeing the result. Game updates, drawing and the display all contribute.

[![Input latency / input-to-photon latency. A, left — The stick moves at tick 15 and the courier starts at 27. B, right — The courier moves on the same tick as the stick.](../../comparisons/previews/321.png)](../../comparisons/321.gif)

<!-- capture 321 -->
**Gameplay** · [Watch the GIF](../../comparisons/321.gif)

| A · Input queued for 12 ticks | B · Input applied this tick |
| --- | --- |
| The stick moves at tick 15 and the courier starts at 27. | The courier moves on the same tick as the stick. |

Watch the gold arrow, then compare the press and movement marks on the lower clock. The queue simulates 200 ms at 60 ticks per second, while full input-to-photon latency requires a device test.

`./capture --play 321` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Frame Generation](../../wiki/speed/display.md#item-225) — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.
- [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](../../wiki/speed/display.md#item-322) — Checks your controls closer to the moment the graphics chip starts drawing, so a shot can appear sooner.
- [Responsive Controls](../../wiki/play/input.md#item-525) — Make the character react promptly and predictably to what the player does.

[↑ All options](#on-this-page)

<a name="item-322"></a>

## Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)

**In short** — Checks your controls closer to the moment the graphics chip starts drawing, so a shot can appear sooner.

[![Low-latency scheduling (Reflex, Anti-Lag 2, XeLL). A, left — The game reads the trigger before it presents the previous frame. B, right — The game waits, checks the trigger, then sends the work to the GPU.](../../comparisons/previews/322.png)](../../comparisons/322.gif)

<!-- capture 322 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/322.gif) · [Measurements (TSV)](../../comparisons/measurements/322.tsv)

| A · Sample input early | B · Sample late + NVIDIA pacing |
| --- | --- |
| The game reads the trigger before it presents the previous frame. | The game waits, checks the trigger, then sends the work to the GPU. |

Watch for the laser after FIRE and compare the gold bars showing the wait before the GPU starts. This slowed replay measures a scripted input sample to GPU completion. B combines later sampling with NVIDIA’s Vulkan low-latency mode. The median of five runs includes the wait to present the previous frame on A. It excludes mouse and monitor delay. Anti-Lag 2 and XeLL are not tested here.

`./capture --play 322` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vklatency.gd) · [Vulkan source](../../game/native/vklatency/main.cpp)

[How the timing test works](../../game/README.md#presentation-and-latency)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-225"></a>

## Frame Generation

**In short** — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.

[![Frame Generation. A, left — The drone holds still between rendered images. B, right — The software adds a picture halfway through each step.](../../comparisons/previews/225.png)](../../comparisons/225.gif)

<!-- capture 225 -->
**Gameplay** · [Watch the GIF](../../comparisons/225.gif)

| A · Only rendered pictures | B · One generated image per gap |
| --- | --- |
| The drone holds still between rendered images. | The software adds a picture halfway through each step. |

Follow the white line past a mint dot and check the source row above it. The software uses known drone motion to blend two rendered images. The replay counts pictures and cannot measure input delay.

`./capture --play 225` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

**Related choices**

- [Multi Frame Generation (MFG)](../../wiki/speed/display.md#item-293) — Inserts several estimated pictures between game-rendered ones. A low underlying frame rate can still feel sluggish.
- [Input latency / input-to-photon latency](../../wiki/speed/display.md#item-321) — The time from pressing a button to seeing the result. Game updates, drawing and the display all contribute.
- [Frame pacing](../../wiki/speed/measure.md#item-315) — Frame pacing describes the gaps in time between displayed frames. Uneven gaps can make motion look jerky even when the average frame rate is high.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frame-generation) · [↑ All options](#on-this-page)

<a name="item-293"></a>

## Multi Frame Generation (MFG)

**In short** — Inserts several estimated pictures between game-rendered ones. A low underlying frame rate can still feel sluggish.

[![Multi Frame Generation (MFG). A, left — The drone turns in large jumps. B, right — Blending pixels along their paths adds three images during each turn.](../../comparisons/previews/293.png)](../../comparisons/293.gif)

<!-- capture 293 -->
**Gameplay** · [Watch the GIF](../../comparisons/293.gif)

| A · Only rendered rotation | B · Three generated images per gap |
| --- | --- |
| The drone turns in large jumps. | Blending pixels along their paths adds three images during each turn. |

Watch the drone shrink during the turn and count the mint dots between gold ones. Moving pixels in straight lines between two rendered images shortens the spinning arms. This example uses no vendor frame generator.

`./capture --play 293` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

**Related choices**

- [Frame Generation](../../wiki/speed/display.md#item-225) — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.
- [Input latency / input-to-photon latency](../../wiki/speed/display.md#item-321) — The time from pressing a button to seeing the result. Game updates, drawing and the display all contribute.

[↑ All options](#on-this-page)

## Further reading

[Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [XeSS](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc) · [Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Find the cause of stutter](measure.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Draw large crowds and forests cheaply →](distance.md)
