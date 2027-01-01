[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Find the cause of stutter

**Try this.** Repeat the same slow part three times. Compare individual frame times on the main processor and the graphics chip. Look at the spikes before the average.

## On this page

[Frame Budget](#item-226) · [Frame pacing](#item-315) · [Frame-time graph and 99th percentile](#item-316) · [GPU Profiling](#item-227) · [CPU profiling](#item-323) · [Frame debugger (RenderDoc)](#item-324) · [Graphics quality presets and scalability](#item-326)

<a name="item-226"></a>

## Frame Budget

**In short** — The time available for each picture. At 60 frames per second, you get about 16.7 milliseconds.

![Frame Budget. Without — Slow frames cross the target. With — Frames fit the time available.](../../comparisons/226.png)

<!-- capture 226 -->
*Illustration* · [Contribute footage for 226](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Frame pacing](../../wiki/speed/measure.md#item-315) · [Frame-time graph and 99th percentile](../../wiki/speed/measure.md#item-316) · [GPU Profiling](../../wiki/speed/measure.md#item-227) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frame-budget) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-315"></a>

## Frame pacing

**In short** — Spaces pictures evenly. A steady 60 frames per second can feel smoother than a higher average with frequent pauses.

![Frame pacing. Without — Frames arrive in bursts. With — Frames arrive evenly.](../../comparisons/315.png)

<!-- capture 315 -->
*Illustration* · [Contribute footage for 315](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Frame-time graph and 99th percentile](../../wiki/speed/measure.md#item-316) · [Frame rate cap / FPS limiter](../../wiki/speed/display.md#item-317) · [Variable refresh rate (VRR, FreeSync, G-SYNC)](../../wiki/speed/display.md#item-319) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-316"></a>

## Frame-time graph and 99th percentile

**In short** — A graph shows individual slow frames. At the 99th percentile, about 1 frame in 100 takes longer.

![Frame-time graph and 99th percentile. Without — Average hides the hitch. With — Tall bar reveals the slow frame.](../../comparisons/316.png)

<!-- capture 316 -->
*Illustration* · [Contribute footage for 316](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-227"></a>

## GPU Profiling

**In short** — Measures which drawing jobs take the graphics chip the most time, like shadows or water.

![GPU Profiling. Without — Only the total time is known. With — Find the expensive drawing job.](../../comparisons/227.png)

<!-- capture 227 -->
*Illustration* · [Contribute footage for 227](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gpu-profiling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-323"></a>

## CPU profiling

**In short** — Times game logic, physics and other work on the main processor to find out what’s keeping a frame waiting.

![CPU profiling. Without — Only total time is known. With — Identify expensive game logic.](../../comparisons/323.png)

<!-- capture 323 -->
*Illustration* · [Contribute footage for 323](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-324"></a>

## Frame debugger (RenderDoc)

**In short** — Lets you step through the drawing of one frame to see exactly when a texture, shadow or object went wrong.

![Frame debugger (RenderDoc). Without — Only the broken result is visible. With — Find the draw that went wrong.](../../comparisons/324.png)

<!-- capture 324 -->
*Illustration* · [Contribute footage for 324](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-326"></a>

## Graphics quality presets and scalability

**In short** — Bundle settings like shadows, view distance and effects so players can trade detail for speed on their hardware.

![Graphics quality presets and scalability screenshot. Without on the left, with on the right.](../../comparisons/326.png)

<!-- capture 326 -->
**Game capture** · [Replay 326](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the railing and distant trees. The HUD stays at full resolution.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [Low latency with XeLL](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc)

---

[Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Smooth motion without adding control lag →](display.md)
