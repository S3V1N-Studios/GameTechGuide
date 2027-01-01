[Guide home](../README.md) · [All terms](../INDEX.md) · [Replay list](cases.tsv)

# Play a comparison

**Beacon Run** is a small game built for this guide. Take a courier across a gap, deliver rings on a pier, or steer past a guard. The left and right views run the same input sequence. The right view changes the feature under discussion. You can take over both views at once.

Start in the root of this repository. The quickest example is a missed jump.

```sh
./capture --play 520
```

Watch the courier step off a platform. The jump button arrives four simulation ticks late. The left courier falls. The right one gets seven ticks of grace and makes it across. Try `./capture --play 521` to see an early button press instead.

Use the arrow keys or WASD to take over, Space to jump or fire, R to restart the replay and Escape to quit. Controls depend on the scene. In audio scenes hold Tab for the right mix and release it for the left. Start with low speaker volume.

## What you need

- A graphical desktop with a physical Vulkan GPU that supports Godot Forward+, Python 3.10 or newer and `vulkaninfo` from Vulkan Tools. Software devices are rejected.
- [Godot 4.8 stable](https://github.com/godotengine/godot/releases/tag/4.8-stable). On Linux x86-64 the launcher downloads and verifies the official binary once inside the ignored `.game-cache` folder. Set `GODOT` to your own official 4.8 stable executable to skip that download.
- [FFmpeg](https://ffmpeg.org/ffmpeg-filters.html#palettegen) with PNG and GIF support for recording. The outside-footage importer also uses FFprobe and the drawtext filter.
- A few gigabytes of free disk space for a complete run. Only one replay’s raw frames are kept at a time.

```sh
./capture --probe
./capture --check
```

The probe only lists Vulkan devices. The check validates wiki links, exercises both PNG and GIF substitutions in memory and steps the gameplay with the render loop and viewport updates disabled. It does not test GPU shaders, inspect pictures or encode media. If the probe sees only llvmpipe after a graphics driver update, restart normally and check it again before capturing.

## Make screenshots and GIFs

1. Try a small batch. This opens a game window for each replay. Leave it visible and keep the desktop unlocked.

   ```sh
   ./capture --only 14,520,521
   ```

2. Open `.captures/ready` in the repository. Look at the white sphere beside the red wall, the late jump and the early jump. Verify that the feature is easy to spot on a small screen. The launcher saves a setup log per ID in `.captures`.
3. Run the complete built-in set. The same command resumes after an interruption. Use `./capture --force --only 520` to redo one comparison.

   ```sh
   ./capture
   ```

The launcher leaves the checked-in wiki alone during capture. It rejects script errors, failed shader builds reported by the engine, blank views, negligible differences, missing frames, oversized files and motion examples that stay still. A difference can still be incidental. Check the result before sharing it.

**Review** the feature in the game area, the matched starting pose, legibility, and any explanatory counters. If the image changes only in the header, a number is misleading or a GIF hides a subtle detail, leave that ID out of the publication. Use the console output and individual logs to investigate. Only successful pairs with a matching source fingerprint are eligible.

## Share the reviewed results

Choose one path.

- **Local changes or a pull request** — Run `./capture --apply` to put the reviewed files under [comparisons](../comparisons), update every matching Markdown image and add the scene link. Inspect the diff and commit the changes normally.
- **Maintainer with the configured Gitea and GitHub remotes** — From a clean main branch run `./capture --publish` directly after reviewing the staged files. This applies, commits and pushes through Gitea, then checks that both remote main branches report the same commit. It requires the existing Gitea push mirror. The command stops on staged edits or diverged remotes.

Both commands accept `--only 14,520,521` for a selected batch. An ordinary capture run never publishes anything. If a push fails after a local commit, keep the commit and resolve the remote problem before pushing again.

## Find the right scene

Every reference appears in [cases.tsv](cases.tsv). The number next to a wiki illustration is its ID. Search by name or run `./capture --list --only 14,215,520`. The columns give the ID, scene, frame count, initial tick, name and what the example actually implements. A single frame means a PNG. Multiple frames mean a looping GIF. Zero means a separate source is needed.

| Scene | What to compare | Try |
| --- | --- | --- |
| [Workshop](room.gd) | Light, materials, reflections and focus | 14, 97, 467 |
| [Harbor](harbor.gd) | Water, grass, weather, camera and antialiasing | 186, 201, 218 |
| [Platformer](run.gd) | Jump timing, collisions, controls and impact | 348, 516, 520, 521 |
| [Character](rig.gd) | Bones, hand placement, scarf and eyes | 479, 492 |
| [Pixel level](pixels.gd) | Sprites, tiles, text and controls | 304, 308, 404 |
| [Stealth maze](maze.gd) | Routing, perception and locally simulated network delay | 371, 427, 431 |
| [Channel defense](swarm.gd) | Object reuse, collision checks and update counts | 335, 339, 347 |
| [Hillside](garden.gd) | Building kits, repeatable scenery and roads | 384, 474, 550 |
| [Ray tracer](trace.gd) | Analytic intersections and light sampling in a fragment shader | 53, 72, 88 |
| [Sound stage](sound.gd) | Listen to generated effects and watch stereo levels | 412, 566, 581 |

### What the recordings establish

The built-in set covers **378 entries** with **192 stills and 186 motion replays**. Those numbers describe what the launcher can request. A published **Game capture** has been recorded. An **Illustration** remains until a reviewed pair is available.

The small scenes isolate one concept. Some use Godot features, others implement a simplified technique. For example, the [ray shader](shaders/trace.gdshader) traces spheres and planes with one sampled indirect bounce. It cannot measure hardware ray tracing. The maze uses a local packet queue. The sound GIFs show samples going to the output meters and contain no audio. Frame counters and object counts describe this game only. The GIFs run at 12 frames per second, so use a native display or timing instrumentation for refresh rate and latency tests.

**205 entries need another source.** These include vendor-specific implementations, hardware tests, profiling and techniques the example game does not yet implement. A missing comparison keeps its illustration. A generic substitute cannot demonstrate DLSS, XeSS, a controller vibration or a display’s HDR range.

### Import matched footage

Use original files you can redistribute. Record the same build, level, camera, seed and input sequence twice. Change only the named setting. Match the first frame, dimensions, frame rate and duration. For internal work, capture the relevant in-game profiler or debug view. Keep the code, configuration and replay inputs beside the project when adding another implementation.

```sh
./capture --import-pair 215 off.mp4 on.mp4 --note "Own gameplay. Same route and camera. Include the actual game version, GPU and DLSS mode here."
```

Replace the example note with the real setup and credit. Use two 16∶9 stills for a static pair or two aligned clips up to ten seconds long for motion. The importer labels both sides, joins them and applies the same quality checks. It cannot determine what was running in the source game. Do not upload recordings containing private notifications or third-party content without permission.

## Change a replay

[main.gd](main.gd) reads the manifest, builds two isolated viewports, waits for startup and captures the combined framebuffer after a draw. Each panel is 576 × 324. The permanent 48-pixel title strip sits outside the comparison region. A 60-tick simulation advances five ticks per GIF frame. [base.gd](base.gd) builds the courier and shared geometry. Assets are generated in the project, with no separate model pack to fetch.

To add a technique, implement it in the corresponding scene’s build and tick methods. Keep inputs, random seeds, scene content and camera identical except where the compared feature itself changes them. Set the row’s scene, frame count, initial tick and method. Add a behavioral assertion in [tests.gd](tests.gd), run `./capture --check`, then make and review a pilot capture. More details are in the [contribution guide](../CONTRIBUTING.md).
