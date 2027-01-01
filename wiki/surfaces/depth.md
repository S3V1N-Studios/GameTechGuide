[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give flat stone a rough surface

**Try this.** Look straight at a wall, then along its edge. If the outline must change, choose real geometry. For tiny bumps, change how light hits it.

## On this page

[Normal Maps](#item-97) · [Detail Normal Maps](#item-98) · [Height Maps](#item-100) · [Parallax Occlusion Mapping (POM)](#item-101) · [Displacement](#item-102) · [Tessellation](#item-103) · [Micro-Displacement](#item-104) · [Detail Textures](#item-121)

<a name="item-97"></a>

## Normal Maps

**In short** — Change how light hits each spot to fake bumps without adding triangles or changing the outline.

![Normal Maps. Without — Flat bricks. With — Light catches raised edges.](../../comparisons/097.png)

<!-- capture 097 -->
*Illustration* · [Play example 97](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) · [Displacement](../../wiki/surfaces/depth.md#item-102) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#normal-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-98"></a>

## Detail Normal Maps

**In short** — Add a second layer of tiny bumps, like leather grain that becomes visible close up.

![Detail Normal Maps. Without — Only broad surface shapes. With — Tiny pits catch the light.](../../comparisons/098.png)

<!-- capture 098 -->
*Illustration* · [Play example 98](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-normal-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-100"></a>

## Height Maps

**In short** — Store high and low spots as shades of gray, like a tiny terrain map for a brick wall.

![Height Maps. Without — No height information. With — Light bars show taller spots.](../../comparisons/100.png)

<!-- capture 100 -->
*Illustration* · [Play example 100](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#height-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-101"></a>

## Parallax Occlusion Mapping (POM)

**In short** — Shifts the visible texture as you look sideways to fake deep cracks while the outer shape stays flat.

![Parallax Occlusion Mapping (POM). Without — Flat image. With — Deep grooves when viewed sideways.](../../comparisons/101.png)

<!-- capture 101 -->
*Illustration* · [Play example 101](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Normal Maps](../../wiki/surfaces/depth.md#item-97) · [Displacement](../../wiki/surfaces/depth.md#item-102) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#parallax-occlusion-mapping-pom) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-102"></a>

## Displacement

**In short** — Moves the actual surface, so raised stones can change a wall’s outline.

![Displacement. Without — Straight silhouette. With — Real ridges on the outline.](../../comparisons/102.png)

<!-- capture 102 -->
*Illustration* · [Play example 102](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Normal Maps](../../wiki/surfaces/depth.md#item-97) · [Parallax Occlusion Mapping (POM)](../../wiki/surfaces/depth.md#item-101) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#displacement) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-103"></a>

## Tessellation

**In short** — Divides big triangles into smaller ones so a surface can bend or take on extra detail.

![Tessellation. Without — Few surface points. With — Extra points follow the curve.](../../comparisons/103.png)

<!-- capture 103 -->
*Illustration* · [Play example 103](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tessellation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-104"></a>

## Micro-Displacement

**In short** — Moves very small pieces of geometry to give details like gravel real shape.

![Micro-Displacement. Without — Flat at close range. With — Small peaks break the outline.](../../comparisons/104.png)

<!-- capture 104 -->
*Illustration* · [Play example 104](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#micro-displacement) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-121"></a>

## Detail Textures

**In short** — Overlay fine patterns, like concrete pores, so close-ups stay sharp.

![Detail Textures. Without — Plain close-up. With — Fine stone grain.](../../comparisons/121.png)

<!-- capture 121 -->
*Illustration* · [Play example 121](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#detail-textures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Make metal, plastic and chalk look different](finish.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Make paint, cloth, skin and glass believable →](coatings.md)
