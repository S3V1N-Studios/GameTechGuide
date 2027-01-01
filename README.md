# Game Tech Guide

**What would you like to improve in your game?** Pick a problem, compare the pictures, then try one change in your own scene. You can start without knowing the name of the technique.

[Browse all 583 names](INDEX.md) · [How to read the comparisons](READING.md) · [Play the examples](game/README.md) · [Suggest a change](CONTRIBUTING.md)

| Explore a section | Jump straight to a problem or goal |
| --- | --- |
| [Light and shadow](wiki/lighting/README.md) | [Flat room](wiki/lighting/lamps.md) · [Floating objects](wiki/lighting/contact.md) · [Mirrors](wiki/lighting/mirrors.md) |
| [Materials and textures](wiki/surfaces/README.md) | [Plastic look](wiki/surfaces/finish.md) · [Flat stone](wiki/surfaces/depth.md) · [Blurry roads](wiki/surfaces/coverage.md) |
| [Picture quality and camera](wiki/picture/README.md) | [Jagged edges](wiki/picture/jaggies.md) · [Ghost trails](wiki/picture/ghosting.md) · [Dark rooms](wiki/picture/brightness.md) |
| [Worlds, sky and water](wiki/world/README.md) | [Lost players](wiki/world/layout.md) · [Weather](wiki/world/weather.md) · [Water](wiki/world/water.md) |
| [2D, art direction and effects](wiki/art/README.md) | [Art style](wiki/art/style.md) · [Pixel art](wiki/art/pixel.md) · [Weak hits](wiki/art/impact.md) |
| [Movement, animation and physics](wiki/movement/README.md) | [Sliding feet](wiki/movement/feet.md) · [Missed collisions](wiki/movement/collision.md) · [Choppy motion](wiki/movement/timing.md) |
| [Controls, game feel and accessibility](wiki/play/README.md) | [Missed jumps](wiki/play/input.md) · [Combat](wiki/play/combat.md) · [Accessibility](wiki/play/access.md) |
| [Enemies and online play](wiki/logic/README.md) | [Stuck enemies](wiki/logic/routes.md) · [Decisions](wiki/logic/decisions.md) · [Lag](wiki/logic/lag.md) |
| [Audio and music](wiki/sound/README.md) | [Direction](wiki/sound/position.md) · [Dialogue](wiki/sound/mix.md) · [Footsteps](wiki/sound/life.md) |
| [Performance and loading](wiki/speed/README.md) | [Stutter](wiki/speed/measure.md) · [Load times](wiki/speed/loading.md) · [Forests](wiki/speed/distance.md) |

## What a comparison looks like

**Why does a white ball beside a red wall look pink?** Light bounces off the wall and carries a little of its color onto the ball. This is called [color bleeding](wiki/lighting/bounce.md#item-14).

![Color Bleeding screenshot. Without on the left, with on the right.](comparisons/014.png)

<!-- capture 014 -->
**Game capture** · [Replay 14](game/README.md#play-a-comparison) · [Scene code](game/room.gd)

Watch the white sphere beside the red wall as Godot SDFGI adds reflected light.
<!-- /capture -->

Try it with a red wall and a white ball. Change the wall to blue. Watch the side of the ball closest to the wall.

## Three quick experiments

- [Jump just after leaving a ledge](wiki/play/input.md#item-520). A short grace period can turn a frustrating miss into a jump that feels fair.
- [Look along a road](wiki/surfaces/coverage.md#item-259). A texture filter can keep distant markings sharp.
- [Listen for dialogue during an explosion](wiki/sound/mix.md#item-581). Let the music dip while someone speaks.

## About the wiki

**10 sections · 70 guides · 583 comparisons.** Look for **Game capture** under a recorded example. Pictures marked **Illustration** explain the idea while a matching recording is pending. [Play the comparison game](game/README.md) to try the built-in replays, inspect the source or make screenshots and GIFs.

The [WorkflowShelf game vocabulary](https://workflowshelf.com/vocab/?domain=games) supplied 236 entry names. The guide also covers 147 related entries from its other sections and 200 additional topics. Some names describe different ways to create the same effect. [Sources and scope](READING.md#sources-and-scope) explain how to compare them.
