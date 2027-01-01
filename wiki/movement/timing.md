[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep movement consistent at different frame rates

**Try this.** Repeat the same jump at two frame rates. Compare landing position, travel time and how smoothly the character moves between updates.

## On this page

[Fixed timestep](#item-343) · [Physics interpolation](#item-344) · [Substepping](#item-345) · [Acceleration and braking curves](#item-358) · [Easing Curves](#item-526) · [Kinematic character controller](#item-353)

<a name="item-343"></a>

## Fixed timestep

**In short** — Moves the simulation forward in equal time steps so a faster monitor doesn’t change how often physics runs per game second.

![Fixed timestep. Without — Physics follows uneven frames. With — Equal simulation steps.](../../comparisons/343.png)

<!-- capture 343 -->
*Illustration* · [Play example 343](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Physics interpolation](../../wiki/movement/timing.md#item-344) · [Substepping](../../wiki/movement/timing.md#item-345) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-344"></a>

## Physics interpolation

**In short** — Draws between two known simulation positions to smooth motion when physics and the screen update at different rates.

![Physics interpolation. Without — Only known positions. With — Draw in-between positions too.](../../comparisons/344.png)

<!-- capture 344 -->
*Illustration* · [Play example 344](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-345"></a>

## Substepping

**In short** — Divides a physics update into smaller steps to help fast objects, joints and stacks behave better.

![Substepping. Without — Large jumps in one update. With — Smaller steps along the path.](../../comparisons/345.png)

<!-- capture 345 -->
*Illustration* · [Play example 345](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-358"></a>

## Acceleration and braking curves

**In short** — Control how quickly movement starts, reaches full speed and stops, changing whether a character feels nimble or heavy.

![Acceleration and braking curves. Without — Equal spacing at every step. With — Ease in and brake near the end.](../../comparisons/358.png)

<!-- capture 358 -->
*Illustration* · [Play example 358](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-526"></a>

## Easing Curves

**In short** — Shape how motion starts and stops, like a menu sliding quickly and then gently settling.

![Easing Curves. Without — Equal movement each step. With — Slow start and gentle stop.](../../comparisons/526.png)

<!-- capture 526 -->
*Illustration* · [Play example 526](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#easing-curves) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-353"></a>

## Kinematic character controller

**In short** — Moves a player by game rules while handling walls, stairs and slopes without letting every small bump knock them around.

![Kinematic character controller. Without — Fall short of a step. With — Controller handles the ledge.](../../comparisons/353.png)

<!-- capture 353 -->
*Illustration* · [Play example 353](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Stop objects going through walls →](collision.md)
