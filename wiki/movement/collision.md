[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Stop objects going through walls

**Try this.** Send the fastest object at your thinnest wall. Test a gentle touch and a high speed hit. A line can fit through a gap that a body cannot.

## On this page

[Collider / collision proxy](#item-346) · [Broad phase and narrow phase](#item-347) · [Continuous collision detection (CCD)](#item-348) · [Raycast](#item-349) · [Shape cast / sweep](#item-350) · [Triggers / sensors](#item-351) · [Collision layers and masks](#item-352)

<a name="item-346"></a>

## Collider / collision proxy

**In short** — Gives a complex object a simpler physical shape, like using a capsule for a person.

![Collider / collision proxy GIF. Without on the left, with on the right.](../../comparisons/346.gif)

<!-- capture 346 -->
**Game capture** · [Replay 346](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the ball after release.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-347"></a>

## Broad phase and narrow phase

**In short** — First find pairs that might touch, then check those pairs carefully to determine actual contact.

![Broad phase and narrow phase GIF. Without on the left, with on the right.](../../comparisons/347.gif)

<!-- capture 347 -->
**Game capture** · [Replay 347](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-348"></a>

## Continuous collision detection (CCD)

**In short** — Checks the path between positions so a fast ball is less likely to pass through a thin wall.

![Continuous collision detection (CCD) GIF. Without on the left, with on the right.](../../comparisons/348.gif)

<!-- capture 348 -->
**Game capture** · [Replay 348](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

A fast ball crosses a thin barrier between two discrete positions.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-349"></a>

## Raycast

**In short** — Sends out an invisible line to ask what it hits first, useful for aiming and finding the floor.

![Raycast GIF. Without on the left, with on the right.](../../comparisons/349.gif)

<!-- capture 349 -->
**Game capture** · [Replay 349](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

A forward ray finds the closest enemy hull in the firing lane.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-350"></a>

## Shape cast / sweep

**In short** — Moves a whole test shape along a path to check clearance, like asking whether a character can fit through a doorway.

![Shape cast / sweep GIF. Without on the left, with on the right.](../../comparisons/350.gif)

<!-- capture 350 -->
**Game capture** · [Replay 350](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

A fast ball crosses a thin barrier between two discrete positions.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-351"></a>

## Triggers / sensors

**In short** — Detect entry and exit without physically blocking movement, useful for checkpoints and pickups.

![Triggers / sensors GIF. Without on the left, with on the right.](../../comparisons/351.gif)

<!-- capture 351 -->
**Game capture** · [Replay 351](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the red gate and remaining health.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-352"></a>

## Collision layers and masks

**In short** — Set which groups can interact, so a pickup can notice a player but ignore loose stones.

![Collision layers and masks GIF. Without on the left, with on the right.](../../comparisons/352.gif)

<!-- capture 352 -->
**Game capture** · [Replay 352](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the red gate and remaining health.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[← Keep movement consistent at different frame rates](timing.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Make objects fall, bounce and break →](physics.md)
