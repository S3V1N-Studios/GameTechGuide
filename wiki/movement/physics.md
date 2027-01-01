[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make objects fall, bounce and break

**Try this.** Drop a crate and a rubber ball on a ramp. Watch how they bounce, slide and come to rest. Try a pile before increasing simulation detail.

## On this page

**Try first** · [Objects slide too far](#item-354) — Friction and restitution

**If the problem persists** · [Connect two moving parts](#item-355) — Joints and constraints

**Go deeper** · [Break an object into pieces](#item-509) — Fracture

[Friction and restitution](#item-354) · [Joints and constraints](#item-355) · [Sleeping bodies](#item-356) · [Rigid Body Physics](#item-510) · [Vehicle Physics](#item-511) · [Soft Body](#item-512) · [Destruction](#item-508) · [Fracture](#item-509) · [Debris](#item-513)

<a name="item-354"></a>

## Friction and restitution

**In short** — Friction resists sliding along a surface. Restitution controls how strongly objects bounce apart after a collision.

[![Friction and restitution. A, left — The slider coasts and the dropped ball barely rebounds. B, right — The slider slows quickly and the dropped ball bounces higher.](../../comparisons/previews/354.png)](../../comparisons/354.gif)

<!-- capture 354 -->
**Gameplay** · [Watch the GIF](../../comparisons/354.gif)

| A · Low friction and low bounce | B · High friction and high bounce |
| --- | --- |
| The slider coasts and the dropped ball barely rebounds. | The slider slows quickly and the dropped ball bounces higher. |

Compare slide distance on the left of each scene and the peak line on the right. The horizontal test changes only friction while the separate drop changes only restitution.

`./capture --play 354` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-355"></a>

## Joints and constraints

**In short** — Limit how objects move together, like a door hinge or a rope holding up a bridge.

[![Joints and constraints. A, left — The released ball drops straight down. B, right — The tether swings the ball around its pivot.](../../comparisons/previews/355.png)](../../comparisons/355.gif)

<!-- capture 355 -->
**Gameplay** · [Watch the GIF](../../comparisons/355.gif)

| A · Free fall | B · Fixed-length tether |
| --- | --- |
| The released ball drops straight down. | The tether swings the ball around its pivot. |

Follow the ball against the faint arc below the anchor. The solver restores the tether length and removes velocity along the string each tick.

`./capture --play 355` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-356"></a>

## Sleeping bodies

**In short** — Pause physics work on objects that have settled until something disturbs them.

[![Sleeping bodies. A, left — All six crates keep running their physics updates. B, right — Settled crates sleep until the hammer wakes one.](../../comparisons/previews/356.png)](../../comparisons/356.gif)

<!-- capture 356 -->
**Gameplay** · [Watch the GIF](../../comparisons/356.gif)

| A · Keep updating all six | B · Sleep until disturbed |
| --- | --- |
| All six crates keep running their physics updates. | Settled crates sleep until the hammer wakes one. |

Watch the awake count when the pile settles and when the hammer hits the top crate. The hammer checks for contact even when settled crates have skipped their physics updates.

`./capture --play 356` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-510"></a>

## Rigid Body Physics

**In short** — Calculates how solid objects move, spin and bounce off one another while keeping their shape.

[![Rigid Body Physics. A, left — The moving disc passes through the second disc. B, right — The glancing hit sends both discs spinning apart.](../../comparisons/previews/510.png)](../../comparisons/510.gif)

<!-- capture 510 -->
**Gameplay** · [Watch the GIF](../../comparisons/510.gif)

| A · Prescribed paths | B · Rigid body contact |
| --- | --- |
| The moving disc passes through the second disc. | The glancing hit sends both discs spinning apart. |

Compare the marked spokes and the two paths after contact. This two-disc solver uses a bounce impulse and friction at the contact point to transfer motion and spin.

`./capture --play 510` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#rigid-body-physics) · [↑ All options](#on-this-page)

<a name="item-511"></a>

## Vehicle Physics

**In short** — Models things like tire grip and suspension so a vehicle turns, slides and bounces.

[![Vehicle Physics. A, left — The body pitches with the road. B, right — The wheel rises into its arch as the spring compresses.](../../comparisons/previews/511.png)](../../comparisons/511.gif)

<!-- capture 511 -->
**Gameplay** · [Watch the GIF](../../comparisons/511.gif)

| A · Fixed wheel mounts | B · Spring suspension |
| --- | --- |
| The body pitches with the road. | The wheel rises into its arch as the spring compresses. |

Watch the travel marker above the front hub as it crosses the hump. Both cars follow the same road at the same speed while spring forces control body height and tilt on the right.

`./capture --play 511` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#vehicle-physics) · [↑ All options](#on-this-page)

<a name="item-512"></a>

## Soft Body

**In short** — Allows objects to dent, stretch or wobble when pushed, like a ball of jelly.

[![Soft Body. A, left — The ball bounces with a round outline. B, right — The bottom dents around the bar and the shell wobbles.](../../comparisons/previews/512.png)](../../comparisons/512.gif)

<!-- capture 512 -->
**Gameplay** · [Watch the GIF](../../comparisons/512.gif)

| A · Rigid ball | B · Elastic shell |
| --- | --- |
| The ball bounces with a round outline. | The bottom dents around the bar and the shell wobbles. |

Check the underside at the pause and watch the outline after the first rebound. Springs and an area constraint let the shell bend around the bar while resisting collapse.

`./capture --play 512` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#soft-body) · [↑ All options](#on-this-page)

<a name="item-508"></a>

## Destruction

**In short** — Lets an object break or collapse when something hits it.

[![Destruction. A, left — The crate blocks the courier. B, right — The crate breaks and the courier runs through.](../../comparisons/previews/508.png)](../../comparisons/508.gif)

<!-- capture 508 -->
**Gameplay** · [Watch the GIF](../../comparisons/508.gif)

| A · Solid crate | B · Breakable crate |
| --- | --- |
| The crate blocks the courier. | The crate breaks and the courier runs through. |

Follow the courier past the spot where the crate stood. The broken crate stops blocking movement and the fragments collide only with the floor.

`./capture --play 508` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#destruction) · [↑ All options](#on-this-page)

<a name="item-509"></a>

## Fracture

**In short** — Decides how a solid splits into chunks, like the shapes left when a window shatters.

[![Fracture. A, left — The whole pane drops after impact. B, right — Individual pieces fall away from the strike point.](../../comparisons/previews/509.png)](../../comparisons/509.gif)

<!-- capture 509 -->
**Gameplay** · [Watch the GIF](../../comparisons/509.gif)

| A · One rigid pane | B · Separate along the cracks |
| --- | --- |
| The whole pane drops after impact. | Individual pieces fall away from the strike point. |

Match the lines in the inset to the edges of the glass pieces during the pause after impact. The impact point sets the cut pattern, with smaller pieces clustered near the strike.

`./capture --play 509` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#fracture) · [↑ All options](#on-this-page)

<a name="item-513"></a>

## Debris

**In short** — Adds loose pieces left by breakage, like chips skittering across a floor.

[![Debris. A, left — The crate leaves the floor clear. B, right — Loose chips bounce and settle on the floor.](../../comparisons/previews/513.png)](../../comparisons/513.gif)

<!-- capture 513 -->
**Gameplay** · [Watch the GIF](../../comparisons/513.gif)

| A · No debris | B · Solid chips |
| --- | --- |
| The crate leaves the floor clear. | Loose chips bounce and settle on the floor. |

Look along the floor after the last chip stops bouncing. The chips lose speed at each bounce and settle flat below a speed threshold.

`./capture --play 513` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#debris) · [↑ All options](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[← Stop objects going through walls](collision.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Bring a character model to life →](rig.md)
