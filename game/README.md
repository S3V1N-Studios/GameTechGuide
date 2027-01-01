[Guide home](../README.md) · [Find an ID](../INDEX.md) · [Replay list](cases.tsv) · [Contribute](../CONTRIBUTING.md)

# Play a comparison

**Can you still jump after your boots leave the ledge?** Once you have [the tools](#what-you-need), open a terminal in the repository root, the folder that contains `capture`. Run this command and watch once before touching the controls.

```sh
./capture --play 520
```

Watch the gold jump mark. Both couriers press jump four ticks after leaving the edge, about 67 milliseconds late. A falls. B gets seven ticks of grace, about 117 milliseconds, and reaches the far side. That little allowance is [coyote time](../wiki/play/input.md#item-520).

Now try `./capture --play 521`. This time the press comes **before landing**. Only B remembers the tap long enough to jump again.

**Beacon Run** has a built-in replay for all 583 entries. Replace `520` with the number beside any comparison. To look up a few at once, run `./capture --list --only 14,144,520,581`. The list includes a cue for where to look or what to listen for. You can also [browse the guide](../README.md) and open its pictures, loops and audio without installing the game.

## Take control

| Key | What happens |
| --- | --- |
| Arrow keys or WASD | Take over both views together. In 520, hold Right to run toward the gap. |
| Space | Jump, fire or trigger the scene’s action. Try tapping just after the edge. |
| R | Restart the automatic replay. |
| Escape | Close the game. |

The automatic sequence repeats until you take control. Some comparisons demonstrate a fixed camera move, calculation or measurement. Controls vary by scene.

### Listen to both sides

Start at a low volume. In `./capture --play 581`, listen to the wind and surf under “Watch the gate!” **Hold Tab for B** and release it for A. Press R to hear the same moment again. In B the background gets quieter as the warning starts and comes back after the last word.

- In 364, press Space to start the footsteps. Hold Tab during a step to hear B.
- In 406 and 407, both views share one soundtrack. Compare the caption or direction cue.
- In 409, press Space to enable menu narration. Use Up and Down to move, Left and Right to change a setting, and Space to repeat it.

**GIFs are silent.** The 34 listening tests have separate **Hear A** and **Hear B** WAV links. In 420 and 421 the sound stays identical while the work or memory changes. In [573](../wiki/sound/mix.md#item-573) the game synthesizes an original bass loop. A second instrument enters on the beat when the courier crosses into danger.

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

## Native Vulkan examples

Most examples only need the game. The following 13 also use a small offscreen program in [native](native). On Linux install a C++17 compiler (g++), the Vulkan development headers and loader, and glslangValidator. On Debian these are available as `g++`, `libvulkan-dev` and `glslang-tools`. The launcher builds only selected helpers, caches them by source content in `.game-cache/native` and recreates their output for each recording or play session. Use a physical Vulkan 1.2 or newer GPU with the listed features.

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

A teaching model isolates an idea. For example, [217](screen.gd) combines four small images to explain reconstruction without running XeSS. A measurement describes the work in that scene. A lower node count alone tells you little about the frame rate on another machine. Use direct measurements on the target device for latency, display timing or performance decisions.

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
