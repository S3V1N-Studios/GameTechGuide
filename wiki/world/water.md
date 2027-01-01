[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make rivers and oceans move

**Try this.** Drop an object beside a shoreline. Try ripples for a small splash, a current for a river and waves for an open coast.

## On this page

**Try first** · [Give open water a rhythm](#item-186) — Gerstner Waves

**If the problem persists** · [Add ripples around contact](#item-196) — Ripples

**Go deeper** · [Let objects ride the waves](#item-367) — Buoyancy

[FFT Ocean](#item-185) · [Gerstner Waves](#item-186) · [Foam](#item-190) · [Shoreline Waves](#item-191) · [Flow Maps](#item-192) · [Ripples](#item-196) · [Shallow-water simulation](#item-368) · [Buoyancy](#item-367) · [Fluid Simulation](#item-506)

<a name="item-185"></a>

## FFT Ocean

**In short** — A fast Fourier transform turns a mix of waves of different sizes and directions into a map of the ocean’s height.

[![FFT Ocean. A, left — One pair of bright dots makes a repeating swell. B, right — More wave directions break up the long crests.](../../comparisons/previews/185.png)](../../comparisons/185.gif)

<!-- capture 185 -->
**Gameplay** · [Watch the GIF](../../comparisons/185.gif)

| A · One regular swell | B · Many crossing waves |
| --- | --- |
| One pair of bright dots makes a repeating swell. | More wave directions break up the long crests. |

Compare the dots in the spectrum with the ridges passing across the foreground. Both seas use a 32 by 32 inverse fast Fourier transform to turn different sets of waves into water heights.

`./capture --play 185` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fft-ocean) · [↑ All options](#on-this-page)

<a name="item-186"></a>

## Gerstner Waves

**In short** — Move points on the water in loops to create rolling waves with sharper crests.

[![Gerstner Waves. A, left — The float stays at the same height beside the striped post. B, right — The float follows a looping path as a steep crest passes.](../../comparisons/previews/186.png)](../../comparisons/186.gif)

<!-- capture 186 -->
**Gameplay** · [Watch the GIF](../../comparisons/186.gif)

| A · Flat water | B · Rolling crests |
| --- | --- |
| The float stays at the same height beside the striped post. | The float follows a looping path as a steep crest passes. |

Compare the white band on the float with the fixed marks on the post. The marker rides one moving surface point directly, without simulating its weight.

`./capture --play 186` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gerstner-waves) · [↑ All options](#on-this-page)

<a name="item-190"></a>

## Foam

**In short** — Adds pale bubbles where waves break or water churns around obstacles.

[![Foam. A, left — Water meets the rock along a clean edge. B, right — Broken lines of bubbles brighten and fade beside the rock.](../../comparisons/previews/190.png)](../../comparisons/190.gif)

<!-- capture 190 -->
**Gameplay** · [Watch the GIF](../../comparisons/190.gif)

| A · Clean rock edge | B · Bubbles along the edge |
| --- | --- |
| Water meets the rock along a clean edge. | Broken lines of bubbles brighten and fade beside the rock. |

Trace the narrow band around the base as the bright cells change shape. The shader uses a circular outline to place fading cells around the base of this rock.

`./capture --play 190` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#foam) · [↑ All options](#on-this-page)

<a name="item-191"></a>

## Shoreline Waves

**In short** — Waves slow down in shallow water, so their crests crowd together. Near the beach they can steepen and break.

[![Shoreline Waves. A, left — Waves travel over a flat bed until the visible sand cuts them off. B, right — Crests bunch up near the beach and foamy water runs up the slope.](../../comparisons/previews/191.png)](../../comparisons/191.gif)

<!-- capture 191 -->
**Gameplay** · [Watch the GIF](../../comparisons/191.gif)

| A · Constant water depth | B · Waves slow in the shallows |
| --- | --- |
| Waves travel over a flat bed until the visible sand cuts them off. | Crests bunch up near the beach and foamy water runs up the slope. |

Watch how the spacing changes as each crest reaches the sloping beach on the right. A shallow-water solver tracks depth and flow along one line toward the beach, so the waves travel straight across the scene.

`./capture --play 191` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shoreline-waves) · [↑ All options](#on-this-page)

<a name="item-192"></a>

## Flow Maps

**In short** — A flow map stores a direction at each point on a surface. The game follows those directions to move water around obstacles.

[![Flow Maps. A, left — The arrows point straight across and streaks pass behind the rock. B, right — The arrows tilt and the streaks split around the rock.](../../comparisons/previews/192.png)](../../comparisons/192.gif)

<!-- capture 192 -->
**Gameplay** · [Watch the GIF](../../comparisons/192.gif)

| A · Straight current | B · Flow map around the rock |
| --- | --- |
| The arrows point straight across and streaks pass behind the rock. | The arrows tilt and the streaks split around the rock. |

Follow streaks from the left past the two arrows just upstream of the rock. Both arrows and streaks read a two-channel direction texture generated for this obstacle.

`./capture --play 192` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#flow-maps) · [↑ All options](#on-this-page)

<a name="item-196"></a>

## Ripples

**In short** — Send little waves outward from a splash, a footstep or a raindrop.

[![Ripples. A, left — The drop lands and the water stays smooth. B, right — Rings spread out from the landing point and fade.](../../comparisons/previews/196.png)](../../comparisons/196.gif)

<!-- capture 196 -->
**Gameplay** · [Watch the GIF](../../comparisons/196.gif)

| A · Still after impact | B · Rings after impact |
| --- | --- |
| The drop lands and the water stays smooth. | Rings spread out from the landing point and fade. |

Watch the drop hit the center, then follow the leading ring toward the buoy. The shader draws a fading wave pattern from one impact without moving the buoy.

`./capture --play 196` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ripples) · [↑ All options](#on-this-page)

<a name="item-368"></a>

## Shallow-water simulation

**In short** — Updates water height and flow across a grid so splashes can spread and waves can bend around obstacles.

[![Shallow-water simulation. A, left — A bright patch fades where the splash landed. B, right — The wave splits around the post and meets on the far side.](../../comparisons/previews/368.png)](../../comparisons/368.gif)

<!-- capture 368 -->
**Gameplay** · [Watch the GIF](../../comparisons/368.gif)

| A · Local splash | B · Water flows between cells |
| --- | --- |
| A bright patch fades where the splash landed. | The wave splits around the post and meets on the far side. |

Follow the light and dark height cells around the gold post. The grid uses linear shallow water equations with a solid post and reflecting pool edges.

`./capture --play 368` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-367"></a>

## Buoyancy

**In short** — Water pushes upward on the submerged part of an object. That lift can balance the object’s weight and let it bob with the waves.

[![Buoyancy. A, left — The striped float drops beneath the waves. B, right — The float rises, tips and rights itself as crests pass.](../../comparisons/previews/367.png)](../../comparisons/367.gif)

<!-- capture 367 -->
**Gameplay** · [Watch the GIF](../../comparisons/367.gif)

| A · No buoyant lift | B · Buoyant lift |
| --- | --- |
| The striped float drops beneath the waves. | The float rises, tips and rights itself as crests pass. |

Track the white stripe against the fixed post after the first dip. Both floats experience gravity and water drag. The second also feels the weight of the water it displaces pushing upward.

`./capture --play 367` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-506"></a>

## Fluid Simulation

**In short** — Calculates how a liquid or gas moves, such as how a stream splits around a post and joins again downstream.

[![Fluid Simulation. A, left — Particles travel through the post on straight paths. B, right — The flow divides and rejoins as the post moves.](../../comparisons/previews/506.png)](../../comparisons/506.gif)

<!-- capture 506 -->
**Gameplay** · [Watch the GIF](../../comparisons/506.gif)

| A · Scripted straight stream | B · Flow around the post |
| --- | --- |
| Particles travel through the post on straight paths. | The flow divides and rejoins as the post moves. |

Watch the stream at the gold rim as the post moves toward the lower bank. A two-dimensional solver moves fluid through a grid and adjusts pressure to keep it out of the moving post.

`./capture --play 506` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#fluid-simulation) · [↑ All options](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview)

---

[← Fill the landscape with life](plants.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Show depth, reflections and light in water →](underwater.md)
