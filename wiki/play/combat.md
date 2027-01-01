[Home](../../README.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make hits, dodges and warnings feel fair

**Try this.** Watch a fight in slow motion. Mark the first warning, the moment of danger and the time left to dodge. Check them against the animation.

## On this page

**Try first** · [An attack gives too little warning](#item-532) — Telegraphing & Anticipation Cues

**If the problem persists** · [A hit lands outside the target](#item-533) — Hitboxes & Hurtboxes

**Go deeper** · [Tune the parry window](#item-535) — Parry & Stagger Window

[Telegraphing & Anticipation Cues](#item-532) · [Hitboxes & Hurtboxes](#item-533) · [I-Frames (Invincibility Frames)](#item-534) · [Parry & Stagger Window](#item-535) · [Camera Lock-On & Soft Targeting](#item-536) · [Stealth Vision Cones & Light Gems](#item-541)

<a name="item-532"></a>

## Telegraphing & Anticipation Cues

**In short** — Warn players about an upcoming action, like outlining the danger area before a gate drops.

[![Telegraphing & Anticipation Cues. A, left — The gate drops at tick 60 without a cue. B, right — A growing outline marks the danger area before the same strike.](../../comparisons/previews/532.png)](../../comparisons/532.gif)

<!-- capture 532 -->
**Gameplay** · [Watch the GIF](../../comparisons/532.gif)

| A · Gate strikes without warning | B · Warning before the strike |
| --- | --- |
| The gate drops at tick 60 without a cue. | A growing outline marks the danger area before the same strike. |

Compare the space around the courier while the countdown reaches zero. The warning starts 45 ticks before damage and gives the player time to move.

`./capture --play 532` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#telegraphing-and-anticipation-cues) · [↑ All options](#on-this-page)

<a name="item-533"></a>

## Hitboxes & Hurtboxes

**In short** — A hitbox marks the reach of an attack. The attack can deal damage where it overlaps a target’s vulnerable area, called a hurtbox.

[![Hitboxes & Hurtboxes. A, left — The first swing misses and the closer swing hits. B, right — The blade’s gold attack box overlaps the mint target box only on the second swing.](../../comparisons/previews/533.png)](../../comparisons/533.gif)

<!-- capture 533 -->
**Gameplay** · [Watch the GIF](../../comparisons/533.gif)

| A · Hidden attack boundaries | B · Hitbox and hurtbox visible |
| --- | --- |
| The first swing misses and the closer swing hits. | The blade’s gold attack box overlaps the mint target box only on the second swing. |

Compare the gap on the first extension with the red overlap on the second. The game tests the same two axis-aligned rectangles that it draws.

`./capture --play 533` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#hitboxes-and-hurtboxes) · [↑ All options](#on-this-page)

<a name="item-534"></a>

## I-Frames (Invincibility Frames)

**In short** — Give a character a brief period of protection, often after a hit, so the same hazard cannot immediately hurt them again.

[![I-Frames (Invincibility Frames). A, left — Four damage checks remove four hearts. B, right — One hit starts protection that blocks the next three checks.](../../comparisons/previews/534.png)](../../comparisons/534.gif)

<!-- capture 534 -->
**Gameplay** · [Watch the GIF](../../comparisons/534.gif)

| A · Damage on each contact | B · 30 ticks of protection |
| --- | --- |
| Four damage checks remove four hearts. | One hit starts protection that blocks the next three checks. |

Watch the hearts and shrinking ring as the courier crosses the red gate. The gate checks every five ticks and protection lasts half a second after a hit.

`./capture --play 534` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#i-frames-invincibility-frames) · [↑ All options](#on-this-page)

<a name="item-535"></a>

## Parry & Stagger Window

**In short** — A parry window is the brief time when a block can deflect a strike. A stagger window gives you time to act while the attacker recovers.

[![Parry & Stagger Window. A, left — The guard drops before the strike and one heart is lost. B, right — The raised shield catches the strike and the attacker staggers.](../../comparisons/previews/535.png)](../../comparisons/535.gif)

<!-- capture 535 -->
**Gameplay** · [Watch the GIF](../../comparisons/535.gif)

| A · Block too early | B · Block during the parry window |
| --- | --- |
| The guard drops before the strike and one heart is lost. | The raised shield catches the strike and the attacker staggers. |

Compare the block ticks against the gold window and watch the mint stagger interval after contact. This strike accepts a block up to eight ticks early and a successful parry staggers the attacker for 36 ticks.

`./capture --play 535` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#parry-and-stagger-window) · [↑ All options](#on-this-page)

<a name="item-536"></a>

## Camera Lock-On & Soft Targeting

**In short** — Camera lock-on keeps a chosen opponent in view. Soft targeting gently adjusts your aim toward a likely target.

[![Camera Lock-On & Soft Targeting. A, left — The first shot misses and the red opponent moves away from the sight. B, right — The shot angles toward red and then the camera turns to follow that opponent.](../../comparisons/previews/536.png)](../../comparisons/536.gif)

<!-- capture 536 -->
**Gameplay** · [Watch the GIF](../../comparisons/536.gif)

| A · Free shot and camera | B · Soft aim then camera lock |
| --- | --- |
| The first shot misses and the red opponent moves away from the sight. | The shot angles toward red and then the camera turns to follow that opponent. |

Watch the gold shot first and then follow the crates as the camera rotates. The first phase adjusts the launch angle and the second rotates a top-down view around the courier.

`./capture --play 536` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#camera-lock-on-and-soft-targeting) · [↑ All options](#on-this-page)

<a name="item-541"></a>

## Stealth Vision Cones & Light Gems

**In short** — A vision cone shows where a guard can see. A light gem is an indicator that shows how exposed the player is.

[![Stealth Vision Cones & Light Gems. A, left — The courier learns about the guard’s reach on detection. B, right — The cone and gem show where the courier becomes exposed.](../../comparisons/previews/541.png)](../../comparisons/541.gif)

<!-- capture 541 -->
**Gameplay** · [Watch the GIF](../../comparisons/541.gif)

| A · Hidden detection area | B · Show vision and exposure |
| --- | --- |
| The courier learns about the guard’s reach on detection. | The cone and gem show where the courier becomes exposed. |

Watch the first orange tile the courier enters beyond the end of the wall. The guard tests sight to tile centers and the gem shows exposure based on visibility and distance.

`./capture --play 541` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#stealth-vision-cones-and-light-gems) · [↑ All options](#on-this-page)

---

[← Make buttons and aiming feel right](input.md) · [Controls, game feel and accessibility](README.md) · [A–Z](../../INDEX.md) · [Show players what to do →](interface.md)
