[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep movement consistent at different frame rates

**Try this.** Repeat the same jump at two frame rates. Compare landing position, travel time and how smoothly the character moves between updates.

## On this page

[Fixed timestep](#item-343) · [Physics interpolation](#item-344) · [Substepping](#item-345) · [Acceleration and braking curves](#item-358) · [Easing Curves](#item-526) · [Kinematic character controller](#item-353)

<a name="item-343"></a>

## Fixed timestep

**In short** — Moves the simulation forward in equal time steps so a faster monitor doesn’t change how often physics runs per game second.

![Fixed timestep GIF. Without on the left, with on the right.](../../comparisons/343.gif)

<!-- capture 343 -->
**Game capture** · [Replay 343](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the bouncing ball between simulation steps.
<!-- /capture -->

Compare [Physics interpolation](../../wiki/movement/timing.md#item-344) · [Substepping](../../wiki/movement/timing.md#item-345) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-344"></a>

## Physics interpolation

**In short** — Draws between two known simulation positions to smooth motion when physics and the screen update at different rates.

![Physics interpolation GIF. Without on the left, with on the right.](../../comparisons/344.gif)

<!-- capture 344 -->
**Game capture** · [Replay 344](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the bouncing ball between simulation steps.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-345"></a>

## Substepping

**In short** — Divides a physics update into smaller steps to help fast objects, joints and stacks behave better.

![Substepping GIF. Without on the left, with on the right.](../../comparisons/345.gif)

<!-- capture 345 -->
**Game capture** · [Replay 345](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

A fast ball crosses a thin barrier between two discrete positions.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-358"></a>

## Acceleration and braking curves

**In short** — Control how quickly movement starts, reaches full speed and stops, changing whether a character feels nimble or heavy.

![Acceleration and braking curves GIF. Without on the left, with on the right.](../../comparisons/358.gif)

<!-- capture 358 -->
**Game capture** · [Replay 358](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the courier brake and reverse.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-526"></a>

## Easing Curves

**In short** — Shape how motion starts and stops, like a menu sliding quickly and then gently settling.

![Easing Curves GIF. Without on the left, with on the right.](../../comparisons/526.gif)

<!-- capture 526 -->
**Game capture** · [Replay 526](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the courier brake and reverse.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#easing-curves) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-353"></a>

## Kinematic character controller

**In short** — Moves a player by game rules while handling walls, stairs and slopes without letting every small bump knock them around.

![Kinematic character controller GIF. Without on the left, with on the right.](../../comparisons/353.gif)

<!-- capture 353 -->
**Game capture** · [Replay 353](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

The motion controller handles the platform, gravity and jump input.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Stop objects going through walls →](collision.md)
