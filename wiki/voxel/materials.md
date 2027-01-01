[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make blocks, water and grass look natural

Keep the block positions fixed. Inspect the scale of the stonework, the highlight on the steps and the joins between panes. Watch the grass as you back away.

## On this page

[Vary the color of each brick](#item-602) · [Keep stonework at block scale](#item-606) · [Connect flowing water](#item-607)

[Procedural per-block color variation](#item-602) · [Shader-based edge bevels](#item-603) · [Connected block textures](#item-604) · [Voxel material transitions](#item-605) · [Greedy mesh texture repetition](#item-606) · [Voxel water surface meshing](#item-607) · [Alpha-coverage-preserving mipmaps](#item-619)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-602"></a>

## Procedural per-block color variation

**In short** — A small calculation turns a block position into a repeatable color choice, so the renderer needs no stored color for each block.

![Procedural per-block color variation. A, left — The same terracotta tone repeats across the façade. B, right — The wall keeps its large rectangles while each brick gets a stable shade.](../../comparisons/602.png)

<!-- capture 602 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/602.tsv)

| A · Uniform merged wall | B · Shader-tinted merged wall |
| --- | --- |
| The same terracotta tone repeats across the façade. | The wall keeps its large rectangles while each brick gets a stable shade. |

Look between the two lamps. Both views merge the wall, but the right shader picks a tint from each brick’s world coordinates. A separate GPU draw test compares pre-tinted unit faces with shader tint on merged faces. Its counts cover front-facing brick only. CPU tinting and uploads are outside the timer.

| Measurement | A | B |
| --- | ---: | ---: |
| Wall tint levels (levels) | 1 | 17 |
| Scene draw (µs) · median of 51 | 12.288 | 12.288 |
| Split vs merged wall (quads) | 170 | 11 |
| Split tint vs shader (µs) · median of 51 | 12.288 | 12.288 |
| Scene triangles (triangles) | 9,490 | 9,490 |

`./capture --play 602` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://jcgt.org/published/0009/03/02/) · [↑ All options](#on-this-page)

<a name="item-603"></a>

## Shader-based edge bevels

**In short** — A shader bevel changes how light reflects near a corner while leaving its outline and collision shape square.

![Shader-based edge bevels. A, left — Lighting changes abruptly where two faces meet. B, right — Narrow highlights follow the exposed rims while adjoining flat tiles stay flush.](../../comparisons/603.png)

<!-- capture 603 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/603.tsv)

| A · Flat face normals | B · Beveled edge normals |
| --- | --- |
| Lighting changes abruptly where two faces meet. | Narrow highlights follow the exposed rims while adjoining flat tiles stay flush. |

Follow the stair treads and the tops of the four pillars. The right shader tilts the surface normal near exposed edges. The same geometry is lit on both sides. The count includes exposed edges hidden from the camera and excludes lamps.

| Measurement | A | B |
| --- | ---: | ---: |
| Beveled edge spans (spans) | 0 | 1,344 |
| Scene draw (µs) · median of 51 | 12.288 | 13.312 |
| Scene triangles (triangles) | 7,516 | 7,516 |

`./capture --play 603` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://docs.blender.org/manual/en/latest/render/shader_nodes/input/bevel.html) · [↑ All options](#on-this-page)

<a name="item-604"></a>

## Connected block textures

**In short** — Connected textures choose which details to draw on a block by looking at the material of its neighbors.

![Connected block textures. A, left — Each square has four dark borders and its own gold trim. B, right — Only exposed edges carry trim, so the reflection crosses the entire window.](../../comparisons/604.png)

<!-- capture 604 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/604.tsv)

| A · Frame every pane | B · Frame the perimeter |
| --- | --- |
| Each square has four dark borders and its own gold trim. | Only exposed edges carry trim, so the reflection crosses the entire window. |

Trace the gold trim around the center window. Each pane checks for matching glass above, below and on both sides. The four neighbor flags are baked before drawing. This compares opaque pane artwork and excludes transparency sorting.

| Measurement | A | B |
| --- | ---: | ---: |
| Frame segments (edges) | 444 | 82 |
| Scene draw (µs) · median of 51 | 11.264 | 12.288 |
| Scene triangles (triangles) | 9,660 | 9,660 |

`./capture --play 604` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://excaliburjs.com/blog/Autotiling%20Technique/) · [↑ All options](#on-this-page)

<a name="item-605"></a>

## Voxel material transitions

**In short** — A material transition mixes the appearance of neighboring surfaces without changing which blocks occupy the ground.

![Voxel material transitions. A, left — The path follows the square boundaries of the dirt cells. B, right — Grass and dirt overlap in a speckled strip along the path.](../../comparisons/605.png)

<!-- capture 605 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/605.tsv)

| A · Hard grass and dirt edges | B · Blended path edges |
| --- | --- |
| The path follows the square boundaries of the dirt cells. | Grass and dirt overlap in a speckled strip along the path. |

Look at the fork in the path. On the right each corner takes a dirt weight from up to four adjacent cells and the shader blends across the face. The terrain grid stays fixed. Mixed corners count each face separately, even when neighboring faces meet at the same position.

| Measurement | A | B |
| --- | ---: | ---: |
| Mixed face corners (corners) | 0 | 660 |
| Scene draw (µs) · median of 51 | 10.24 | 10.24 |
| Scene triangles (triangles) | 9,120 | 9,120 |

`./capture --play 605` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://catlikecoding.com/unity/tutorials/rendering/part-3/) · [↑ All options](#on-this-page)

<a name="item-606"></a>

## Greedy mesh texture repetition

**In short** — Greedy meshing joins adjacent faces into larger rectangles. Scaling texture coordinates by each rectangle’s block dimensions keeps the pattern at its original size.

![Greedy mesh texture repetition. A, left — One enlarged pattern stretches across the long wall. B, right — Small stones keep their scale as the wall spans many blocks.](../../comparisons/606.png)

<!-- capture 606 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/606.tsv)

| A · Stretch across each quad | B · Repeat at block scale |
| --- | --- |
| One enlarged pattern stretches across the long wall. | Small stones keep their scale as the wall spans many blocks. |

Count the masonry courses between the lamps. The same tile covers each merged rectangle once on the left and once per block on the right. Both draws use the same two merged front rectangles and a standalone 32 × 32 texture. Tile counts cover front-facing masonry.

| Measurement | A | B |
| --- | ---: | ---: |
| Front tile copies (tiles) | 2 | 180 |
| Scene draw (µs) · median of 51 | 14.336 | 14.336 |
| Scene triangles (triangles) | 10,300 | 10,300 |

`./capture --play 606` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://0fps.net/2013/07/09/texture-atlases-wrapping-and-mip-mapping/) · [↑ All options](#on-this-page)

<a name="item-607"></a>

## Voxel water surface meshing

**In short** — Water meshing converts a grid of fill levels into a visible surface. Sharing corner heights lets adjoining cells meet on a slope.

![Voxel water surface meshing. A, left — Vertical faces close the gaps between unequal levels. B, right — Sloping triangles meet directly and reflect light along the rapids.](../../comparisons/607.png)

<!-- capture 607 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/607.tsv)

| A · Flat column tops | B · Shared water corners |
| --- | --- |
| Vertical faces close the gaps between unequal levels. | Sloping triangles meet directly and reflect light along the rapids. |

Follow the dark steps across the stream. On the right neighboring columns share corner heights averaged from the wet cells touching each corner. The same fixed quarter-block levels feed both meshes. CPU timing covers water construction and GPU timing covers the complete scene. No fluid simulation runs.

| Measurement | A | B |
| --- | ---: | ---: |
| Internal step faces (faces) | 481 | 0 |
| Water mesh (µs) · median of 51 | 27.351 | 17.763 |
| Scene draw (µs) · median of 51 | 11.264 | 10.24 |
| Scene triangles (triangles) | 12,946 | 11,984 |

`./capture --play 607` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/materials.cpp) · [Further reading](https://voxel-tools.readthedocs.io/en/latest/blocky_terrain/) · [↑ All options](#on-this-page)

<a name="item-619"></a>

## Alpha-coverage-preserving mipmaps

**In short** — A mipmap is a smaller copy of a texture. Rescaling its opacity values helps the same fraction of the texture pass the visibility test.

[![Alpha-coverage-preserving mipmaps. A, left — Thin blades vanish from the smaller textures, leaving gaps near the fence. B, right — More blades survive the cutoff and the grass stays fuller.](../../comparisons/previews/619.png)](../../comparisons/619.gif)

<!-- capture 619 -->
**Gameplay** · [Watch the GIF](../../comparisons/619.gif) · [Measurements (TSV)](../../comparisons/measurements/619.tsv)

| A · Average alpha | B · Rescale alpha per level |
| --- | --- |
| Thin blades vanish from the smaller textures, leaving gaps near the fence. | More blades survive the cutoff and the grass stays fuller. |

Watch the grass beside the path near the fence as the camera backs away. Coverage counts texture samples with alpha at least 0.5. The CPU builds all levels from a 128×128 mask. GPU time covers a mid-distance frame with nearest mip sampling. Coarse levels can still change blade shapes.

| Measurement | A | B |
| --- | ---: | ---: |
| 16×16 coverage (%) | 0 | 16.016 |
| Source coverage (%) | 15.656 | 15.656 |
| Build mip chain (µs) · median of 51 | 8.765 | 32.275 |
| Scene + cutouts (µs) · median of 51 | 10.24 | 10.24 |

`./capture --play 619` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/effects.cpp) · [Further reading](https://www.ludicon.com/castano/blog/articles/computing-alpha-mipmaps/) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
