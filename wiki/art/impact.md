[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make hits feel powerful

**Try this.** Hit a practice target with the sound off. Add a short pause, then an impact cue. Make sure a player can still tell when the next action starts.

## On this page

**Try first** · [A hit feels weak](#item-516) — Hit Stop

**If the problem persists** · [The wind-up is hard to read](#item-528) — Anticipation

**Go deeper** · [Give movement a stepped rhythm](#item-470) — Stepped Animation (On Twos)

[Hit Stop](#item-516) · [Impact Effects](#item-514) · [Juice](#item-523) · [Haptics / Rumble](#item-524) · [Squash & Stretch](#item-527) · [Impact Frames](#item-471) · [Stepped Animation (On Twos)](#item-470) · [Anticipation](#item-528) · [Follow-Through](#item-529)

<a name="item-516"></a>

## Hit Stop

**In short** — Pauses the action for a split second on contact so a hit feels heavier.

[![Hit Stop. A, left — The crate flies away as soon as the glove reaches it. B, right — The glove and crate hold their contact pose while the clock runs.](../../comparisons/previews/516.png)](../../comparisons/516.gif)

<!-- capture 516 -->
**Gameplay** · [Watch the GIF](../../comparisons/516.gif)

| A · Motion continues | B · 12 ticks of hit stop |
| --- | --- |
| The crate flies away as soon as the glove reaches it. | The glove and crate hold their contact pose while the clock runs. |

Follow the lower clock across the bracket, then compare the same contact at one-third speed. The pause adds 12 simulation ticks, or 200 ms, to the action.

`./capture --play 516` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Impact Effects](../../wiki/art/impact.md#item-514) — Match a collision to a visible reaction, like sparks on metal and splinters on wood.
- [Screen Shake](../../wiki/picture/motion.md#item-517) — Briefly moves the view to make an impact, like a punch, feel stronger. Players may need a way to reduce the shake.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#hit-stop) · [↑ All options](#on-this-page)

<a name="item-514"></a>

## Impact Effects

**In short** — Match a collision to a visible reaction, like sparks on metal and splinters on wood.

[![Impact Effects. A, left — Both surfaces give off the same dust. B, right — Wood sheds chips and metal throws sparks.](../../comparisons/previews/514.png)](../../comparisons/514.gif)

<!-- capture 514 -->
**Gameplay** · [Watch the GIF](../../comparisons/514.gif)

| A · Matching dust puffs | B · Material-specific impacts |
| --- | --- |
| Both surfaces give off the same dust. | Wood sheds chips and metal throws sparks. |

Compare the two hits above the wood and metal labels. The surface selects which effect to spawn at the same instant of impact.

`./capture --play 514` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#impact-effects) · [↑ All options](#on-this-page)

<a name="item-523"></a>

## Juice

**In short** — Adds small reactions that make an action feel satisfying, like a burst of sparks and a bounce when you collect a ring.

[![Juice. A, left — The ring disappears and the counter rises by one. B, right — The same point comes with a brief pause, sparks and a bounce.](../../comparisons/previews/523.png)](../../comparisons/523.gif)

<!-- capture 523 -->
**Gameplay** · [Watch the GIF](../../comparisons/523.gif)

| A · Simple pickup | B · Pause, spark and bounce |
| --- | --- |
| The ring disappears and the counter rises by one. | The same point comes with a brief pause, sparks and a bounce. |

Watch the courier at collection and check that each counter ends on one. This combines a short hit stop like example 516 with particles like example 501 and a small bounce.

`./capture --play 523` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Hit Stop](../../wiki/art/impact.md#item-516) — Pauses the action for a split second on contact so a hit feels heavier.
- [Haptics / Rumble](../../wiki/art/impact.md#item-524) — Let players feel a game event through the controller, such as a pulse when a heavy object lands.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#juice) · [↑ All options](#on-this-page)

<a name="item-524"></a>

## Haptics / Rumble

**In short** — Let players feel a game event through the controller, such as a pulse when a heavy object lands.

[![Haptics / Rumble. A, left — Both motor commands stay at zero when the weight lands. B, right — The motors get a firm pulse, a pause and a lighter pulse.](../../comparisons/previews/524.png)](../../comparisons/524.gif)

<!-- capture 524 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/524.gif)

| A · No rumble | B · Two rumble pulses |
| --- | --- |
| Both motor commands stay at zero when the weight lands. | The motors get a firm pulse, a pause and a lighter pulse. |

Watch both lines jump at impact, then rise half as high on the second pulse. The chart reads back Godot’s motor commands. A recording cannot show how a controller feels. In local play, press Up to enable a rumble pad, Space to drop and Down to stop.

`./capture --play 524` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)

[Try the controller](../../game/README.md#try-controller-rumble) · [Virtual controller check](../../game/native/rumble/check.cpp)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#haptics-rumble) · [↑ All options](#on-this-page)

<a name="item-527"></a>

## Squash & Stretch

**In short** — Briefly changes a character’s proportions to show force, like stretching during a jump and flattening on landing.

[![Squash & Stretch. A, left — The body keeps its proportions throughout the jump. B, right — The courier stretches in flight and flattens on landing before recovering.](../../comparisons/previews/527.png)](../../comparisons/527.gif)

<!-- capture 527 -->
**Gameplay** · [Watch the GIF](../../comparisons/527.gif)

| A · Rigid landing | B · Stretch and compress |
| --- | --- |
| The body keeps its proportions throughout the jump. | The courier stretches in flight and flattens on landing before recovering. |

Use the line under the boots to compare the held landing poses. The visual scale changes around the feet while the jump follows the same path.

`./capture --play 527` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#squash-and-stretch) · [↑ All options](#on-this-page)

<a name="item-471"></a>

## Impact Frames

**In short** — A specially drawn pose at the instant of contact can make a blow look stronger.

[![Impact Frames. A, left — The glove meets the crate in the normal pose. B, right — The limbs snap into a stronger pose and a starburst marks contact.](../../comparisons/previews/471.png)](../../comparisons/471.gif)

<!-- capture 471 -->
**Gameplay** · [Watch the GIF](../../comparisons/471.gif)

| A · Ordinary contact pose | B · Drawn impact accent |
| --- | --- |
| The glove meets the crate in the normal pose. | The limbs snap into a stronger pose and a starburst marks contact. |

Compare the same paused tick before the crate spins away. The replay holds a single impact drawing for inspection, while sakuga can span a whole sequence.

`./capture --play 471` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Stepped Animation (On Twos)](../../wiki/art/impact.md#item-470) — Holding each pose across two displayed frames gives motion a deliberate stepped rhythm.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#anime-sakuga-and-impact-frames) · [↑ All options](#on-this-page)

<a name="item-470"></a>

## Stepped Animation (On Twos)

**In short** — Holding each pose across two displayed frames gives motion a deliberate stepped rhythm.

[![Stepped Animation (On Twos). A, left — The striped boot takes a new pose on each displayed frame. B, right — The same pose number and boot angle repeat in pairs.](../../comparisons/previews/470.png)](../../comparisons/470.gif)

<!-- capture 470 -->
**Gameplay** · [Watch the GIF](../../comparisons/470.gif)

| A · New pose every frame | B · Hold each pose for two frames |
| --- | --- |
| The striped boot takes a new pose on each displayed frame. | The same pose number and boot angle repeat in pairs. |

Watch the nearest boot as the frame number advances and the fence slides past. At 12 displayed frames per second, the replay samples every five game ticks and holds each stepped pose for ten ticks.

`./capture --play 470` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

**Related choices**

- [Impact Frames](../../wiki/art/impact.md#item-471) — A specially drawn pose at the instant of contact can make a blow look stronger.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#stepped-animation-on-2s-and-halftone) · [↑ All options](#on-this-page)

<a name="item-528"></a>

## Anticipation

**In short** — Shows a preparatory motion, like bending the knees before a jump.

[![Anticipation. A, left — The courier stays upright until launch. B, right — The knees bend and hold briefly before the same launch.](../../comparisons/previews/528.png)](../../comparisons/528.gif)

<!-- capture 528 -->
**Gameplay** · [Watch the GIF](../../comparisons/528.gif)

| A · Straight into the jump | B · Bend before takeoff |
| --- | --- |
| The courier stays upright until launch. | The knees bend and hold briefly before the same launch. |

Compare the helmet height before tick 40 and at the top of the jump. The crouch anticipates a scheduled takeoff, so both jumps start on the same tick.

`./capture --play 528` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#anticipation) · [↑ All options](#on-this-page)

<a name="item-529"></a>

## Follow-Through

**In short** — Keeps parts moving after the main action ends, like a scarf swinging forward when a runner stops.

[![Follow-Through. A, left — The scarf holds its angle when the courier stops. B, right — The striped tip swings forward, comes back and settles.](../../comparisons/previews/529.png)](../../comparisons/529.gif)

<!-- capture 529 -->
**Gameplay** · [Watch the GIF](../../comparisons/529.gif)

| A · Scarf stops with the body | B · Scarf swings and settles |
| --- | --- |
| The scarf holds its angle when the courier stops. | The striped tip swings forward, comes back and settles. |

Watch the scarf tip after the boots stop and through the final second of stillness. A damped swing approximates the loose cloth after a sudden stop.

`./capture --play 529` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#follow-through) · [↑ All options](#on-this-page)

---

[← Make sparks, smoke and trails](effects.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md)
