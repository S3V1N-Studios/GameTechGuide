[Home](../../README.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Bring a character model to life

**Try this.** Bend an elbow and a knee, then play the same movement on a taller character. Look for crushed joints and hands missing their targets.

## On this page

[Keyframe animation](#item-359) · [Motion capture (mocap)](#item-360) · [Skeletal Animation](#item-477) · [Control Rig](#item-478) · [Skinning and bone weights](#item-361) · [GPU skinning](#item-362) · [Vertex animation textures (VAT)](#item-363) · [Retargeting](#item-500) · [Animation budget allocator](#item-365)

<a name="item-359"></a>

## Keyframe animation

**In short** — An artist sets the important poses and the computer fills in the movement between them.

![Keyframe animation GIF. Without on the left, with on the right.](../../comparisons/359.gif)

<!-- capture 359 -->
**Game capture** · [Replay 359](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)

Watch the two-bone arm reach toward the moving ring.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-360"></a>

## Motion capture (mocap)

**In short** — Records an actor’s movements so an animated character can perform them.

![Motion capture (mocap). Without — Animate a performance by eye. With — Transfer recorded movement.](../../comparisons/360.png)

<!-- capture 360 -->
*Illustration* · [Contribute footage for 360](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-477"></a>

## Skeletal Animation

**In short** — Moves an invisible skeleton that bends the character’s outer shape.

![Skeletal Animation GIF. Without on the left, with on the right.](../../comparisons/477.gif)

<!-- capture 477 -->
**Game capture** · [Replay 477](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)

Watch the two-bone arm reach toward the moving ring.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#skeletal-animation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-478"></a>

## Control Rig

**In short** — Gives an animator handles for moving a whole hand or spine without adjusting every bone separately.

![Control Rig GIF. Without on the left, with on the right.](../../comparisons/478.gif)

<!-- capture 478 -->
**Game capture** · [Replay 478](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)

Watch the two-bone arm reach toward the moving ring.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#control-rig) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-361"></a>

## Skinning and bone weights

**In short** — Decide how strongly each bone pulls on nearby points of the model, so an elbow bends instead of splitting.

![Skinning and bone weights. Without — Arm pulls in one solid piece. With — Points bend near the joint.](../../comparisons/361.png)

<!-- capture 361 -->
*Illustration* · [Contribute footage for 361](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-362"></a>

## GPU skinning

**In short** — Lets the graphics chip bend animated models so the main processor has more time for gameplay.

![GPU skinning. Without — Main processor bends the mesh. With — Graphics chip bends the mesh.](../../comparisons/362.png)

<!-- capture 362 -->
*Illustration* · [Contribute footage for 362](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-363"></a>

## Vertex animation textures (VAT)

**In short** — Store the positions of a model’s points over time in pictures so the graphics chip can replay complex movement.

![Vertex animation textures (VAT). Without — Calculate movement each time. With — Read precomputed movement.](../../comparisons/363.png)

<!-- capture 363 -->
*Illustration* · [Contribute footage for 363](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-500"></a>

## Retargeting

**In short** — Adapts a movement recorded for one skeleton so a differently built character can use it.

![Retargeting. Without — One skeleton size. With — Same pose on a smaller body.](../../comparisons/500.png)

<!-- capture 500 -->
*Illustration* · [Contribute footage for 500](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#retargeting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-365"></a>

## Animation budget allocator

**In short** — Gives nearby or important characters more frequent animation updates when there are too many to update equally.

![Animation budget allocator GIF. Without on the left, with on the right.](../../comparisons/365.gif)

<!-- capture 365 -->
**Game capture** · [Replay 365](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview) · [Motion warping](https://dev.epicgames.com/documentation/unreal-engine/motion-warping-in-unreal-engine)

---

[← Make objects fall, bounce and break](physics.md) · [Movement, animation and physics](README.md) · [A–Z](../../INDEX.md) · [Plant feet and connect movements →](feet.md)
