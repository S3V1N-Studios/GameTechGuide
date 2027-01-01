[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Plant feet and connect movements

**Try this.** Walk up uneven stairs, turn and stop. Watch the foot that carries the weight. It should stay still on the stair during contact.

## On this page

**Try first** · [Foot sliding on uneven ground](#item-481) — Foot IK / Foot Placement

**If the problem persists** · [Match travel to the animation](#item-486) — Root Motion

**Go deeper** · [Reach a moving target](#item-487) — Motion Warping

[IK (Inverse Kinematics)](#item-479) · [Full-Body IK](#item-480) · [Foot IK / Foot Placement](#item-481) · [Root Motion](#item-486) · [Motion Warping](#item-487) · [Procedural Animation](#item-488) · [Motion Matching](#item-482) · [Animation Blending](#item-483) · [Blend Spaces](#item-484) · [State Machines](#item-485) · [Additive Animation](#item-489) · [Inertialization](#item-366) · [Animation events / notifies](#item-364)

<a name="item-479"></a>

## IK (Inverse Kinematics)

**In short** — Works backward from a target to find how the joints should bend. A moving ring can guide the hand while the shoulder and elbow adjust.

[![IK (Inverse Kinematics). A, left — The ring moves past the resting glove. B, right — The elbow bends to keep the glove centered in the ring.](../../comparisons/previews/479.png)](../../comparisons/479.gif)

<!-- capture 479 -->
**Gameplay** · [Watch the GIF](../../comparisons/479.gif)

| A · Fixed arm misses ring | B · Hand follows ring |
| --- | --- |
| The ring moves past the resting glove. | The elbow bends to keep the glove centered in the ring. |

Watch the glove as the ring changes direction and check the contact message at the top. The solver bends two fixed-length bones in one plane and the scripted ring stays within reach.

`./capture --play 479` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

**Related choices**

- [Foot IK / Foot Placement](../../wiki/movement/feet.md#item-481) — Adjusts the legs to keep feet planted on steps or uneven ground.
- [Full-Body IK](../../wiki/movement/feet.md#item-480) — Adjusts several parts of the body together so a character can lean forward to reach a handle while keeping both feet planted.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#ik-inverse-kinematics) · [↑ All options](#on-this-page)

<a name="item-480"></a>

## Full-Body IK

**In short** — Adjusts several parts of the body together so a character can lean forward to reach a handle while keeping both feet planted.

[![Full-Body IK. A, left — The hand stops short of the handle. B, right — The courier leans and reaches it with both boots planted.](../../comparisons/previews/480.png)](../../comparisons/480.gif)

<!-- capture 480 -->
**Gameplay** · [Watch the GIF](../../comparisons/480.gif)

| A · Move the arm alone | B · Shift hips and spine |
| --- | --- |
| The hand stops short of the handle. | The courier leans and reaches it with both boots planted. |

Watch the hip marker travel between the foot marks while the hand closes the gap. The solver adjusts the pelvis and spine until the arm can reach without stretching the legs.

`./capture --play 480` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#full-body-ik) · [↑ All options](#on-this-page)

<a name="item-481"></a>

## Foot IK / Foot Placement

**In short** — Adjusts the legs to keep feet planted on steps or uneven ground.

[![Foot IK / Foot Placement. A, left — The back boot stays level with the front boot as the step drops. B, right — The rear knee straightens as the step drops and bends as it rises.](../../comparisons/previews/481.png)](../../comparisons/481.gif)

<!-- capture 481 -->
**Gameplay** · [Watch the GIF](../../comparisons/481.gif)

| A · Rear boot hovers | B · Rear sole stays planted |
| --- | --- |
| The back boot stays level with the front boot as the step drops. | The rear knee straightens as the step drops and bends as it rises. |

Compare the gap between the gold sole and the mint edge on the left as the platform moves. The solver reads the platform height directly and keeps both leg segments the same length.

`./capture --play 481` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

**Related choices**

- [IK (Inverse Kinematics)](../../wiki/movement/feet.md#item-479) — Works backward from a target to find how the joints should bend. A moving ring can guide the hand while the shoulder and elbow adjust.
- [Root Motion](../../wiki/movement/feet.md#item-486) — Lets the animation itself move the character through the world, helping feet stay in sync with the ground.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#foot-ik-foot-placement) · [↑ All options](#on-this-page)

<a name="item-486"></a>

## Root Motion

**In short** — Lets the animation itself move the character through the world, helping feet stay in sync with the ground.

[![Root Motion. A, left — The planted heel slides away from its stripe. B, right — The heel stays over its stripe until lift-off.](../../comparisons/previews/486.png)](../../comparisons/486.gif)

<!-- capture 486 -->
**Gameplay** · [Watch the GIF](../../comparisons/486.gif)

| A · Code drives travel | B · Stride drives travel |
| --- | --- |
| The planted heel slides away from its stripe. | The heel stays over its stripe until lift-off. |

Follow the front boot and compare the hip with the dotted root path. Extracting travel from this clip keeps the planted foot still but ties speed to the animation.

`./capture --play 486` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#root-motion) · [↑ All options](#on-this-page)

<a name="item-487"></a>

## Motion Warping

**In short** — Adjusts an existing move to reach a target, such as changing the length of a vault to land on a farther ledge.

[![Motion Warping. A, left — The same vault falls short of the farther ledge. B, right — The landing adjusts to each ledge.](../../comparisons/previews/487.png)](../../comparisons/487.gif)

<!-- capture 487 -->
**Gameplay** · [Watch the GIF](../../comparisons/487.gif)

| A · Play the fixed vault | B · Fit the vault to the ledge |
| --- | --- |
| The same vault falls short of the farther ledge. | The landing adjusts to each ledge. |

Compare the original landing cross with the boot at the end of the second vault. The game spreads the landing correction along the path of the hips in the vault clip.

`./capture --play 487` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#motion-warping) · [↑ All options](#on-this-page)

<a name="item-488"></a>

## Procedural Animation

**In short** — Uses rules to create movement during play. A runner can take longer, quicker steps as speed increases.

[![Procedural Animation. A, left — The courier slides with motionless legs. B, right — Steps grow longer and faster as speed rises.](../../comparisons/previews/488.png)](../../comparisons/488.gif)

<!-- capture 488 -->
**Gameplay** · [Watch the GIF](../../comparisons/488.gif)

| A · Fixed pose | B · Speed drives the stride |
| --- | --- |
| The courier slides with motionless legs. | Steps grow longer and faster as speed rises. |

Compare the distance between the boots as the speed bar fills. Movement speed drives the swing and distance traveled advances the stride cycle.

`./capture --play 488` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#procedural-animation) · [↑ All options](#on-this-page)

<a name="item-482"></a>

## Motion Matching

**In short** — Searches a library of movements for one that fits the current pose and the intended action, such as turning without abruptly swapping the leading foot.

[![Motion Matching. A, left — A fixed turn clip can swap the runner’s lead foot. B, right — The search chooses the turn that keeps the lead foot.](../../comparisons/previews/482.png)](../../comparisons/482.gif)

<!-- capture 482 -->
**Gameplay** · [Watch the GIF](../../comparisons/482.gif)

| A · Always pick the same turn | B · Match the starting pose |
| --- | --- |
| A fixed turn clip can swap the runner’s lead foot. | The search chooses the turn that keeps the lead foot. |

At each pause compare the bright selected pose against the pale outgoing legs. The search weighs foot position, foot speed and the desired route across four authored clips.

`./capture --play 482` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#motion-matching) · [↑ All options](#on-this-page)

<a name="item-483"></a>

## Animation Blending

**In short** — Mixes motions so a walk can turn smoothly into a run.

[![Animation Blending. A, left — The arms snap from walking to running. B, right — The arm swing changes as the two weights cross.](../../comparisons/previews/483.png)](../../comparisons/483.gif)

<!-- capture 483 -->
**Gameplay** · [Watch the GIF](../../comparisons/483.gif)

| A · Switch clips | B · Blend clips |
| --- | --- |
| The arms snap from walking to running. | The arm swing changes as the two weights cross. |

Watch the near elbow and the walk and run percentages halfway through. The clips share a stride phase so the transition can mix corresponding poses.

`./capture --play 483` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#animation-blending) · [↑ All options](#on-this-page)

<a name="item-484"></a>

## Blend Spaces

**In short** — Blend movements according to speed and direction, so a runner can ease into a sidestep.

[![Blend Spaces. A, left — The courier keeps a forward stride as the requested direction turns sideways. B, right — The legs spread sideways as the input dot moves toward the sidestep.](../../comparisons/previews/484.png)](../../comparisons/484.gif)

<!-- capture 484 -->
**Gameplay** · [Watch the GIF](../../comparisons/484.gif)

| A · Forward stride only | B · Mix in a sidestep |
| --- | --- |
| The courier keeps a forward stride as the requested direction turns sideways. | The legs spread sideways as the input dot moves toward the sidestep. |

Compare the boots as the input dot moves along the triangle and the clip weights change. The input dot sets the weights of three clips that share a stride clock.

`./capture --play 484` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#blend-spaces) · [↑ All options](#on-this-page)

<a name="item-485"></a>

## State Machines

**In short** — Choose which action plays and when it can change, like switching from jumping to landing on contact.

[![State Machines. A, left — The legs keep running through the entire jump. B, right — The courier tucks in the air and crouches on contact.](../../comparisons/previews/485.png)](../../comparisons/485.gif)

<!-- capture 485 -->
**Gameplay** · [Watch the GIF](../../comparisons/485.gif)

| A · Run loop through the jump | B · Switch on takeoff and landing |
| --- | --- |
| The legs keep running through the entire jump. | The courier tucks in the air and crouches on contact. |

Check the lit state when the boots land and the contact tick appears. The same jump physics drive both replays and the landing pose lasts 20 ticks.

`./capture --play 485` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#state-machines) · [↑ All options](#on-this-page)

<a name="item-489"></a>

## Additive Animation

**In short** — Adds a movement to an existing animation so a character can wave while keeping the same walking rhythm.

[![Additive Animation. A, left — The cuff follows the walk cycle. B, right — The near glove rises to wave during the walk.](../../comparisons/previews/489.png)](../../comparisons/489.gif)

<!-- capture 489 -->
**Gameplay** · [Watch the GIF](../../comparisons/489.gif)

| A · Walk only | B · Wave added to the walk |
| --- | --- |
| The cuff follows the walk cycle. | The near glove rises to wave during the walk. |

Compare the near glove halfway through while watching both pairs of boots stay in step. The extra arm rotation is added to the same underlying walk pose.

`./capture --play 489` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#additive-animation) · [↑ All options](#on-this-page)

<a name="item-366"></a>

## Inertialization

**In short** — When animations switch, the game carries over the difference in pose and speed, then gradually reduces it. A moving wrist can finish its turn without a sudden jump.

[![Inertialization. A, left — The wrist jumps straight to the new pose. B, right — The wrist continues briefly and curves back as the offset fades.](../../comparisons/previews/366.png)](../../comparisons/366.gif)

<!-- capture 366 -->
**Gameplay** · [Watch the GIF](../../comparisons/366.gif)

| A · Cut to the next pose | B · Carry the wrist velocity |
| --- | --- |
| The wrist jumps straight to the new pose. | The wrist continues briefly and curves back as the offset fades. |

Watch the gaps between the wrist dots when the pose switches. The outgoing wrist speed and position determine how the hand catches up to the moving target.

`./capture --play 366` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-364"></a>

## Animation events / notifies

**In short** — Trigger a sound, footprint or hit at a chosen moment in a movement, like the instant a boot lands.

[![Animation events / notifies. A, left — The second thud fires with the boot still in the air. B, right — The sound waits for the sole to hit the deck.](../../comparisons/previews/364.png)](../../comparisons/364.gif)

<!-- capture 364 -->
**Listening test** · [Watch the GIF](../../comparisons/364.gif) · [Hear A · WAV](../../comparisons/audio/364-a.wav) · [Hear B · WAV](../../comparisons/audio/364-b.wav)

| A · Fixed sound timer | B · Trigger at sole contact |
| --- | --- |
| The second thud fires with the boot still in the air. | The sound waits for the sole to hit the deck. |

When the second step slows down, compare the flash and thud with the white contact marks. The downloadable sound tracks use the same triggers as the flashes in the silent animation.

`./capture --play 364` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Motion warping](https://dev.epicgames.com/documentation/unreal-engine/motion-warping-in-unreal-engine) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview)

---

[← Bring a character model to life](rig.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Make faces, hair and clothing react →](personality.md)
