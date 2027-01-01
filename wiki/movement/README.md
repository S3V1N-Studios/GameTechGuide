[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Movement, animation and physics

Feet slide, bodies look stiff or objects pass through walls. Pick the closest match below.

| I want to… | Try first | Format | Options |
| --- | --- | --- | --- |
| [Keep movement consistent at different frame rates](timing.md) | [Physics changes with frame rate](timing.md#item-343) | Motion | 6 |
| [Stop objects going through walls](collision.md) | [A character catches on a wall](collision.md#item-346) | Motion | 7 |
| [Make objects fall, bounce and break](physics.md) | [Objects slide too far](physics.md#item-354) | Motion | 9 |
| [Bring a character model to life](rig.md) | [Pose a character over time](rig.md#item-359) | Motion | 9 |
| [Plant feet and connect movements](feet.md) | [Foot sliding on uneven ground](feet.md#item-481) | Motion | 13 |
| [Make faces, hair and clothing react](personality.md) | [Eyes look lifeless](personality.md#item-497) | Motion | 10 |

## Can the glove stay on the moving ring?

[IK (Inverse Kinematics)](../../wiki/movement/feet.md#item-479) — Works backward from a target to find how the joints should bend. A moving ring can guide the hand while the shoulder and elbow adjust.

[![IK (Inverse Kinematics). A, left — The ring moves past the resting glove. B, right — The elbow bends to keep the glove centered in the ring.](../../comparisons/previews/479.png)](../../comparisons/479.gif)

<!-- capture 479 -->
**Gameplay** · [Watch the GIF](../../comparisons/479.gif)

| A · Fixed arm misses ring | B · Hand follows ring |
| --- | --- |
| The ring moves past the resting glove. | The elbow bends to keep the glove centered in the ring. |

Watch the glove as the ring changes direction and check the contact message at the top. The solver bends two fixed-length bones in one plane and the scripted ring stays within reach.

`./capture --play 479` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/rig.gd)
<!-- /capture -->

## All options

**[Keep movement consistent at different frame rates](timing.md)**

[Fixed timestep](timing.md#item-343) · [Physics interpolation](timing.md#item-344) · [Substepping](timing.md#item-345) · [Acceleration and braking curves](timing.md#item-358) · [Easing Curves](timing.md#item-526) · [Kinematic character controller](timing.md#item-353)

**[Stop objects going through walls](collision.md)**

[Collider / collision proxy](collision.md#item-346) · [Broad phase and narrow phase](collision.md#item-347) · [Continuous collision detection (CCD)](collision.md#item-348) · [Raycast](collision.md#item-349) · [Shape cast / sweep](collision.md#item-350) · [Triggers / sensors](collision.md#item-351) · [Collision layers and masks](collision.md#item-352)

**[Make objects fall, bounce and break](physics.md)**

[Friction and restitution](physics.md#item-354) · [Joints and constraints](physics.md#item-355) · [Sleeping bodies](physics.md#item-356) · [Rigid Body Physics](physics.md#item-510) · [Vehicle Physics](physics.md#item-511) · [Soft Body](physics.md#item-512) · [Destruction](physics.md#item-508) · [Fracture](physics.md#item-509) · [Debris](physics.md#item-513)

**[Bring a character model to life](rig.md)**

[Keyframe animation](rig.md#item-359) · [Motion capture (mocap)](rig.md#item-360) · [Skeletal Animation](rig.md#item-477) · [Control Rig](rig.md#item-478) · [Skinning and bone weights](rig.md#item-361) · [GPU skinning](rig.md#item-362) · [Vertex animation textures (VAT)](rig.md#item-363) · [Retargeting](rig.md#item-500) · [Animation budget allocator](rig.md#item-365)

**[Plant feet and connect movements](feet.md)**

[IK (Inverse Kinematics)](feet.md#item-479) · [Full-Body IK](feet.md#item-480) · [Foot IK / Foot Placement](feet.md#item-481) · [Root Motion](feet.md#item-486) · [Motion Warping](feet.md#item-487) · [Procedural Animation](feet.md#item-488) · [Motion Matching](feet.md#item-482) · [Animation Blending](feet.md#item-483) · [Blend Spaces](feet.md#item-484) · [State Machines](feet.md#item-485) · [Additive Animation](feet.md#item-489) · [Inertialization](feet.md#item-366) · [Animation events / notifies](feet.md#item-364)

**[Make faces, hair and clothing react](personality.md)**

[Facial Animation](personality.md#item-495) · [Blend Shapes / Morph Targets](personality.md#item-496) · [Eye Shading](personality.md#item-497) · [Skin Shading](personality.md#item-498) · [Hair / Groom](personality.md#item-493) · [Strand Hair](personality.md#item-494) · [Cloth Simulation](personality.md#item-492) · [Secondary Motion](personality.md#item-499) · [Ragdoll](personality.md#item-490) · [Physical Animation](personality.md#item-491)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)
