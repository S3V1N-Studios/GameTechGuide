[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give flat stone a rough surface

**Try this.** Look straight at a wall, then along its edge. If the outline must change, choose real geometry. For tiny bumps, change how light hits it.

## On this page

[Normal Maps](#item-97) · [Detail Normal Maps](#item-98) · [Height Maps](#item-100) · [Parallax Occlusion Mapping (POM)](#item-101) · [Displacement](#item-102) · [Tessellation](#item-103) · [Micro-Displacement](#item-104) · [Detail Textures](#item-121)

<a name="item-97"></a>

## Normal Maps

**In short** — Change how light hits each spot to fake bumps without adding triangles or changing the outline.

![Normal Maps screenshot. Without on the left, with on the right.](../../comparisons/097.png)

<!-- capture 097 -->
**Game capture** · [Replay 97](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

Compare [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) · [Displacement](../../wiki/surfaces/depth.md#item-102) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#normal-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-98"></a>

## Detail Normal Maps

**In short** — Add a second layer of tiny bumps, like leather grain that becomes visible close up.

![Detail Normal Maps screenshot. Without on the left, with on the right.](../../comparisons/098.png)

<!-- capture 098 -->
**Game capture** · [Replay 98](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-normal-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-100"></a>

## Height Maps

**In short** — Store high and low spots as shades of gray, like a tiny terrain map for a brick wall.

![Height Maps screenshot. Without on the left, with on the right.](../../comparisons/100.png)

<!-- capture 100 -->
**Game capture** · [Replay 100](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#height-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-101"></a>

## Parallax Occlusion Mapping (POM)

**In short** — Shifts the visible texture as you look sideways to fake deep cracks while the outer shape stays flat.

![Parallax Occlusion Mapping (POM) GIF. Without on the left, with on the right.](../../comparisons/101.gif)

<!-- capture 101 -->
**Game capture** · [Replay 101](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Follow the raised pattern as the view changes.
<!-- /capture -->

Compare [Normal Maps](../../wiki/surfaces/depth.md#item-97) · [Displacement](../../wiki/surfaces/depth.md#item-102) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#parallax-occlusion-mapping-pom) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-102"></a>

## Displacement

**In short** — Moves the actual surface, so raised stones can change a wall’s outline.

![Displacement screenshot. Without on the left, with on the right.](../../comparisons/102.png)

<!-- capture 102 -->
**Game capture** · [Replay 102](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Check the slab’s silhouette. The tessellation case changes the grid density before applying the same displacement.
<!-- /capture -->

Compare [Normal Maps](../../wiki/surfaces/depth.md#item-97) · [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#displacement) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-103"></a>

## Tessellation

**In short** — Divides big triangles into smaller ones so a surface can bend or take on extra detail.

![Tessellation screenshot. Without on the left, with on the right.](../../comparisons/103.png)

<!-- capture 103 -->
**Game capture** · [Replay 103](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Check the slab’s silhouette. The tessellation case changes the grid density before applying the same displacement.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tessellation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-104"></a>

## Micro-Displacement

**In short** — Moves very small pieces of geometry to give details like gravel real shape.

![Micro-Displacement screenshot. Without on the left, with on the right.](../../comparisons/104.png)

<!-- capture 104 -->
**Game capture** · [Replay 104](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Check the slab’s silhouette. The tessellation case changes the grid density before applying the same displacement.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#micro-displacement) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-121"></a>

## Detail Textures

**In short** — Overlay fine patterns, like concrete pores, so close-ups stay sharp.

![Detail Textures screenshot. Without on the left, with on the right.](../../comparisons/121.png)

<!-- capture 121 -->
**Game capture** · [Replay 121](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-textures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Make metal, plastic and chalk look different](finish.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Make paint, cloth, skin and glass believable →](coatings.md)
