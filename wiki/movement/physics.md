[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make objects fall, bounce and break

**Try this.** Drop a crate and a rubber ball on a ramp. Watch how they bounce, slide and come to rest. Try a pile before increasing simulation detail.

## On this page

[Friction and restitution](#item-354) · [Joints and constraints](#item-355) · [Sleeping bodies](#item-356) · [Rigid Body Physics](#item-510) · [Vehicle Physics](#item-511) · [Soft Body](#item-512) · [Destruction](#item-508) · [Fracture](#item-509) · [Debris](#item-513)

<a name="item-354"></a>

## Friction and restitution

**In short** — Control how easily objects slide and how much they bounce.

![Friction and restitution GIF. Without on the left, with on the right.](../../comparisons/354.gif)

<!-- capture 354 -->
**Game capture** · [Replay 354](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the ball after release.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-355"></a>

## Joints and constraints

**In short** — Limit how objects move together, like a door hinge or a rope holding up a bridge.

![Joints and constraints GIF. Without on the left, with on the right.](../../comparisons/355.gif)

<!-- capture 355 -->
**Game capture** · [Replay 355](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the ball after release.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-356"></a>

## Sleeping bodies

**In short** — Pause physics work on objects that have settled until something disturbs them.

![Sleeping bodies. Without — Update an unmoving object. With — Sleep until disturbed.](../../comparisons/356.png)

<!-- capture 356 -->
*Illustration* · [Contribute footage for 356](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-510"></a>

## Rigid Body Physics

**In short** — Moves solid shapes according to weight, speed, spin and collisions without bending them.

![Rigid Body Physics GIF. Without on the left, with on the right.](../../comparisons/510.gif)

<!-- capture 510 -->
**Game capture** · [Replay 510](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the ball after release.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#rigid-body-physics) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-511"></a>

## Vehicle Physics

**In short** — Models things like tire grip and suspension so a vehicle turns, slides and bounces.

![Vehicle Physics. Without — Body stays level on a slope. With — Wheels and body follow the road.](../../comparisons/511.png)

<!-- capture 511 -->
*Illustration* · [Contribute footage for 511](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#vehicle-physics) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-512"></a>

## Soft Body

**In short** — Allows objects to dent, stretch or wobble when pushed, like a ball of jelly.

![Soft Body. Without — Ball stays round. With — A soft ball compresses on impact.](../../comparisons/512.png)

<!-- capture 512 -->
*Illustration* · [Contribute footage for 512](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#soft-body) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-508"></a>

## Destruction

**In short** — Lets an object break or collapse when something hits it.

![Destruction GIF. Without on the left, with on the right.](../../comparisons/508.gif)

<!-- capture 508 -->
**Game capture** · [Replay 508](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the crate fragments after contact.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#destruction) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-509"></a>

## Fracture

**In short** — Decides how a solid splits into chunks, like the shapes left when a window shatters.

![Fracture. Without — Single solid block. With — Pieces split along cracks.](../../comparisons/509.png)

<!-- capture 509 -->
*Illustration* · [Contribute footage for 509](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#fracture) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-513"></a>

## Debris

**In short** — Adds loose pieces left by breakage, like chips skittering across a floor.

![Debris GIF. Without on the left, with on the right.](../../comparisons/513.gif)

<!-- capture 513 -->
**Game capture** · [Replay 513](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the crate fragments after contact.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#debris) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Physics timing](https://gafferongames.com/post/fix_your_timestep/) · [Interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html) · [Collisions and sensors](https://box2d.org/documentation/) · [Camera collision](https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html)

---

[← Stop objects going through walls](collision.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Bring a character model to life →](rig.md)
