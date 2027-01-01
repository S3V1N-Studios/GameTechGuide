[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give block worlds light and depth

Check the base of a shaded column, then follow the glow from a lamp around a wall. For outdoor shadows, watch the moving camera. A still image can hide a crawling edge.

## On this page

[Shade recessed corners](#item-598) · [Spread light through openings](#item-599) · [Steady moving shadows](#item-618)

[Vertex-based voxel ambient occlusion](#item-598) · [Flood-fill voxel lighting](#item-599) · [Colored block lighting](#item-600) · [Directional voxel skylighting](#item-601) · [Stabilized shadow cascades](#item-618)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-598"></a>

## Vertex-based voxel ambient occlusion

**In short** — Vertex ambient occlusion estimates how much nearby blocks shade each corner. The renderer blends those corner values across the face.

![Vertex-based voxel ambient occlusion. A, left — Every corner of a face starts equally bright. B, right — Recessed corners darken while exposed edges stay bright.](../../comparisons/598.png)

<!-- capture 598 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/598.tsv)

| A · Flat face shading | B · Corner occlusion |
| --- | --- |
| Every corner of a face starts equally bright. | Recessed corners darken while exposed edges stay bright. |

Inspect the base of each column and the seams under the arches. CPU time includes shading and triangulating the same exposed faces. Each quad contributes four corners before triangulation.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh shading (ms) · median of 51 | 0.217 | 0.347 |
| Shaded corners (corners) | 0 | 4,888 |

`./capture --play 598` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/lighting.cpp) · [Further reading](https://0fps.net/2013/07/03/ambient-occlusion-for-minecraft-like-worlds/) · [↑ All options](#on-this-page)

<a name="item-599"></a>

## Flood-fill voxel lighting

**In short** — Flood fill spreads light from a source into neighboring cells. An opaque block forces light to take a longer path or stops it entirely.

![Flood-fill voxel lighting. A, left — Light crosses solid stone and brightens the front wall. B, right — Light reaches the courtyard through openings and weakens as it bends around pillars.](../../comparisons/599.png)

<!-- capture 599 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/599.tsv)

| A · Spread through all cells | B · Spread through air only |
| --- | --- |
| Light crosses solid stone and brightens the front wall. | Light reaches the courtyard through openings and weakens as it bends around pillars. |

Follow the glow from the three lamps onto the low walls in front of them. CPU time covers a fresh six-neighbor flood from three lamps. Both sides lose one level per step. Lit air counts only empty cells.

| Measurement | A | B |
| --- | ---: | ---: |
| Light spread (µs) · median of 51 | 70.559 | 53.536 |
| Lit air (cells) | 6,586 | 5,674 |

`./capture --play 599` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/lighting.cpp) · [Further reading](https://0fps.net/2018/02/21/voxel-lighting/) · [↑ All options](#on-this-page)

<a name="item-600"></a>

## Colored block lighting

**In short** — Colored block lighting stores red, green and blue light levels separately at each cell. Each channel keeps the strongest value that reaches it.

![Colored block lighting. A, left — The lamps retain their colors but share one brightness value per cell. B, right — Each lamp tints nearby tile and stone. The strongest tint appears near each source.](../../comparisons/600.png)

<!-- capture 600 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/600.tsv)

| A · One brightness channel | B · Three RGB channels |
| --- | --- |
| The lamps retain their colors but share one brightness value per cell. | Each lamp tints nearby tile and stone. The strongest tint appears near each source. |

Compare the floor tiles below the orange, violet and cyan lamps. CPU time covers one scalar flood versus three channel floods with identical peak brightness. Tinted air counts cells with unequal channel values.

| Measurement | A | B |
| --- | ---: | ---: |
| Light spread (µs) · median of 51 | 85.11 | 141.339 |
| Tinted air (cells) | 0 | 8,197 |

`./capture --play 600` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/lighting.cpp) · [Further reading](https://0fps.net/2018/02/21/voxel-lighting/) · [↑ All options](#on-this-page)

<a name="item-601"></a>

## Directional voxel skylighting

**In short** — Directional skylighting tracks which directions have an unobstructed path to the sky. Blending these values makes shade depend on the angle of incoming light.

![Directional voxel skylighting. A, left — Only blocks directly above a cell can shade it. B, right — Light from the upper left shifts the strongest shadows to the right.](../../comparisons/601.png)

<!-- capture 601 -->
**Gameplay** · [Measurements (TSV)](../../comparisons/measurements/601.tsv)

| A · Overhead sky | B · Overhead and angled sky |
| --- | --- |
| Only blocks directly above a cell can shade it. | Light from the upper left shifts the strongest shadows to the right. |

Trace the shadows of the elevated beams across the tiled floor. CPU time covers one or two sky sweeps. Blocked rays count air cells hidden from the dominant direction. The angled pass contributes 80% on the right.

| Measurement | A | B |
| --- | ---: | ---: |
| Sky sweep (µs) · median of 51 | 26.973 | 53.854 |
| Blocked rays (cells) | 1,908 | 5,826 |

`./capture --play 601` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/lighting.cpp) · [Further reading](https://0fps.net/2018/02/21/voxel-lighting/) · [↑ All options](#on-this-page)

<a name="item-618"></a>

## Stabilized shadow cascades

**In short** — Shadow cascades split the view by distance. Moving each map in whole shadow pixels keeps the same points on the ground lined up with its samples.

[![Stabilized shadow cascades. A, left — The stair steps along the shadow edge crawl across the sand. B, right — The edge keeps its shape as the camera moves.](../../comparisons/previews/618.png)](../../comparisons/618.gif)

<!-- capture 618 -->
**Gameplay** · [Watch the GIF](../../comparisons/618.gif) · [Measurements (TSV)](../../comparisons/measurements/618.tsv)

| A · Continuous shadow movement | B · Snap each shadow map |
| --- | --- |
| The stair steps along the shadow edge crawl across the sand. | The edge keeps its shape as the camera moves. |

Watch where the diagonal tree shadow crosses the sandy path as the camera slides sideways. Two 128×128 maps cover the near and far ground. After undoing the whole-pixel pan, the test counts pixels whose green channel changes by more than 35 out of 255 in the central 552 columns. GPU timing covers both maps and shading at mid-pan.

| Measurement | A | B |
| --- | ---: | ---: |
| Changed pixels (px/frame) | 1,774.957 | 0 |
| Shadow maps + shading (µs) · median of 51 | 30.72 | 30.72 |

`./capture --play 618` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/effects.cpp) · [Further reading](https://learn.microsoft.com/en-us/windows/win32/dxtecharts/common-techniques-to-improve-shadow-depth-maps#moving-the-light-in-texel-sized-increments) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
