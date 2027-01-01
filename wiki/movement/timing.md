[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep movement consistent at different frame rates

**Try this.** Repeat the same jump at two frame rates. Compare landing position, travel time and how smoothly the character moves between updates.

## On this page

**Try first** · [Physics changes with frame rate](#item-343) — Fixed timestep

**If the problem persists** · [Motion judders between updates](#item-344) — Physics interpolation

**Go deeper** · [Divide a long physics step](#item-345) — Substepping

[Fixed timestep](#item-343) · [Physics interpolation](#item-344) · [Substepping](#item-345) · [Acceleration and braking curves](#item-358) · [Easing Curves](#item-526) · [Kinematic character controller](#item-353)

<a name="item-343"></a>

## Fixed timestep

**In short** — Each physics update advances the game by the same amount of time. This makes motion and bounces more consistent when the time between displayed frames varies.

[![Fixed timestep. A, left — The ball takes a long step and a short step. B, right — The ball takes two equal steps.](../../comparisons/previews/343.png)](../../comparisons/343.gif)

<!-- capture 343 -->
**Gameplay** · [Watch the GIF](../../comparisons/343.gif)

| A · Uneven steps | B · Equal steps |
| --- | --- |
| The ball takes a long step and a short step. | The ball takes two equal steps. |

Compare the ball heights after the bounce when both clocks show 120 ticks. This replay advances in pairs of 17 and 3 ticks or 10 and 10 ticks to expose integration error over equal time.

`./capture --play 343` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

**Related choices**

- [Physics interpolation](../../wiki/movement/timing.md#item-344) — Draws between two known simulation positions to smooth motion when physics and the screen update at different rates.
- [Substepping](../../wiki/movement/timing.md#item-345) — Splits one physics update into smaller steps so a fast ball gets more chances to hit a thin wall before passing through it.

[↑ All options](#on-this-page)

<a name="item-344"></a>

## Physics interpolation

**In short** — Draws between two known simulation positions to smooth motion when physics and the screen update at different rates.

[![Physics interpolation. A, left — The gold ball jumps from ring to ring. B, right — The ball moves toward the newest ring.](../../comparisons/previews/344.png)](../../comparisons/344.gif)

<!-- capture 344 -->
**Gameplay** · [Watch the GIF](../../comparisons/344.gif)

| A · Hold the latest sample | B · Blend between samples |
| --- | --- |
| The gold ball jumps from ring to ring. | The ball moves toward the newest ring. |

Watch the mint ring jump ahead while the gold ball is still catching up. Playback slows the updates to show the one-step delay introduced by drawing between known positions.

`./capture --play 344` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-345"></a>

## Substepping

**In short** — Splits one physics update into smaller steps so a fast ball gets more chances to hit a thin wall before passing through it.

[![Substepping. A, left — The ball skips across the wall between tests. B, right — A smaller step lands against the wall.](../../comparisons/previews/345.png)](../../comparisons/345.gif)

<!-- capture 345 -->
**Gameplay** · [Watch the GIF](../../comparisons/345.gif)

| A · One large step | B · Ten smaller steps |
| --- | --- |
| The ball skips across the wall between tests. | A smaller step lands against the wall. |

Count the test rings leading to the pause at first contact. Shorter steps add more overlap tests and can still miss a very thin obstacle.

`./capture --play 345` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-358"></a>

## Acceleration and braking curves

**In short** — Control how quickly movement starts, reaches full speed and stops, changing whether a character feels nimble or heavy.

[![Acceleration and braking curves. A, left — The courier reverses at the input mark. B, right — The courier travels farther before turning.](../../comparisons/previews/358.png)](../../comparisons/358.gif)

<!-- capture 358 -->
**Gameplay** · [Watch the GIF](../../comparisons/358.gif)

| A · Instant reversal | B · Brake before turning |
| --- | --- |
| The courier reverses at the input mark. | The courier travels farther before turning. |

Watch the speed bar after the stick flips and compare the gold turn mark to the shared mint input mark. Limiting the change in speed each tick adds stopping distance.

`./capture --play 358` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-526"></a>

## Easing Curves

**In short** — Control how speed changes during a move, so an object can start gently, speed up and ease to a stop.

[![Easing Curves. A, left — The marker travels evenly until it stops. B, right — The marker starts slowly and slows again near the finish.](../../comparisons/previews/526.png)](../../comparisons/526.gif)

<!-- capture 526 -->
**Gameplay** · [Watch the GIF](../../comparisons/526.gif)

| A · Constant speed | B · Ease in and out |
| --- | --- |
| The marker travels evenly until it stops. | The marker starts slowly and slows again near the finish. |

Compare the gaps between the dots near the finish ring. Both trips take 120 ticks and leave a dot every 10 ticks.

`./capture --play 526` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#easing-curves) · [↑ All options](#on-this-page)

<a name="item-353"></a>

## Kinematic character controller

**In short** — Moves a player by game rules while handling walls, stairs and slopes without letting every small bump knock them around.

[![Kinematic character controller. A, left — The courier stops at the small ledge. B, right — The courier climbs the ledge and slides down the far wall.](../../comparisons/previews/353.png)](../../comparisons/353.gif)

<!-- capture 353 -->
**Gameplay** · [Watch the GIF](../../comparisons/353.gif)

| A · Blocked by a step | B · Step up and slide |
| --- | --- |
| The courier stops at the small ledge. | The courier climbs the ledge and slides down the far wall. |

Watch the boots at the first step and the descent beside the wall. The controller accepts rises up to 28 pixels and removes horizontal movement at the wall while gravity keeps acting.

`./capture --play 353` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Stop objects going through walls →](collision.md)
