[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Stop objects going through walls

**Try this.** Send the fastest object at your thinnest wall. Test a gentle touch and a high speed hit. A line can fit through a gap that a body cannot.

## On this page

[Collider / collision proxy](#item-346) · [Broad phase and narrow phase](#item-347) · [Continuous collision detection (CCD)](#item-348) · [Raycast](#item-349) · [Shape cast / sweep](#item-350) · [Triggers / sensors](#item-351) · [Collision layers and masks](#item-352)

<a name="item-346"></a>

## Collider / collision proxy

**In short** — Gives a complex object a simpler physical shape, like using a capsule for a person.

![Collider / collision proxy. Without — Detailed mesh to test. With — One simple capsule.](../../comparisons/346.png)

<!-- capture 346 -->
*Illustration* · [Play example 346](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-347"></a>

## Broad phase and narrow phase

**In short** — First find pairs that might touch, then check those pairs carefully to determine actual contact.

![Broad phase and narrow phase. Without — Check all possible pairs. With — Group candidates before testing.](../../comparisons/347.png)

<!-- capture 347 -->
*Illustration* · [Play example 347](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-348"></a>

## Continuous collision detection (CCD)

**In short** — Checks the path between positions so a fast ball is less likely to pass through a thin wall.

![Continuous collision detection (CCD). Without — Ball jumps through the wall. With — Test the whole path.](../../comparisons/348.png)

<!-- capture 348 -->
*Illustration* · [Play example 348](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-349"></a>

## Raycast

**In short** — Sends out an invisible line to ask what it hits first, useful for aiming and finding the floor.

![Raycast. Without — No test along the aim line. With — A thin line finds the wall.](../../comparisons/349.png)

<!-- capture 349 -->
*Illustration* · [Play example 349](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-350"></a>

## Shape cast / sweep

**In short** — Moves a whole test shape along a path to check clearance, like asking whether a character can fit through a doorway.

![Shape cast / sweep. Without — A line tests only the center. With — Test the space a body needs.](../../comparisons/350.png)

<!-- capture 350 -->
*Illustration* · [Play example 350](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-351"></a>

## Triggers / sensors

**In short** — Detect entry and exit without physically blocking movement, useful for checkpoints and pickups.

![Triggers / sensors. Without — Walking by has no effect. With — Crossing the region activates it.](../../comparisons/351.png)

<!-- capture 351 -->
*Illustration* · [Play example 351](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-352"></a>

## Collision layers and masks

**In short** — Set which groups can interact, so a pickup can notice a player but ignore loose stones.

![Collision layers and masks. Without — A rock can fire the checkpoint. With — Only the player triggers it.](../../comparisons/352.png)

<!-- capture 352 -->
*Illustration* · [Play example 352](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[← Keep movement consistent at different frame rates](timing.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Make objects fall, bounce and break →](physics.md)
