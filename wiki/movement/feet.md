[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Plant feet and connect movements

**Try this.** Walk up uneven stairs, turn and stop. Watch the foot that carries the weight. It should stay still on the stair during contact.

## On this page

[IK (Inverse Kinematics)](#item-479) · [Full-Body IK](#item-480) · [Foot IK / Foot Placement](#item-481) · [Root Motion](#item-486) · [Motion Warping](#item-487) · [Procedural Animation](#item-488) · [Motion Matching](#item-482) · [Animation Blending](#item-483) · [Blend Spaces](#item-484) · [State Machines](#item-485) · [Additive Animation](#item-489) · [Inertialization](#item-366) · [Animation events / notifies](#item-364)

<a name="item-479"></a>

## IK (Inverse Kinematics)

**In short** — Places a hand on a doorknob and works backward to decide how the elbow should bend.

![IK (Inverse Kinematics) GIF. Without on the left, with on the right.](../../comparisons/479.gif)

<!-- capture 479 -->
**Game capture** · [Replay 479](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)

Watch the two-bone arm reach toward the moving ring.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#ik-inverse-kinematics) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-480"></a>

## Full-Body IK

**In short** — Moves the spine, hips and limbs together so a character can lean across a table to reach something.

![Full-Body IK. Without — Only the arm reaches. With — Body leans in too.](../../comparisons/480.png)

<!-- capture 480 -->
*Illustration* · [Contribute footage for 480](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#full-body-ik) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-481"></a>

## Foot IK / Foot Placement

**In short** — Adjusts the legs to keep feet planted on steps or uneven ground.

![Foot IK / Foot Placement screenshot. Without on the left, with on the right.](../../comparisons/481.png)

<!-- capture 481 -->
**Game capture** · [Replay 481](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)

The rear leg extends to the lower surface.
<!-- /capture -->

Compare [IK (Inverse Kinematics)](../../wiki/movement/feet.md#item-479) · [Root Motion](../../wiki/movement/feet.md#item-486) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#foot-ik-foot-placement) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-486"></a>

## Root Motion

**In short** — Lets the animation itself move the character through the world, helping feet stay in sync with the ground.

![Root Motion. Without — Stride slips over the ground. With — Feet travel with the body.](../../comparisons/486.png)

<!-- capture 486 -->
*Illustration* · [Contribute footage for 486](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#root-motion) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-487"></a>

## Motion Warping

**In short** — Adjusts a recorded move to fit a particular target, like landing a vault on this wall.

![Motion Warping. Without — Animation misses the ledge. With — Adjust the landing position.](../../comparisons/487.png)

<!-- capture 487 -->
*Illustration* · [Contribute footage for 487](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#motion-warping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-488"></a>

## Procedural Animation

**In short** — Calculates motion as you play, like a creature choosing where to plant each leg.

![Procedural Animation GIF. Without on the left, with on the right.](../../comparisons/488.gif)

<!-- capture 488 -->
**Game capture** · [Replay 488](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the limbs and scarf during the run and jump.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-animation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-482"></a>

## Motion Matching

**In short** — Searches a library of recorded poses for the next movement that fits where the player wants to go.

![Motion Matching. Without — Always use the same next pose. With — Choose the closest recorded move.](../../comparisons/482.png)

<!-- capture 482 -->
*Illustration* · [Contribute footage for 482](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#motion-matching) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-483"></a>

## Animation Blending

**In short** — Mixes motions so a walk can turn smoothly into a run.

![Animation Blending GIF. Without on the left, with on the right.](../../comparisons/483.gif)

<!-- capture 483 -->
**Game capture** · [Replay 483](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the limbs and scarf during the run and jump.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#animation-blending) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-484"></a>

## Blend Spaces

**In short** — Let speed and direction decide how much to mix walking, running and sidestepping.

![Blend Spaces. Without — A single running clip. With — Direction and speed shape a stride.](../../comparisons/484.png)

<!-- capture 484 -->
*Illustration* · [Contribute footage for 484](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#blend-spaces) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-485"></a>

## State Machines

**In short** — Choose which action plays and when it can change, like switching from jumping to landing on contact.

![State Machines. Without — One move keeps looping. With — Change state on input or contact.](../../comparisons/485.png)

<!-- capture 485 -->
*Illustration* · [Contribute footage for 485](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#state-machines) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-489"></a>

## Additive Animation

**In short** — Layers a small extra motion like breathing or recoil over whatever the character is already doing.

![Additive Animation GIF. Without on the left, with on the right.](../../comparisons/489.gif)

<!-- capture 489 -->
**Game capture** · [Replay 489](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the limbs and scarf during the run and jump.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#additive-animation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-366"></a>

## Inertialization

**In short** — Eases out the speed and pose left by one action as another begins so a sudden switch feels smoother.

![Inertialization. Without — A sharp change of pose. With — Settle gradually into the pose.](../../comparisons/366.png)

<!-- capture 366 -->
*Illustration* · [Contribute footage for 366](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-364"></a>

## Animation events / notifies

**In short** — Trigger a sound, footprint or hit at a chosen moment in a movement, like the instant a boot lands.

![Animation events / notifies. Without — Steps and sounds drift apart. With — Sound matches foot contact.](../../comparisons/364.png)

<!-- capture 364 -->
*Illustration* · [Contribute footage for 364](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Motion warping](https://dev.epicgames.com/documentation/unreal-engine/motion-warping-in-unreal-engine) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview)

---

[← Bring a character model to life](rig.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Make faces, hair and clothing react →](personality.md)
