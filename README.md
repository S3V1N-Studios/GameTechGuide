# Game Tech Guide

Compare two versions of the same scene. See what changed, learn the name of the technique, then try it in your own game. **Browse all 679 comparisons without installing anything.**

[**Find a problem**](INDEX.md#find-a-problem) · [Browse A–Z](INDEX.md#letters) · [Play in Godot](game/README.md) · [How to read a comparison](READING.md)

## Which picture gets the depth wrong?

The teal plank is closer to the camera. Cover the labels and follow its edge past the orange ball.

![Depth buffer / Z-buffer. A, left — The orange sphere appears through the nearer plank. B, right — The plank hides the middle of the sphere.](comparisons/243.png)

<!-- capture 243 -->
**Gameplay**

| A · Depth test off | B · Depth test on |
| --- | --- |
| The orange sphere appears through the nearer plank. | The plank hides the middle of the sphere. |

Which object belongs in front? Look at the edge of the teal plank. The sphere draws last on both sides so its depth test determines which pixels remain visible.

`./capture --play 243` · [How to replay](game/README.md#play-a-comparison) · [Scene code](game/optics.gd)
<!-- /capture -->

[See how the depth buffer works](wiki/speed/drawing.md#item-243) or try a different problem below.

## What would you like to improve?

| Explore | Try one change |
| --- | --- |
| [Controls](wiki/play/README.md) | Save a late jump with [coyote time](wiki/play/input.md#item-520). |
| [Audio](wiki/sound/README.md) | Hear a warning over the surf with [sidechain ducking](wiki/sound/mix.md#item-581). |
| [Materials](wiki/surfaces/README.md) | Sharpen distant road markings with [anisotropic filtering](wiki/surfaces/coverage.md#item-259). |
| [Lighting](wiki/lighting/README.md) | Cast shadows across a dock with [directional light](wiki/lighting/lamps.md#item-22). |
| [Camera](wiki/picture/README.md) | Smooth jagged edges with [MSAA](wiki/picture/jaggies.md#item-218). |
| [Worlds](wiki/world/README.md) | Make a night scene readable with [moonlight](wiki/world/sky.md#item-179). |
| [Art style](wiki/art/README.md) | Define shapes with [ink and hatching](wiki/art/style.md#item-475). |
| [Animation](wiki/movement/README.md) | Plant feet on uneven ground with [inverse kinematics](wiki/movement/feet.md#item-479). |
| [Enemies](wiki/logic/README.md) | Route a character around a wall with [A* pathfinding](wiki/logic/routes.md#item-371). |
| [Speed](wiki/speed/README.md) | Draw the same fence in fewer calls with [batching](wiki/speed/rendering.md#item-228). |
| [First-person voxel audio](wiki/acoustics/README.md) | Hear water through a wall when you [open a tunnel](wiki/acoustics/paths.md#item-625). |
| [Voxels](wiki/voxel/README.md) | Merge block faces with [binary greedy meshing](wiki/voxel/meshing.md#item-585). |

Open a still to inspect the details. Select a motion preview to watch its silent loop. Listening examples have separate **Hear A** and **Hear B** links. [See what runs in each scene](IMPLEMENTATIONS.md), including the [five teaching models](IMPLEMENTATIONS.md#remaining-teaching-models).

## Try a replay locally

[Beacon Run](game/README.md) is the small Godot game behind the examples. Search from the repository root with Python 3.10 or newer on Linux. You can do this without Godot or a GPU.

```sh
./capture --find "coyote time"
```

The result points to **520**. To play it, check the [Godot and Vulkan requirements](game/README.md#what-you-need) first. The launcher can download Godot on Linux x86-64.

```sh
./capture --play 520
```

Watch for the gold mark just past the ledge. Press **R** to replay or use the arrow keys and **Space** to take control. Then [compare an early jump](wiki/play/input.md#item-521).

## How much does it cost to break a bridge?

[Listen to 56 first-person audio comparisons](wiki/acoustics/README.md) or [watch the 40-second tour](comparisons/measurements/acoustics/route.mp4). Break through a tunnel wall, dive into a lake and hear a timber bridge come apart. The video includes both soundtracks.

[Explore 40 voxel comparisons](wiki/voxel/README.md) or [run the valley benchmark](game/README.md#voxel-benchmark). Follow the camera through a forest, a mine and a village. Compare the time for an ordinary frame with one that rebuilds the bridge.

## Contributing and credits

[Report a confusing example or propose a change](CONTRIBUTING.md). Include the example number and the moment that was hard to see or hear.

The [WorkflowShelf game vocabulary](https://workflowshelf.com/vocab/?domain=games) inspired 236 entries. Another 147 draw on its other sections, and 296 cover additional topics. [Sources and scope](READING.md#sources-and-scope) explain how the 84 guides fit together.

[S3V1N Studios](https://github.com/S3V1N-Studios) · [12 sections](#what-would-you-like-to-improve) · [679 comparisons](INDEX.md)
