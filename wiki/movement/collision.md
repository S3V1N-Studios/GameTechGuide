[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Stop objects going through walls

**Try this.** Send the fastest object at your thinnest wall. Test a gentle touch and a high speed hit. A line can fit through a gap that a body cannot.

## On this page

**Try first** · [A character catches on a wall](#item-346) — Collider / collision proxy

**If the problem persists** · [Fast shots go through walls](#item-348) — Continuous collision detection (CCD)

**Go deeper** · [Test the width of a moving body](#item-350) — Shape cast / sweep

[Collider / collision proxy](#item-346) · [Broad phase and narrow phase](#item-347) · [Continuous collision detection (CCD)](#item-348) · [Raycast](#item-349) · [Shape cast / sweep](#item-350) · [Triggers / sensors](#item-351) · [Collision layers and masks](#item-352)

<a name="item-346"></a>

## Collider / collision proxy

**In short** — Gives a complex object a simpler physical shape, like using a capsule for a person.

[![Collider / collision proxy. A, left — The courier drops through the deck. B, right — The rounded base catches the deck.](../../comparisons/previews/346.png)](../../comparisons/346.gif)

<!-- capture 346 -->
**Gameplay** · [Watch the GIF](../../comparisons/346.gif)

| A · No collision shape | B · Capsule collision |
| --- | --- |
| The courier drops through the deck. | The rounded base catches the deck. |

Compare the courier below the platform with the mint capsule resting on its top edge. A capsule approximates the courier with a simple rounded shape that leaves loose clothing out of the collision test.

`./capture --play 346` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-347"></a>

## Broad phase and narrow phase

**In short** — The broad phase quickly rules out pairs of objects too far apart to touch. The narrow phase checks the remaining shapes for actual contact.

[![Broad phase and narrow phase. A, left — Every candidate pair goes straight to a circle collision test. B, right — Only pairs with overlapping boxes need the circle test.](../../comparisons/previews/347.png)](../../comparisons/347.gif)

<!-- capture 347 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/347.gif)

| A · Test every pair precisely | B · Filter with boxes first |
| --- | --- |
| Every candidate pair goes straight to a circle collision test. | Only pairs with overlapping boxes need the circle test. |

Compare pairs, exact tests and hits as the same shots travel through the fleet. Overlapping boxes can still miss at the corners, so the circle test decides each hit.

`./capture --play 347` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-348"></a>

## Continuous collision detection (CCD)

**In short** — Checks the path between positions so a fast ball is less likely to pass through a thin wall.

[![Continuous collision detection (CCD). A, left — The ball crosses a thin stripe between checks. B, right — The ball hits the stripe and rebounds.](../../comparisons/previews/348.png)](../../comparisons/348.gif)

<!-- capture 348 -->
**Gameplay** · [Watch the GIF](../../comparisons/348.gif)

| A · Endpoint checks | B · Swept ball |
| --- | --- |
| The ball crosses a thin stripe between checks. | The ball hits the stripe and rebounds. |

Watch the ball between the previous and next rings during the slow crossing. The horizontal sweep finds first contact with the two-pixel core inside the wider painted stripe.

`./capture --play 348` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-349"></a>

## Raycast

**In short** — Sends out an invisible line to ask what it hits first, useful for aiming and finding the floor.

[![Raycast. A, left — The gun follows the boats without marking a target. B, right — The ray stops where it first touches the nearer boat.](../../comparisons/previews/349.png)](../../comparisons/349.gif)

<!-- capture 349 -->
**Gameplay** · [Watch the GIF](../../comparisons/349.gif)

| A · Aim without a range check | B · Cast a ray to the first hull |
| --- | --- |
| The gun follows the boats without marking a target. | The ray stops where it first touches the nearer boat. |

Watch the white contact dot on the nearer hull while the second boat stays unmarked behind it. The ray tests circular hulls in the horizontal gameplay plane.

`./capture --play 349` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-350"></a>

## Shape cast / sweep

**In short** — Moves a whole test shape along a path to check clearance, like asking whether a character can fit through a doorway.

[![Shape cast / sweep. A, left — A narrow ray clears the opening. B, right — The top of the capsule clips the door frame.](../../comparisons/previews/350.png)](../../comparisons/350.gif)

<!-- capture 350 -->
**Gameplay** · [Watch the GIF](../../comparisons/350.gif)

| A · Center ray | B · Capsule sweep |
| --- | --- |
| A narrow ray clears the opening. | The top of the capsule clips the door frame. |

Follow the dotted centerline and look for the red contact point above it. This horizontal cast checks the rounded cap against the corner of the opening.

`./capture --play 350` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-351"></a>

## Triggers / sensors

**In short** — Detect entry and exit without physically blocking movement, useful for checkpoints and pickups.

[![Triggers / sensors. A, left — The courier crosses the zone and meets a closed gate. B, right — The courier enters the zone and the gate opens.](../../comparisons/previews/351.png)](../../comparisons/351.gif)

<!-- capture 351 -->
**Gameplay** · [Watch the GIF](../../comparisons/351.gif)

| A · Sensor disconnected | B · Entry opens the gate |
| --- | --- |
| The courier crosses the zone and meets a closed gate. | The courier enters the zone and the gate opens. |

Watch the outlined zone change from entry to exit while the courier keeps moving. The sensor watches the courier’s center and leaves the gate open after exit.

`./capture --play 351` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-352"></a>

## Collision layers and masks

**In short** — A layer identifies the group an object belongs to. A mask selects which groups to check, so a gate can detect a player and ignore a stone.

[![Collision layers and masks. A, left — Both objects open their gates. B, right — Only the courier opens a gate.](../../comparisons/previews/352.png)](../../comparisons/352.gif)

<!-- capture 352 -->
**Gameplay** · [Watch the GIF](../../comparisons/352.gif)

| A · Stone and player allowed | B · Player only |
| --- | --- |
| Both objects open their gates. | Only the courier opens a gate. |

Compare the stone in the upper lane with the courier below. Each sensor checks the incoming object’s layer against a bit mask before sending the open signal.

`./capture --play 352` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[← Keep movement consistent at different frame rates](timing.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Make objects fall, bounce and break →](physics.md)
