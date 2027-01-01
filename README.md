# Game Tech Guide

**What would you like to improve in your game?** Find the problem below, compare A and B, then try one change in your own scene. You can explore all 623 examples without installing anything.

[Browse all 623 names](INDEX.md) · [How to read the comparisons](READING.md) · [Play the examples](game/README.md) · [What runs for real](IMPLEMENTATIONS.md) · [Suggest a change](CONTRIBUTING.md)

**Start with a missed jump.** [A late press](wiki/play/input.md#item-520) can still count just after leaving a ledge. [An early press](wiki/play/input.md#item-521) can be saved until landing. Which one feels unfair in your game?

| Explore a section | What do you notice? | Try first |
| --- | --- | --- |
| [Light and shadow](wiki/lighting/README.md) | [Flat room](wiki/lighting/lamps.md) · [Floating objects](wiki/lighting/contact.md) · [Mirrors](wiki/lighting/mirrors.md) | [Directional Light](wiki/lighting/lamps.md#item-22) · Still |
| [Materials and textures](wiki/surfaces/README.md) | [Plastic look](wiki/surfaces/finish.md) · [Flat stone](wiki/surfaces/depth.md) · [Blurry roads](wiki/surfaces/coverage.md) | [Normal Maps](wiki/surfaces/depth.md#item-97) · Still |
| [Picture quality and camera](wiki/picture/README.md) | [Jagged edges](wiki/picture/jaggies.md) · [Ghost trails](wiki/picture/ghosting.md) · [Dark rooms](wiki/picture/brightness.md) | [MSAA](wiki/picture/jaggies.md#item-218) · Still |
| [Worlds, sky and water](wiki/world/README.md) | [Lost players](wiki/world/layout.md) · [Weather](wiki/world/weather.md) · [Water](wiki/world/water.md) | [Moonlight](wiki/world/sky.md#item-179) · Still |
| [Voxel games](wiki/voxel/README.md) | [Slow edits](wiki/voxel/updates.md) · [Flat blocks](wiki/voxel/lighting.md) · [Gaps in terrain](wiki/voxel/surfaces.md) | [Binary greedy meshing](wiki/voxel/meshing.md#item-585) · Measured |
| [2D, art direction and effects](wiki/art/README.md) | [Art style](wiki/art/style.md) · [Pixel art](wiki/art/pixel.md) · [Weak hits](wiki/art/impact.md) | [Comic Ink & Crosshatching](wiki/art/style.md#item-475) · Still |
| [Movement, animation and physics](wiki/movement/README.md) | [Sliding feet](wiki/movement/feet.md) · [Missed collisions](wiki/movement/collision.md) · [Choppy motion](wiki/movement/timing.md) | [IK (Inverse Kinematics)](wiki/movement/feet.md#item-479) · Motion |
| [Controls, game feel and accessibility](wiki/play/README.md) | [Missed jumps](wiki/play/input.md) · [Combat](wiki/play/combat.md) · [Accessibility](wiki/play/access.md) | [Coyote Time](wiki/play/input.md#item-520) · Motion |
| [Enemies and online play](wiki/logic/README.md) | [Stuck enemies](wiki/logic/routes.md) · [Decisions](wiki/logic/decisions.md) · [Lag](wiki/logic/lag.md) | [A* pathfinding](wiki/logic/routes.md#item-371) · Motion |
| [Audio and music](wiki/sound/README.md) | [Direction](wiki/sound/position.md) · [Dialogue](wiki/sound/mix.md) · [Footsteps](wiki/sound/life.md) | [Sidechain Ducking](wiki/sound/mix.md#item-581) · Listen |
| [Performance and loading](wiki/speed/README.md) | [Stutter](wiki/speed/measure.md) · [Load times](wiki/speed/loading.md) · [Forests](wiki/speed/distance.md) | [Draw Call Batching](wiki/speed/rendering.md#item-228) · Measured |

**A is on the left. B is on the right.** Each caption tells you what changed. Select a motion preview to watch its GIF. Listening examples have separate audio links. Measured examples report work in that scene. The [5 teaching models](IMPLEMENTATIONS.md#remaining-teaching-models) explain what a particular device or engine would do and why a full test is still missing.

## Which object is closer?

The teal plank is in front of the ball. Can you spot which picture gets this wrong? A [depth buffer](wiki/speed/drawing.md#item-243) helps the game decide what to hide.

![Depth buffer / Z-buffer. A, left — The orange sphere appears through the nearer plank. B, right — The plank hides the middle of the sphere.](comparisons/243.png)

<!-- capture 243 -->
**Gameplay**

| A · Depth test off | B · Depth test on |
| --- | --- |
| The orange sphere appears through the nearer plank. | The plank hides the middle of the sphere. |

Which object belongs in front? Look at the edge of the teal plank. The sphere draws last on both sides so its depth test determines which pixels remain visible.

`./capture --play 243` · [How to replay](game/README.md#play-a-comparison) · [Scene code](game/optics.gd)
<!-- /capture -->

## Three quick experiments

- **Jump a little late.** [Watch the gold mark at the ledge](wiki/play/input.md#item-520) and see where the courier lands.
- **Look along a road.** [Read the painted 17](wiki/surfaces/coverage.md#item-259) from the same shallow angle with two filtering settings.
- **Listen for “Watch the gate!”** [Compare the warning over the surf](wiki/sound/mix.md#item-581) and notice when the background returns.

## How much does it cost to break a bridge?

[Explore 40 voxel comparisons](wiki/voxel/README.md) or [run the valley benchmark](game/README.md#voxel-benchmark). Follow the camera through a forest, a mine and a village. Check the time for an ordinary frame and for one that rebuilds the bridge.

## About the wiki

**11 sections · 77 guides · 623 comparisons.** Each example comes from [Beacon Run](game/README.md), a small Godot game included here. [Run a replay or make your own captures](game/README.md#play-a-comparison).

The [WorkflowShelf game vocabulary](https://workflowshelf.com/vocab/?domain=games) inspired 236 entries. The guide also covers 147 related entries from its other sections and 240 additional topics. Some names describe different ways to create the same effect. [Sources and scope](READING.md#sources-and-scope) explain how to compare them.
