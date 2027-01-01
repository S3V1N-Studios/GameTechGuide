[Guide home](../README.md) · [Find an ID](../INDEX.md) · [Replay list](cases.tsv) · [Contribute](../CONTRIBUTING.md)

# Play a comparison

**Can you still jump after your boots leave the ledge?** Once you have [the tools](#what-you-need), open a terminal in the repository root, the folder that contains `capture`. Run this command and watch once before touching the controls.

```sh
./capture --play 520
```

Watch the gold jump mark. Both couriers press jump four ticks after leaving the edge, about 67 milliseconds late. A falls. B gets seven ticks of grace, about 117 milliseconds, and reaches the far side. That little allowance is [coyote time](../wiki/play/input.md#item-520).

Now try `./capture --play 521`. This time the press comes **before landing**. Only B remembers the tap long enough to jump again.

**Beacon Run** has a built-in replay for all 679 entries. Replace `520` with the number beside any comparison. To look up a few at once, run `./capture --list --only 14,144,520,581`. The list includes a cue for where to look or what to listen for. You can also [browse the guide](../README.md) and open its pictures, loops and audio without installing the game.

Try [first-person sound](#first-person-audio-benchmark) with `./capture --play 625` to hear a wall open and close.

For the [voxel benchmark](#voxel-benchmark), run `./capture --benchmark` to time four laps or `./capture --play 585` to inspect the merged rectangles.

## Take control

| Key | What happens |
| --- | --- |
| Arrow keys or WASD | Take over both views together. In 520, hold Right to run toward the gap. |
| Space | Jump, fire or trigger the scene’s action. Try tapping just after the edge. |
| R | Restart the automatic replay. |
| Escape | Close the game. |

The automatic sequence repeats until you take control. Some comparisons demonstrate a fixed camera move, calculation or measurement. Controls vary by scene.

### Find a replay without starting Godot

From the repository root, use Python 3.10 or newer on Linux. The search checks the name, short definition and viewing cue for each comparison. It ignores case and looks for all the words, in any order.

```sh
./capture --find "coyote time"
./capture --find "shallow angles"
./capture --list --only 520,521
```

The first column is the replay ID. The remaining columns show the scene, frame count, name and what to watch for. Use the ID with `--play` once you have the [runtime requirements](#what-you-need).

### Listen to both sides

Start at a low volume. In `./capture --play 581`, listen to the wind and surf under “Watch the gate!” **Hold Tab for B** and release it for A. Press R to hear the same moment again. In B the background gets quieter as the warning starts and comes back after the last word.

- In 364, press Space to start the footsteps. Hold Tab during a step to hear B.
- In 406 and 407, both views share one soundtrack. Compare the caption or direction cue.
- In 409, press Space to enable menu narration. Use Up and Down to move, Left and Right to change a setting, and Space to repeat it.

**GIFs are silent.** The 90 listening tests have separate **Hear A** and **Hear B** WAV links. In 420, 421, 675, 676 and 678 the sound stays identical while the work or memory changes. In [573](../wiki/sound/mix.md#item-573) the game synthesizes an original bass loop. A second instrument enters on the beat when the courier crosses into danger.

### Try controller rumble

Run `./capture --play 524` with a controller that supports vibration. Press Up to opt in, then Space to release the weight. Press Down to stop. A short, firm pulse marks impact. A softer tap follows. Switching away from the game disarms the controller.

In automatic replay the game sends start and stop commands to a disconnected Godot input slot. The chart reads back both motor strengths. It cannot measure how the motors actually move. Recordings and tests never activate a physical controller.

`./capture --check` verifies both motor levels, both durations and the silent gap on every replay tick. With g++, pkg-config and SDL 3.2 or newer development files, it also [replays the four changes on an SDL virtual controller](native/rumble/check.cpp) and checks the events received. This second check is separate from the physical driver.

## What you need

- **For the launcher**, use Python 3.10 or newer. On Linux x86-64 it downloads [Godot 4.8 stable](https://github.com/godotengine/godot/releases/tag/4.8-stable) into `.game-cache` on first use and checks the archive and executable. To use an existing copy or a different platform, set `GODOT` to the official 4.8 stable executable, build `6b1d9928d`.
- **For play and recording**, use a physical integrated or discrete Vulkan GPU with Godot Forward+ support. Install Vulkan Tools for `vulkaninfo`. Interactive play needs a graphical desktop.
- **For recording**, use a Linux environment with `Xvfb`, `xvfb-run`, `xauth` and [FFmpeg](https://ffmpeg.org/ffmpeg-filters.html#palettegen) with PNG, GIF and palette filters. Keep a few gigabytes free for a complete run. NumPy is optional.

Run these checks separately from the repository root.

```sh
./capture --probe
./capture --check
```

`--probe` lists Vulkan devices without opening the game. If only a software device such as llvmpipe appears, check the graphics driver and restart after a driver update. Play and recording require a physical GPU.

`--check` checks the guide’s entry and image mappings, exercises Markdown replacement in memory and steps both sides of every replay with drawing disabled. It can run without a display. You still need to record and review the result to check GPU shaders, pictures and sound.

On Linux, a machine with a separate driver setup can use an optional executable at `~/.config/gametechguide/gpu-wrapper`. It takes a command followed by its arguments and runs that command with the local driver environment. The launcher tries the ordinary driver first and retries through this wrapper only if the probe fails to find physical hardware. An explicit `VK_DRIVER_FILES` or `VK_ICD_FILENAMES` selection takes precedence. The engine checks the selected GPU again before starting a scene.

## First-person audio benchmark

[Browse all 56 comparisons](../wiki/acoustics/README.md) · [Watch the first-person route](../comparisons/measurements/acoustics/route.mp4) · [Read the recorded results](../wiki/acoustics/README.md#what-can-we-skip-without-changing-the-sound)

Run from the repository root on Linux x86-64. Install the [voxel benchmark dependencies](#voxel-benchmark), FFmpeg with EBU R128 metering and libmysofa with its headers and standard MIT KEMAR data. Debian packages include `ffmpeg`, `libmysofa-dev` and `libmysofa1`. The program looks for `/usr/share/libmysofa/MIT_KEMAR_normal_pinna.sofa`. The optional preview uses FFmpeg with libx264 and AAC. Replays and recording also use the [Godot and Vulkan tools](#what-you-need).

```sh
./capture --play 625
./capture --audio-benchmark --preview
./capture --audio-benchmark --seed 42 --laps 3 --voices 128
./capture --audio-benchmark --preview --loopback
```

### Compare the sound

Begin at low volume. The game loops each recording for four seconds. Listen to A, hold **Tab** to hear B at the same point and release to return. Both clips start together and keep looping on the audio thread. Tab changes their gains without seeking. **Up** and **Down** change meters, **R** restarts the loop and **Escape** closes it. Launch again for new measurements. The two traces plot peaks of the left and right channels in 375-sample windows using a square-root scale. The picture is a view from the benchmark. The test itself can use a smaller acoustic scene.

The [native program](native/acoustics/main.cpp) creates original effects and mixes both sides at 48 kHz. The [capture step](native/acoustics/report.py) meters the signal before and after encoding to stereo 16-bit PCM. Both sides use one gain when the amount of sound is important. Comparisons marked `matched` in their TSVs use separate gains for similar integrated loudness, within 0.3 LU. The target is −20 LUFS with 3 dB of true-peak headroom. Loud transients can require a quieter target. LUFS measures loudness over the clip and dBTP estimates the highest peak including the signal between samples.

For [644](../wiki/acoustics/spatial.md#item-644), audition a custom compatible two-ear SOFA file with `BEACON_HRTF=/path/to/ears.sofa ./capture --play 644`. Alternatively try `BEACON_HEAD_SCALE=1.1 ./capture --play 644`. The scale adjusts filter duration from 0.8 to 1.2. Use a value different from 1 with the reference ears. Recording always uses the default 0.88 profile. A scaled head is an approximation. [648](../wiki/acoustics/spatial.md#item-648) uses scripted turns. The [discrete 5.1 file](../comparisons/audio/649-surround.wav) in 649 uses front left, front right, center, bass, back left and back right channels. The two main WAVs remain stereo.

The measured head responses come from Bill Gardner and Keith Martin’s [KEMAR measurements](https://sound.media.mit.edu/resources/KEMAR.html), copyright 1994 MIT Media Laboratory. [libmysofa](https://github.com/hoene/libmysofa) reads and resamples the installed data. The runner reads the SOFA data and any personal profile locally. The guide includes only the rendered clips.

### Run the same workload again

Each run creates its own `.captures/sound-*` folder. Choose a seed from 0 to 4,294,967,295, 1–12 paired laps and 32, 64, 128, 256 or 512 sources. Defaults are 73, two laps and 64 sources. The [route](native/acoustics/route.cpp) visits ten sites for four seconds each. One voxel spans a metre. Both listeners follow the same view, which resets at every cut. The tunnel and bridge change at local ticks 60 and 180 out of 240.

- **Playback** — `a.wav` and `b.wav` let you hear the baseline and enhanced scenes. `levels.tsv` records the output levels. The optional `route.mp4` has B first, A second and a selectable location track. The 12 FPS preview, rain, water shading, encoding and readback run outside measurement.
- **Mixer** — The [mixer test](native/acoustics/tour.cpp) compares all sources with distance-based culling on the same enhanced scene. It builds source clips first. Each block updates geometry, listener position, attenuation, stereo gains and filtering. A ray samples the intervening cells three times per metre and counts each traversed cell once. The optional cull skips only silent background sources outside 12 metres, after any fade. Both mixes must agree sample for sample on every block. Timing order alternates and the first pass warms both mixers. `blocks.tsv` records the individual steps. On edits, `edit_to_filter_us` stops once the new primary filter coefficients are ready. It excludes the gain ramp and sound device. `summary.tsv` includes buffer, cell and source payload sizes, excluding allocator, graphics and logging overhead. `capacity.tsv` repeats the village with five voice counts, skipping 20 warm-up blocks per count. The command prints the median and 99th percentile for both mixers at every count.
- **Rendering** — [Frame timing](native/acoustics/frames.cpp) compares the same draw with the mixer off and with a full 800-sample optimized block on the CPU before each draw. Geometry and edits match. The GPU query covers the main draw. Wall time includes edits, shadow updates, mixing and the wait for GPU completion. `frames.tsv` contains individual steps. `frames-summary.tsv` divides the frame count by elapsed time and computes the same ratio for the slowest 1%. These figures describe this isolated pass. An interactive game runs additional work and can overlap threads.
- **Software loopback** — Add `--loopback` to test a private PipeWire null sink at 128 and 512 frames. This requires PipeWire with SPA clock recovery flags, pw-link, pkg-config and libpipewire-0.3-dev. The [runner](native/acoustics/loopback/runner.py) launches its own server and never uses desktop speakers or microphone input. It sends the first four seconds of B at quarter amplitude and replaces the first stereo frame of each block with a marker. Each returned block is checked against its source. The logs separate missed returns, late callbacks and server recoveries. Physical button-to-ear latency needs separate hardware measurements.

### Refresh the listening tests

```sh
./capture --only 674,675,676,677,678 --force
./capture --only "$(seq -s, 624 679)" --force
./capture --check
```

The optimization tests time paired operations with a monotonic CPU clock. Each TSV retains numbered samples in collection order and nearest-rank medians and 99th percentiles. Compare both clocks in [675](../wiki/acoustics/mix.md#item-675). One measures mixer work while the other includes waiting for the worker. Tests 675, 676 and 678 require identical output. The other 53 require different recordings. The guide verifies file hashes, levels, timing summaries and the recorded benchmark. Follow [the local review and apply steps](#apply-reviewed-results) after a capture. Recheck performance on the intended hardware.

## Voxel benchmark

[Browse the 40 voxel comparisons](../wiki/voxel/README.md) · [Watch the route](../comparisons/valley.gif) · [See the recorded timings](../comparisons/measurements/valley/summary.tsv)

The benchmark runs offscreen on Linux x86-64. It uses Python 3.10+, g++ with C++17 and SSE2, the OpenGL and EGL development headers and libraries, and a hardware OpenGL 4.5 core driver with EGL device enumeration and timer queries. Debian package names include `g++`, `libgl-dev` and `libegl-dev`. The first run compiles the [native program](native/voxel/main.cpp) into the ignored cache. No SDK downloads or graphical session are needed for the route. Add FFmpeg for the optional GIF.

### Run the same camera path twice

```sh
./capture --benchmark
./capture --benchmark --seed 42 --laps 6 --preview
```

A draws one quad for each exposed face. B merges adjacent faces of the same material with bit masks. Both use the same [64 × 32 × 64 valley](native/voxel/valley.cpp), camera, shaders, shadows and edits. The generator varies the terrain roughness and trees with the seed. Use a seed from 0 to 4,294,967,295 and 1 to 50 paired laps. The defaults are seed 73 and four laps.

The [route](native/voxel/tour.cpp) spends 40 frames each on the ridge, forest, mine, village, bridge and lake. It removes the center of the bridge at frame 180 and restores it at 220, counting from zero. Both edits rebuild the whole mesh and shadow map. To compare a full rebuild with a local one, see [586](../wiki/voxel/updates.md#item-586).

The native program expands each mesh into unit faces to check its surface and materials before timing. A warm-up lap compares 60 pairs of images, including the edits. The largest frame-wide mean absolute RGB difference must be under one level on a 0–255 scale. Tiny differences are possible along triangle edges. Timed laps alternate which side runs first. A GPU wait ends each frame. Keep other GPU work low and repeat a run before drawing conclusions from small differences.

Every run prints a new directory under `.captures/valley-*`. Files from earlier runs stay intact.

| File | What to check |
| --- | --- |
| [frames.tsv](../comparisons/measurements/valley/frames.tsv) | One row per frame and side. Filter `changed_cells` for edits, then compare the cost with ordinary frames. |
| [summary.tsv](../comparisons/measurements/valley/summary.tsv) | Initial triangle count and memory, median CPU submission and GPU drawing, wall-clock median, 99th percentile, maximum and median edit frame. Includes hardware, resolution, seed and image error. |
| [valley.gif](../comparisons/valley.gif) | Optional `--preview` of the merged mesh. Every fourth frame of the untimed lap plays at 12 FPS. |

**Read the clocks separately.** `mesh_host_ms` covers the edit and CPU-side rebuild, including buffer and shadow setup calls. `draw_host_ms` covers timer and draw submission. `draw_gpu_ms` measures only the main draw on the GPU. `frame_wall_ms` covers the entire synchronous step through query retrieval, including any rebuild. CPU and GPU work can overlap within that interval. Adding the columns would double-count some work. These are 576 × 324 offscreen measurements. Display, input, simulation and pipelining between frames are outside this test. Bytes refer to the dense cell array and vertex buffer payload, excluding allocator overhead, textures and temporary buffers.

### Run a specific experiment

```sh
./capture --play 585
./capture --only 585,586,598,620 --force
./capture --only "$(seq -s, 584 623)" --batch-size 40 --force
```

IDs 584–623 also use the [Godot and Vulkan setup](#what-you-need) for replay and recording. The native program runs both alternatives and checks their outputs first. Godot shows the resulting frames and measurements together. Space toggles the meters. Up and Down cycle through measurements. On motion examples, hold Left or Right to step through the saved frames. R restarts playback. Launch the command again for new timings.

The last command measures all pairs before encoding any of them. Smaller batches need less temporary space. Recording stages images, GIFs and TSVs in `.captures/ready`. Follow the [review and apply instructions](#apply-reviewed-results) to update the local guide.

### Read a comparison table

The two columns refer to the same workload, except for the change described above the table. Some experiments use smaller, purpose-built scenes so an edge, tunnel or texture stays visible. Each [TSV](../comparisons/measurements/585.tsv) gives units, exact counts, numbered pairs in collection order, hardware and timing summaries. A microsecond (µs, `us` in the file) is 0.001 ms. A shorter bar means a smaller value. That can mean fewer triangles, less time, or lower throughput, so check the label.

- CPU intervals use a monotonic clock. GPU intervals use OpenGL elapsed-time queries or paired device timestamps. The table names the measured stage. A test that waits for a GPU result includes that wait in its wall time.
- The usual test warms up each side five times, then alternates A/B and B/A for 51 measured pairs. Table labels give the actual number of samples. The [timestamp comparison](../wiki/voxel/hardware.md#item-616) times one draw with both clocks. The [adaptive test](../wiki/voxel/hardware.md#item-617) changes the sample count in response to recorded GPU time.
- Medians and percentiles use the nearest rank. Below 100 samples the file reports a maximum because the 99th percentile would select that same sample. A tie can reflect timer precision. Compare whole workloads before choosing an optimization.
- `./capture --check` recomputes summaries from the checked-in samples and exercises the replay reader. Recording with `--force` reruns the native algorithms and their correctness checks on your hardware.

The [transition-cell tables](native/voxel/transvoxel_tables.inc) in [610](../wiki/voxel/surfaces.md#item-610) come from [Eric Lengyel’s Transvoxel repository](https://github.com/EricLengyel/Transvoxel). The source includes the MIT copyright and permission notice. Retain it when distributing the tables or binaries containing them.

## Native Vulkan examples

Most examples only need the game. The 13 below use small offscreen programs in [native](native). The [presentation tests](#presentation-and-latency) and the [Windows SDK examples](#windows-sdk-examples) have separate setup instructions. On Linux install a C++17 compiler (g++), the Vulkan development headers and loader, and glslangValidator. On Debian these are available as `g++`, `libvulkan-dev` and `glslang-tools`. The launcher builds only selected helpers, caches them by source content in `.game-cache/native` and recreates their output for each recording or play session. Use a physical Vulkan 1.2 or newer GPU with the listed features.

| Replay | What it runs | Extra requirements and scope |
| --- | --- | --- |
| [79 and 80](native/vkrays/main.cpp) | Water reflections and inline checks for blocked sunlight | Vulkan acceleration structures, ray queries and buffer device addresses. A second shader path checks the hits against every triangle. |
| [91](native/vknrd/main.cpp) | NVIDIA Real-Time Denoisers (NRD), RELAX specular | [Install NRD](#nvidia-sdk-examples) to render the wet-floor reflection. |
| [215, 291 and 292](native/vkngx/main.cpp) | NVIDIA DLSS Super Resolution, DLAA and Ray Reconstruction | [Install DLSS](#nvidia-sdk-examples). The driver must report support for the requested feature on an RTX GPU. |
| [229](native/vkqueue/main.cpp) | Graphics and compute submissions on one queue or two | Separate graphics and compute families with timestamps. Each displayed trace comes from a median-duration run of 31 trials. Overlap varies with the workload and hardware. |
| [232 and 299](native/vkrate/main.cpp) | Coarse shading around a fine region | Hardware fragment shading rate, a rate attachment and fragment invocation statistics. A script moves the focus in 299. |
| [247 and 248](native/vkdepth/main.cpp) | Depth prepass and early depth tests | Fragment storage atomics. Color and depth must agree for the two views. The counters cover the color pass. |
| [289](native/vknis/UPSTREAM.md) | NVIDIA Image Scaling | The included MIT-licensed SDK shader runs at full precision on SDR input. |
| [324](native/vkframe/README.md) | Vulkan frame capture and inspection | Matching RenderDoc library, development header and Python replay module. See the linked setup for a local install. Only the demo opts into the capture layer. |

For example, `./capture --only 79,80` records the two ray tests. If a required feature is missing, that example stops with a diagnostic and the remaining supported recordings can continue. The published images are still available on any device. No program needs to inspect another running game.

The [implementation list](../IMPLEMENTATIONS.md) distinguishes a native product run from an independent example. Some techniques are implemented in software within the game to show intermediate data. The final game view still requires the GPU.

## NVIDIA SDK examples

**To see the results, open the pictures and GIFs.** You only need an SDK to record or play these four scenes locally. The wiki includes the original source for the demonstrations. NVIDIA supplies the separate software kits.

| Want to see… | Open the comparison | What stays the same |
| --- | --- | --- |
| A small picture enlarged | [215 · DLSS Super Resolution](../wiki/picture/upscaling.md#item-215) | Both views start at 288 × 144 and end at 576 × 288. Follow the gold arrow. |
| Thin lines at full size | [291 · DLAA](../wiki/picture/jaggies.md#item-291) | Both render at 576 × 288. Compare the crossing wires. |
| Noise removed from the water | [292 · DLSS Ray Reconstruction](../wiki/lighting/noise.md#item-292) | Both use the same one-ray input at native resolution. |
| Noise removed while moving | [91 · NRD](../wiki/lighting/noise.md#item-91) | Both use the same camera and wet-floor samples. |

### Install locally

Use Linux x86-64, Git and the [Vulkan tools](#native-vulkan-examples) above. For NRD also use Bash, CMake 3.30 or newer and Ninja. The build fetches ShaderMake, MathLib and the [DirectX Shader Compiler](https://github.com/microsoft/DirectXShaderCompiler/releases) version selected by ShaderMake. The original runs used a GeForce RTX 4060 Ti.

1. Read the licenses for the kits you need. [DLSS 310.9.16 and NGX](https://github.com/NVIDIA/DLSS/blob/v310.9.16/LICENSE.txt) cover 215, 291 and 292. [NRD 4.18.0](https://github.com/NVIDIA-RTX/NRD/blob/v4.18.0/LICENSE.txt) covers 91. NVIDIA treats use as acceptance. Check that you have authority to accept the terms.
2. Run `python3 game/native/setup_rtx.py` to display the links and options. This alone downloads nothing.
3. If you accept both licenses, run the following from the repository root. For one kit, add `--only dlss` or `--only nrd` to the first command and select only its IDs in the second.

```sh
python3 game/native/setup_rtx.py --accept-licenses
./capture --only 91,215,291,292
```

The [installer](native/setup_rtx.py) checks the pinned Git revisions and the DLSS library hashes. It builds NRD with embedded Vulkan shaders. It keeps the kits and build files under the ignored `.game-cache/rtx` directory without installing system packages. If a kit or hardware feature is unavailable, that capture stops with a diagnostic. The launcher never substitutes an imitation.

To move the magnifier in `./capture --play 215` or `./capture --play 291` use the arrow keys. Space centers it on the example. The native scenes run offscreen before playback starts. The player then shows those recorded frames.

### How the measurements work

- [The tram](native/vkngx/tram.glsl) supplies one center sample per input pixel for A. B shifts sample positions slightly between ticks and submits color, depth, motion vectors and the shifts to NGX. Super Resolution runs in Performance mode. DLAA keeps the original dimensions. Both request NVIDIA’s transformer preset K.
- [The harbor](native/vkngx/reflection.glsl) sends one noisy input to both views. Ray Reconstruction receives the same color plus depth, camera matrices, motion, surface normals, roughness, material colors and reflection distances. The camera stays still. Ray Reconstruction requests preset E and cycles through 32 sample positions. The check compares flicker in the lower third across frames.
- [The moving camera](native/vknrd/pier.comp) samples a wet floor. [NRD RELAX](native/vknrd/main.cpp) filters the reflected light. An independent 64-ray estimate checks a subset of the floor pixels. That estimate never enters the denoiser. On the test machine, root mean square error in 8-bit display colors fell from 33.20 to 7.89 across 67,783 samples.
- All four run the simulation at 60 ticks per second and save one frame in five. The ray examples use analytic intersections in Vulkan compute shaders. The GIFs compare the pictures. They cannot measure frame rate, hardware ray-tracing throughput or input lag. Check each local `.captures/ID.log` for the actual run. The explicit presets cleared Vulkan validation errors seen with automatic selection on the test machine. Driver overrides and GPU differences can change the results. Even on the same GPU, repeated Super Resolution and DLAA runs can differ slightly in pixel color.

**Credits** — Beacon Run uses NVIDIA® DLSS, NVIDIA® NGX and NVIDIA® Real-Time Denoisers from NVIDIA Corporation. NVIDIA and the associated marks belong to NVIDIA Corporation. The project does not redistribute those SDKs. Before distributing your own application, review the terms for your build, including the [DLSS and NGX supplement](https://github.com/NVIDIA/DLSS/blob/v310.9.16/LICENSE.txt) on attribution and [notice before commercial release](https://developer.nvidia.com/sw-notification).

## Presentation and latency

Open the GIFs to see what changed. Use the linked measurements if you want to check a number. These two tests run on a private Xvfb display even when you select interactive playback. They do not change the desktop refresh rate. Both require the [Vulkan build tools](#native-vulkan-examples) and Xvfb listed above.

| Example | Additional requirements | What the recording shows |
| --- | --- | --- |
| [318 · VSync](../wiki/speed/display.md#item-318) | X11 Present, XCB headers and libraries (`libxcb1-dev`, `libxcb-present-dev`) | How long it takes to present 25 pictures with and without waiting for a virtual refresh. |
| [322 · Low-latency scheduling](../wiki/speed/display.md#item-322) | Xlib headers (`libx11-dev`), NVIDIA GPU, [VK_NV_low_latency2](https://docs.vulkan.org/refpages/latest/refpages/source/VK_NV_low_latency2.html), present IDs, present waits, timeline semaphores and immediate presentation | How much time passes between checking the fire button and the GPU finishing the shot. |

```sh
./capture --only 318,322
```

**318.** [The renderer](native/xpresent/main.cpp) makes 25 pictures on the GPU. [X11 Present](https://man.archlinux.org/man/extra/libxpresent/XPresentPixmap.3.en) copies the ready pictures asynchronously on A and waits for a virtual refresh on B. It reports when each copy finishes. Both paths read back the same pixels. The animation steps through matching picture numbers so you can compare the dots on one time scale. In the [data](../comparisons/measurements/318.tsv), both elapsed microseconds and refresh counts start at zero for each side. The times exclude drawing. A virtual display cannot show a physical tear or measure the refresh performance of your monitor.

**322.** [The shooter](native/vklatency/main.cpp) checks a scripted trigger before presenting the preceding frame on A. On B it first presents that frame, acquires the next image and waits for the NVIDIA driver’s pacing signal. It then checks the trigger. Both paths render the same sequence. A separate test with the driver switch alone showed little change here. The gold interval includes time spent waiting for the preceding Xvfb presentation on A. The green interval comes from the driver’s GPU start and end markers and can exceed the time spent drawing.

The [timings](../comparisons/measurements/322.tsv) list 16 frames per trial, beginning at frame 0. The trigger fires at frame 6. Each trial uses its own first input sample as the time origin. Sort the five trigger latencies for each mode and take the middle run, marked `trial_rank = 3`. The GIF replays that whole run in slow motion. **These times combine input scheduling and NVIDIA pacing.** They exclude physical input and screen delay. The code calls NVIDIA’s Vulkan extension directly. It does not run the separate Reflex SDK, AMD Anti-Lag 2 or Intel XeLL.

## Windows SDK examples

**Viewing the guide requires no installation.** To record these scenes on Linux, the launcher compiles small Windows programs and runs them in Wine on a private X server. Only the selected SDKs need to be installed. These recordings used an RTX 4060 Ti, Wine 10, DXVK and VKD3D-Proton from Proton Experimental. This is a tested compatibility setup. Other drivers and versions can behave differently.

| Scene | Local software and terms | How to check it |
| --- | --- | --- |
| [58 · HBAO+](../wiki/lighting/contact.md#item-58) | [NVIDIA HBAO+ license](https://github.com/NVIDIAGameWorks/HBAOPlus/blob/ea2885cfa9e07784648a028fdd0cb48a4c85da05/LICENSE.txt), Direct3D 11 feature level 11_0 | Compare the groove below the crystal with a raised edge. |
| [217 · XeSS](../wiki/picture/upscaling.md#item-217) | [Intel XeSS 3.0.2 license](https://github.com/intel/xess/blob/v3.0.2/LICENSE.txt), compatible Direct3D 12 GPU, [Vulkan build tools](#native-vulkan-examples) | Compare the moving R and 7 in the magnifier. |
| [329 · DirectStorage](../wiki/speed/loading.md#item-329) | [Microsoft DirectStorage 1.3.0 license](https://www.nuget.org/packages/Microsoft.Direct3D.DirectStorage/1.3.0/License), Direct3D 12 GPU decompression | Compare the GPU input size. Check that the same scene arrives. |

1. Use Linux x86-64 with the [recording tools](#what-you-need), `wine64`, the MinGW-w64 C++ compiler `x86_64-w64-mingw32-g++` and Proton Experimental. The [runner](native/windows_runner.py) looks in `~/.local/share/Steam/steamapps/common/Proton - Experimental`. Set `BEACON_PROTON` to your installed Proton directory if it lives elsewhere.
2. Review the licenses for the kits you plan to use. Run `python3 game/native/setup_windows.py` to print links and options without downloading anything.
3. If authorized and you accept the terms, run these commands from the repository root. To select a single kit, append `--only hbao`, `--only xess` or `--only dstorage` to the setup command and select its ID in the capture command.

```sh
python3 game/native/setup_windows.py --accept-licenses
./capture --only 58,217,329
```

[Setup](native/setup_windows.py) checks the selected files against pinned hashes and keeps the unchanged SDK files and notices in `.game-cache/windows`. The launcher checks them again before use. The first run creates its own Wine profile under `.game-cache/wine`. Allow about 2 GB for the profile, local runtimes and temporary frame data. The launcher never starts Steam or changes another game’s Wine profile. Each kit remains under its own terms and is excluded from this repository.

### What the Windows runs measure

- [HBAO+](native/winhbao/main.cpp) uses NVIDIA’s D3D11 library. It shades a common ambient-light buffer using depth from 23,848 triangles at 1152 × 648. Both sides use the same direct lighting and reduce to 576 × 324. The program checks that contact shadows darken the channel and preserve the sampled bright lip.
- [XeSS Super Resolution](native/winxess/main.cpp) uses the Intel XeSS-SR runtime in the 3.0.2 package. [The Vulkan input pass](native/winxess/source.cpp) shares the [tram](native/vkngx/tram.glsl) with DLSS. A enlarges a centered sample with bilinear filtering. B gets jittered color, motion and depth for 236 ticks, including 120 warmup ticks. Both start at 288 × 144 with linear floating-point color and use the same conversion to SDR at 576 × 288. During `./capture --play 217`, use the arrows to move the magnifier and Space to reset it.
- [DirectStorage](native/windstorage/main.cpp) packs [12 original coastal tiles](native/windstorage/coast.h) into one GDeflate file. The CPU and GPU configurations run in separate processes. Both use buffered reads and the same Direct3D 12 destination. The launcher checks identical decoded pixels. The program verifies [the selected decompressor](https://learn.microsoft.com/en-us/windows/win32/dstorage/dstorage/nf-dstorage-idstoragequeue2-getcompressionsupport) before and after processing. A CPU fallback on B fails the test.
- The [DirectStorage data](../comparisons/measurements/329.tsv) includes the return flags, each tile’s compressed size and five runs per path after warmup. In the published run, `0x4` selects CPU decompression and `0x19` selects optimized GPU decompression with compute and copy queues. Times run from submission until the completion signal, excluding the validation readback. The replay reveals tiles at equal speed. Input sizes describe the logical data at that stage. The example cannot measure physical bus traffic or predict cold game loading time.

## Record a few examples

Use `--only` with a comma-separated list of IDs.

```sh
./capture --only 14,144,520,581
```

Recording runs silently on a **private Xvfb display**. Your desktop stays free. The physical GPU still renders the scene. Missing display tools stop the recording. Only `--play` opens an interactive game window.

Open `.captures/ready` and check the saved files. This batch gives you four different things to verify.

| File | Check |
| --- | --- |
| `014.png` | The ball picks up a rosy tint on the side facing the red wall. |
| `144.png` | The same 28 boxes use 28 mesh nodes in A and one in B. Draw counts can match. |
| `previews/520.png` and `520.gif` | Open the loop to see the press and both landings. The still shows one moment. |
| `581.gif`, `audio/581-a.wav` and `audio/581-b.wav` | Listen through the warning and compare the background trace. |

Run `./capture` for the full set. Repeat the same command after an interruption to reuse verified recordings. Use `./capture --force --only 520` to replace a staged result. For smaller batches, try `--batch-size 8 --encoders 1`. These options control replays per private session and parallel encoding jobs.

Each staged ID has a JSON file with validation results and file hashes. Look in `.captures/520.log` for a replay log, `.captures/failed` for rejection details and any available first frame, or `.captures/startup.log` for a batch startup failure. Recording leaves the published guide untouched.

### What the files show

[The game](main.gd) runs two independent 576 × 324 views with a shared input timeline. A 48-pixel title strip sits above them. The simulation advances at 60 ticks per second. Stills keep the full 1152 × 372 image. Motion saves every fifth tick, scales the pair to 864 × 279 and plays at 12 frames per second with a 0.85-second final hold. Each motion preview keeps one full-size frame from before GIF encoding.

A teaching model isolates an idea. For example, [290](screen.gd) uses a spatial filter to explain enlargement without running Apple MetalFX. A measurement describes the work in that scene. A lower node count alone tells you little about the frame rate on another machine. Use direct measurements on the target device for latency, display timing or performance decisions.

## Apply reviewed results

Use the same selection you inspected. **Every selected ID must have a current, verified staged result** for either command. Omitting `--only` selects the whole guide. If one fails, fix and record it again or explicitly select a smaller reviewed set.

- **For local edits or a pull request**, run `./capture --apply --only 14,144,520,581`. This copies media into [comparisons](../comparisons), updates matching Markdown and removes obsolete versions of those files. Inspect the diff and run `./capture --check` again.
- **For maintainers with the configured mirror**, start from a clean `main` with no staged changes and both remote branches at the local commit. Run `./capture --publish --only 14,144,520,581` directly. It applies the batch, commits changes, pushes to `origin/main` on Gitea and checks that GitHub’s `main` receives the same commit. If delivery fails after the commit, keep it and check both remotes before retrying.

## Import matched footage

All entries have built-in replays. A contributor can also stage a matched pair from another game for a visual comparison. The importer requires FFprobe and FFmpeg’s `drawtext` filter. It discards audio and rejects listening tests.

Use two synchronized 16∶9 stills or clips of at most ten seconds with the same dimensions, frame rate, frame count and duration. Keep the camera, build, seed and input sequence fixed. For a 4× MSAA comparison, supply your own files and replace the note with the actual setup and credit.

```sh
./capture --import-pair 218 off.mp4 on.mp4 --note "Creator and permission. Game build, GPU and driver. Same camera path with MSAA off and at 4x."
```

The note is public. Keep it to one line of up to 350 characters and leave out angle and square brackets. Review the joined pair before applying it. The importer can check the files, but only the contributor can establish which settings ran and who can share the footage. See [how to contribute](../CONTRIBUTING.md) for the source and review requirements.
