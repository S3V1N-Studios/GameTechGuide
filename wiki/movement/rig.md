[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Bring a character model to life

**Try this.** Bend an elbow and a knee, then play the same movement on a taller character. Look for crushed joints and hands missing their targets.

## On this page

**Try first** · [Pose a character over time](#item-359) — Keyframe animation

**If the problem persists** · [Bend a mesh with bones](#item-477) — Skeletal Animation

**Go deeper** · [Reuse a motion on another skeleton](#item-500) — Retargeting

[Keyframe animation](#item-359) · [Motion capture (mocap)](#item-360) · [Skeletal Animation](#item-477) · [Control Rig](#item-478) · [Skinning and bone weights](#item-361) · [GPU skinning](#item-362) · [Vertex animation textures (VAT)](#item-363) · [Retargeting](#item-500) · [Animation budget allocator](#item-365)

<a name="item-359"></a>

## Keyframe animation

**In short** — An artist sets the important poses and the computer fills in the movement between them.

[![Keyframe animation. A, left — The arm stays in its starting pose. B, right — The arm moves smoothly through three saved poses.](../../comparisons/previews/359.png)](../../comparisons/359.gif)

<!-- capture 359 -->
**Gameplay** · [Watch the GIF](../../comparisons/359.gif)

| A · First pose held | B · Three key poses |
| --- | --- |
| The arm stays in its starting pose. | The arm moves smoothly through three saved poses. |

Follow the white cursor across the diamonds and compare the hand positions when it pauses between the last two keys. The animation interpolates shoulder and elbow angles and plays back toward the middle key at the end.

`./capture --play 359` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-360"></a>

## Motion capture (mocap)

**In short** — Records an actor’s movements so an animated character can perform them.

[![Motion capture (mocap). A, left — The right wrist travels straight between two poses. B, right — The recorded performer draws the wrist inward before raising it to the same endpoint.](../../comparisons/previews/360.png)](../../comparisons/360.gif)

<!-- capture 360 -->
**Gameplay** · [Watch the GIF](../../comparisons/360.gif)

| A · Two hand-keyed poses | B · Human motion capture |
| --- | --- |
| The right wrist travels straight between two poses. | The recorded performer draws the wrist inward before raising it to the same endpoint. |

Follow the gold wrist and compare when it passes the 1.1 m line on each side. Both reaches last 2.5 seconds and the right side uses 151 full-body poses adapted from the HOLD recording.

`./capture --play 360` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/mocap.gd)

Adapted from [HOLD](https://github.com/rai-opensource/hold) by RAI Institute and Boston Dynamics (2026), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [excerpt](../../game/mocap_data.gd) projects 18 recorded joints onto a new figure at 60 samples per second.
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-477"></a>

## Skeletal Animation

**In short** — Moves a character by rotating connected bones. Turning the upper arm carries the forearm and hand along with it.

[![Skeletal Animation. A, left — The two bones stay in their starting pose. B, right — Rotating the upper arm carries the bent forearm along.](../../comparisons/previews/477.png)](../../comparisons/477.gif)

<!-- capture 477 -->
**Gameplay** · [Watch the GIF](../../comparisons/477.gif)

| A · Fixed shoulder | B · Shoulder carries forearm |
| --- | --- |
| The two bones stay in their starting pose. | Rotating the upper arm carries the bent forearm along. |

Watch the mint bone swing with the gold one while the angle at the elbow stays fixed. Each piece attaches rigidly to one bone here, while #361 shows how several bones can share control of a surface.

`./capture --play 477` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#skeletal-animation) · [↑ All options](#on-this-page)

<a name="item-478"></a>

## Control Rig

**In short** — Gives an animator handles for moving a whole hand or spine without adjusting every bone separately.

[![Control Rig. A, left — The shoulder rotates first and the elbow follows. B, right — Moving a single hand target turns both joints together.](../../comparisons/previews/478.png)](../../comparisons/478.gif)

<!-- capture 478 -->
**Gameplay** · [Watch the GIF](../../comparisons/478.gif)

| A · Two joint controls | B · One hand control |
| --- | --- |
| The shoulder rotates first and the elbow follows. | Moving a single hand target turns both joints together. |

Follow the gold rotation handles and the mint square halfway through the reach, then compare where the hands finish. The hand control uses the two-bone solver from #479 to reach the same final pose.

`./capture --play 478` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#control-rig) · [↑ All options](#on-this-page)

<a name="item-361"></a>

## Skinning and bone weights

**In short** — Skinning makes a model bend as its bones move. Weights set how much each bone pulls on a point, so both arm bones can shape the sleeve at the elbow.

[![Skinning and bone weights. A, left — The sleeve splits where the two rigid halves meet. B, right — Vertices near the joint share the pull of both bones.](../../comparisons/previews/361.png)](../../comparisons/361.gif)

<!-- capture 361 -->
**Gameplay** · [Watch the GIF](../../comparisons/361.gif)

| A · Rigid sleeve halves | B · Weighted elbow |
| --- | --- |
| The sleeve splits where the two rigid halves meet. | Vertices near the joint share the pull of both bones. |

Look for the gap on the outside of the bend and the color change across the crease. Gold and mint show how much each bone influences a point on this enlarged sleeve.

`./capture --play 361` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-362"></a>

## GPU skinning

**In short** — Lets the graphics chip bend animated models so the main processor has more time for gameplay.

[![GPU skinning. A, left — The game updates all 264 sleeve vertices on the CPU. B, right — A vertex shader applies the same bends on the GPU.](../../comparisons/previews/362.png)](../../comparisons/362.gif)

<!-- capture 362 -->
**Gameplay** · [Watch the GIF](../../comparisons/362.gif)

| A · CPU bends the sleeves | B · GPU bends the sleeves |
| --- | --- |
| The game updates all 264 sleeve vertices on the CPU. | A vertex shader applies the same bends on the GPU. |

Compare the four cuffs and the row showing which processor bends the sleeves. The counts describe the mesh points assigned to each processor and say nothing about elapsed time.

`./capture --play 362` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-363"></a>

## Vertex animation textures (VAT)

**In short** — Store the positions of a model’s points over time in pictures so the graphics chip can replay complex movement.

[![Vertex animation textures (VAT). A, left — The game recalculates the moving grid of flag points. B, right — A shader reads the same points from one saved row per tick.](../../comparisons/previews/363.png)](../../comparisons/363.gif)

<!-- capture 363 -->
**Gameplay** · [Watch the GIF](../../comparisons/363.gif)

| A · Calculate each wave | B · Replay a position texture |
| --- | --- |
| The game recalculates the moving grid of flag points. | A shader reads the same points from one saved row per tick. |

Follow the white line down the position map while checking that the flag tips match. Storing 120 poses uses extra texture memory and limits playback to the baked motion.

`./capture --play 363` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-500"></a>

## Retargeting

**In short** — Adapts an animation to a character with different proportions, so a shorter arm can still reach the same rung.

[![Retargeting. A, left — The shorter arm misses the rung. B, right — The shorter courier changes pose to grab the same rung.](../../comparisons/previews/500.png)](../../comparisons/500.gif)

<!-- capture 500 -->
**Gameplay** · [Watch the GIF](../../comparisons/500.gif)

| A · Copy the joint angles | B · Adapt the reach |
| --- | --- |
| The shorter arm misses the rung. | The shorter courier changes pose to grab the same rung. |

Compare the source hand in the inset with the short courier’s glove. The short courier transfers the source hand contact while keeping its own bone lengths.

`./capture --play 500` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/motion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#retargeting) · [↑ All options](#on-this-page)

<a name="item-365"></a>

## Animation budget allocator

**In short** — Gives nearby or important characters more frequent animation updates when there are too many to update equally.

[![Animation budget allocator. A, left — Every crew updates its oars on every tick. B, right — The gold crew goes first and the others take turns until the time budget runs out.](../../comparisons/previews/365.png)](../../comparisons/365.gif)

<!-- capture 365 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/365.gif)

| A · Animate all 12 crews | B · Reserve time for the gold crew |
| --- | --- |
| Every crew updates its oars on every tick. | The gold crew goes first and the others take turns until the time budget runs out. |

Watch the rings mark crews updated this tick, especially the gold boat at the upper left. The budget uses the measured time to pose three crews on this machine, so the number of updates can vary.

`./capture --play 365` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview) · [Motion warping](https://dev.epicgames.com/documentation/unreal-engine/motion-warping-in-unreal-engine)

---

[← Make objects fall, bounce and break](physics.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Plant feet and connect movements →](feet.md)
