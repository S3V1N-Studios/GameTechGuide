[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Find the cause of stutter

**Try this.** Repeat the same slow part three times. Compare individual frame times on the main processor and the graphics chip. Look at the spikes before the average.

Try [GPU timestamps](../voxel/hardware.md#item-616) to separate submission and execution. The [voxel benchmark](../voxel/README.md#follow-the-benchmark-route) also measures the frames that rebuild a bridge.

## On this page

**Try first** · [The game misses its frame budget](#item-226) — Frame Budget

**If the problem persists** · [Find a sudden hitch](#item-316) — Frame-time graph and 99th percentile

**Go deeper** · [Measure work on the graphics chip](#item-227) — GPU Profiling

[Frame Budget](#item-226) · [Frame pacing](#item-315) · [Frame-time graph and 99th percentile](#item-316) · [GPU Profiling](#item-227) · [CPU profiling](#item-323) · [Frame debugger (RenderDoc)](#item-324) · [Graphics quality presets and scalability](#item-326)

<a name="item-226"></a>

## Frame Budget

**In short** — The time available for each picture. At 60 frames per second, you get about 16.7 milliseconds.

![Frame Budget. A, left — Two CPU frames cross the 60 fps budget. B, right — All 16 CPU frames fit after a grid narrows the search.](../../comparisons/226.png)

<!-- capture 226 -->
**Measured in this scene**

| A · Check every target | B · Check nearby cells |
| --- | --- |
| Two CPU frames cross the 60 fps budget. | All 16 CPU frames fit after a grid narrows the search. |

Compare frame 12 with the dashed line and read its margin below the graph. Both measured Godot runs found 751 hits against 4,096 targets and exclude rendering and grid setup.

`./capture --play 226` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

**Related choices**

- [Frame pacing](../../wiki/speed/measure.md#item-315) — Frame pacing describes the gaps in time between displayed frames. Uneven gaps can make motion look jerky even when the average frame rate is high.
- [Frame-time graph and 99th percentile](../../wiki/speed/measure.md#item-316) — A graph shows individual slow frames. At the 99th percentile, about 1 frame in 100 takes longer.
- [GPU Profiling](../../wiki/speed/measure.md#item-227) — Measures how much time the graphics chip spends on each part of a frame, such as drawing the sky, clouds and hills.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frame-budget) · [↑ All options](#on-this-page)

<a name="item-315"></a>

## Frame pacing

**In short** — Frame pacing describes the gaps in time between displayed frames. Uneven gaps can make motion look jerky even when the average frame rate is high.

[![Frame pacing. A, left — The dot makes alternating small and large jumps. B, right — The dot covers the same distance in even steps.](../../comparisons/previews/315.png)](../../comparisons/315.gif)

<!-- capture 315 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/315.gif)

| A · Short and long intervals | B · Even intervals |
| --- | --- |
| The dot makes alternating small and large jumps. | The dot covers the same distance in even steps. |

Read the eight measured intervals as the white playhead crosses the markers. This slow replay uses timed CPU updates with deliberate waits and the same 120 ms duration.

`./capture --play 315` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

**Related choices**

- [Frame-time graph and 99th percentile](../../wiki/speed/measure.md#item-316) — A graph shows individual slow frames. At the 99th percentile, about 1 frame in 100 takes longer.
- [Frame rate cap / FPS limiter](../../wiki/speed/display.md#item-317) — Sets a top speed for drawing frames, which can leave spare processing power and reduce heat.
- [Variable refresh rate (VRR, FreeSync, G-SYNC)](../../wiki/speed/display.md#item-319) — Lets a compatible screen follow the game’s changing frame rate within a supported range, reducing tearing and judder.

[↑ All options](#on-this-page)

<a name="item-316"></a>

## Frame-time graph and 99th percentile

**In short** — A graph shows individual slow frames. At the 99th percentile, about 1 frame in 100 takes longer.

![Frame-time graph and 99th percentile. A, left — A single average hides the collision bursts. B, right — The full trace exposes spikes and separates the 99th percentile from the maximum.](../../comparisons/316.png)

<!-- capture 316 -->
**Measured in this scene**

| A · One average | B · All 480 frame times |
| --- | --- |
| A single average hides the collision bursts. | The full trace exposes spikes and separates the 99th percentile from the maximum. |

Compare the mean with the two values under the spikes. Both panels use the same measured CPU run with the 476th sorted frame time as the nearest-rank 99th percentile.

`./capture --play 316` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-227"></a>

## GPU Profiling

**In short** — Measures how much time the graphics chip spends on each part of a frame, such as drawing the sky, clouds and hills.

![GPU Profiling. A, left — One total covers the sunset, clouds and hills. B, right — Gold marks the slowest of the three passes.](../../comparisons/227.png)

<!-- capture 227 -->
**Measured in this scene**

| A · Total GPU job time | B · Time each pass |
| --- | --- |
| One total covers the sunset, clouds and hills. | Gold marks the slowest of the three passes. |

Find the longest bar and read its time beside the same fixed view. Each compute pass includes CPU submission and waiting for the GPU to finish, so these times include synchronization overhead.

`./capture --play 227` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gpu-profiling) · [↑ All options](#on-this-page)

<a name="item-323"></a>

## CPU profiling

**In short** — Times game logic, physics and other work on the main processor to find out what’s keeping a frame waiting.

![CPU profiling. A, left — One total covers the full burst of shots. B, right — Collision tests dominate the measured frame.](../../comparisons/323.png)

<!-- capture 323 -->
**Measured in this scene**

| A · Whole CPU frame | B · Individual CPU jobs |
| --- | --- |
| One total covers the full burst of shots. | Collision tests dominate the measured frame. |

Compare the gold bar with script and audio mixing times. Both views use frame 12 from the same Godot CPU trace with custom collision checks and four test voices mixed into memory.

`./capture --play 323` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-324"></a>

## Frame debugger (RenderDoc)

**In short** — Lets you step through the drawing of one frame to see exactly when a texture, shadow or object went wrong.

[![Frame debugger (RenderDoc). A, left — One crate has a checkerboard where the wood should be. B, right — Draw five binds the checkerboard texture and fills the lower middle slot.](../../comparisons/previews/324.png)](../../comparisons/324.gif)

<!-- capture 324 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/324.gif)

| A · Finished Vulkan frame | B · RenderDoc replay |
| --- | --- |
| One crate has a checkerboard where the wood should be. | Draw five binds the checkerboard texture and fills the lower middle slot. |

Follow the outlined crate and its texture thumbnail through draws four, five and six. RenderDoc replays the same captured frame one draw at a time. The pause on draw five helps you inspect the mistake and says nothing about GPU timing.

`./capture --play 324` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkframe.gd) · [Vulkan source](../../game/native/vkframe/main.cpp)

[Inspect the six draws](../../game/native/vkframe/inspect_frame.py) · [RenderDoc setup](../../game/native/vkframe/README.md)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-326"></a>

## Graphics quality presets and scalability

**In short** — Bundle settings like shadows, view distance and effects so players can trade detail for speed on their hardware.

![Graphics quality presets and scalability. A, left — The low preset draws fewer pixels and skips shadows and edge smoothing. B, right — The high preset restores full scale, shadows, smoother edges and darker corners.](../../comparisons/326.png)

<!-- capture 326 -->
**Gameplay**

| A · Low quality preset | B · High quality preset |
| --- | --- |
| The low preset draws fewer pixels and skips shadows and edge smoothing. | The high preset restores full scale, shadows, smoother edges and darker corners. |

Compare the rail edges and the shade around the crates against the settings card. This preset deliberately changes resolution scale, shadows, multisample anti-aliasing and ambient occlusion together.

`./capture --play 326` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [Low latency with XeLL](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc)

---

[Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Smooth motion without adding control lag →](display.md)
