[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give flat stone a rough surface

**Try this.** Look straight at a wall, then along its edge. If the outline must change, choose real geometry. For tiny bumps, change how light hits it.

## On this page

**Try first** · [Flat stone needs bumps](#item-97) — Normal Maps

**If the problem persists** · [The pattern should shift as you move](#item-101) — Parallax Occlusion Mapping (POM)

**Go deeper** · [Change the actual outline](#item-102) — Displacement

[Normal Maps](#item-97) · [Detail Normal Maps](#item-98) · [Height Maps](#item-100) · [Parallax Occlusion Mapping (POM)](#item-101) · [Displacement](#item-102) · [Tessellation](#item-103) · [Micro-Displacement](#item-104) · [Detail Textures](#item-121)

<a name="item-97"></a>

## Normal Maps

**In short** — Change how light hits each spot to fake bumps without adding triangles or changing the outline.

![Normal Maps. A, left — Light rolls smoothly across the sphere. B, right — A pattern of tilted surface directions makes the sphere look bumpy.](../../comparisons/097.png)

<!-- capture 097 -->
**Gameplay**

| A · Smooth normals | B · Tiled normal map |
| --- | --- |
| Light rolls smoothly across the sphere. | A pattern of tilted surface directions makes the sphere look bumpy. |

Follow the gold arc along the right edge and check whether the bumps cross it. Displacement can move the outline by moving vertices while this normal map changes only the shading.

`./capture --play 97` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) — Uses a height map to work out which parts of a texture you can see. A raised brick can hide a groove from a side angle even though the wall stays flat.
- [Displacement](../../wiki/surfaces/depth.md#item-102) — Moves points on a model to raise ridges or lower valleys, changing the surface and its outline.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#normal-maps) · [↑ All options](#on-this-page)

<a name="item-98"></a>

## Detail Normal Maps

**In short** — Add a fine pattern of bumps over larger ones so you can see grain in a close-up.

![Detail Normal Maps. A, left — Broad bumps bend the bright reflection. B, right — A second normal map breaks that same reflection into fine flecks.](../../comparisons/098.png)

<!-- capture 098 -->
**Gameplay**

| A · Large bumps | B · Extra grain in the highlight |
| --- | --- |
| Broad bumps bend the bright reflection. | A second normal map breaks that same reflection into fine flecks. |

Compare the bright spots on the teal surface at this close range. Both maps tilt the lighting direction while the surface stays flat.

`./capture --play 98` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-normal-maps) · [↑ All options](#on-this-page)

<a name="item-100"></a>

## Height Maps

**In short** — Store high and low spots as shades of gray, like a tiny terrain map for a brick wall.

![Height Maps. A, left — The gray map pushes every point forward equally. B, right — Light bricks rise farther than the dark joints.](../../comparisons/100.png)

<!-- capture 100 -->
**Gameplay**

| A · Uniform height | B · Bricks above the mortar |
| --- | --- |
| The gray map pushes every point forward equally. | Light bricks rise farther than the dark joints. |

On side B, match the bright shapes in the small map to the raised brick faces beside it. Vertex displacement reads this map while the surface normals and brick colors stay fixed.

`./capture --play 100` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#height-maps) · [↑ All options](#on-this-page)

<a name="item-101"></a>

## Parallax Occlusion Mapping (POM)

**In short** — Uses a height map to work out which parts of a texture you can see. A raised brick can hide a groove from a side angle even though the wall stays flat.

[![Parallax Occlusion Mapping (POM). A, left — The dark joint stays visible between the bricks. B, right — The near lip hides more of the groove as the view turns sideways.](../../comparisons/previews/101.png)](../../comparisons/101.gif)

<!-- capture 101 -->
**Gameplay** · [Watch the GIF](../../comparisons/101.gif)

| A · Flat brick texture | B · Parallax occlusion mapping |
| --- | --- |
| The dark joint stays visible between the bricks. | The near lip hides more of the groove as the view turns sideways. |

Track the vertical groove in the middle as the camera swings to the right. The shader searches a height map along the viewing ray and leaves the outer mesh flat.

`./capture --play 101` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

**Related choices**

- [Normal Maps](../../wiki/surfaces/depth.md#item-97) — Change how light hits each spot to fake bumps without adding triangles or changing the outline.
- [Displacement](../../wiki/surfaces/depth.md#item-102) — Moves points on a model to raise ridges or lower valleys, changing the surface and its outline.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#parallax-occlusion-mapping-pom) · [↑ All options](#on-this-page)

<a name="item-102"></a>

## Displacement

**In short** — Moves points on a model to raise ridges or lower valleys, changing the surface and its outline.

![Displacement. A, left — The slab has a straight top edge. B, right — Moving the mesh points raises ridges and lowers valleys.](../../comparisons/102.png)

<!-- capture 102 -->
**Gameplay**

| A · Flat slab | B · Displaced surface |
| --- | --- |
| The slab has a straight top edge. | Moving the mesh points raises ridges and lowers valleys. |

Trace the front edge in the gold side view and compare it with the outline above. The side view follows the front row of vertices in the actual mesh.

`./capture --play 102` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

**Related choices**

- [Normal Maps](../../wiki/surfaces/depth.md#item-97) — Change how light hits each spot to fake bumps without adding triangles or changing the outline.
- [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) — Uses a height map to work out which parts of a texture you can see. A raised brick can hide a groove from a side angle even though the wall stays flat.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#displacement) · [↑ All options](#on-this-page)

<a name="item-103"></a>

## Tessellation

**In short** — Divides big triangles into smaller ones so a surface can bend or take on extra detail.

![Tessellation. A, left — Long triangles flatten or miss parts of the wave. B, right — More closely spaced points follow the bends.](../../comparisons/103.png)

<!-- capture 103 -->
**Gameplay**

| A · Coarse triangle grid | B · Subdivided triangle grid |
| --- | --- |
| Long triangles flatten or miss parts of the wave. | More closely spaced points follow the bends. |

Compare the dark grid at the crests and the triangle count for each top surface. This demo subdivides the mesh before rendering and evaluates the same wave at every vertex.

`./capture --play 103` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tessellation) · [↑ All options](#on-this-page)

<a name="item-104"></a>

## Micro-Displacement

**In short** — Moves very small pieces of geometry to give details like gravel real shape.

![Micro-Displacement. A, left — The upper rim forms a smooth line. B, right — Tiny grains catch the low light and break the outline.](../../comparisons/104.png)

<!-- capture 104 -->
**Gameplay**

| A · Smooth rim | B · Raised grains |
| --- | --- |
| The upper rim forms a smooth line. | Tiny grains catch the low light and break the outline. |

Compare the far rim against the dark backdrop and use the one millimeter bar for scale. This magnified patch uses a dense mesh with one scene unit representing a millimeter.

`./capture --play 104` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#micro-displacement) · [↑ All options](#on-this-page)

<a name="item-121"></a>

## Detail Textures

**In short** — Overlay fine patterns, like concrete pores, so close-ups stay sharp.

[![Detail Textures. A, left — The concrete turns soft as the camera approaches. B, right — A fine layer keeps the pores visible up close.](../../comparisons/previews/121.png)](../../comparisons/121.gif)

<!-- capture 121 -->
**Gameplay** · [Watch the GIF](../../comparisons/121.gif)

| A · Base color only | B · Extra pore texture |
| --- | --- |
| The concrete turns soft as the camera approaches. | A fine layer keeps the pores visible up close. |

Wait for the camera to stop and compare the small pits inside the broad gray patches. A repeating detail layer adds contrast without increasing the base texture resolution.

`./capture --play 121` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-textures) · [↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Make metal, plastic and chalk look different](finish.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Make paint, cloth, skin and glass believable →](coatings.md)
