[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Bring wind and weather into the level

**Try this.** Watch grass, rain and branches in one gust. Make their directions agree. Let wet stone keep its shine briefly after rain stops.

## On this page

**Try first** · [Make rain visible](#item-181) — Rain / Snow Particles

**If the problem persists** · [Trees stand still in the wind](#item-182) — Wind System

**Go deeper** · [Bend branches around their joints](#item-199) — Pivot Painter

[Weather System](#item-180) · [Rain / Snow Particles](#item-181) · [Wind System](#item-182) · [Foliage Wind Animation](#item-197) · [Vertex Wind](#item-198) · [Pivot Painter](#item-199) · [Grass Interaction](#item-201) · [Wet Surfaces](#item-195)

<a name="item-180"></a>

## Weather System

**In short** — Links weather effects so the sky dims and distant objects fade as rain moves in.

[![Weather System. A, left — The harbor stays bright and clear. B, right — Sunlight dims, rain starts and the far shore fades into mist.](../../comparisons/previews/180.png)](../../comparisons/180.gif)

<!-- capture 180 -->
**Gameplay** · [Watch the GIF](../../comparisons/180.gif)

| A · Clear harbor | B · Storm moving in |
| --- | --- |
| The harbor stays bright and clear. | Sunlight dims, rain starts and the far shore fades into mist. |

Follow the distant lighthouse as more drops cross the foreground. One storm setting controls sunlight, rain and visibility.

`./capture --play 180` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#weather-system) · [↑ All options](#on-this-page)

<a name="item-181"></a>

## Rain / Snow Particles

**In short** — Animate lots of little streaks or flakes around the camera to show precipitation.

[![Rain / Snow Particles. A, left — The dark doorway stays dry in both parts. B, right — Rain streaks give way to slower drifting snowflakes.](../../comparisons/previews/181.png)](../../comparisons/181.gif)

<!-- capture 181 -->
**Gameplay** · [Watch the GIF](../../comparisons/181.gif)

| A · Dry doorway | B · Rain followed by snow |
| --- | --- |
| The dark doorway stays dry in both parts. | Rain streaks give way to slower drifting snowflakes. |

Watch the shapes crossing the doorway when the label changes from rain to snow. The same moving particles change shape, speed and drift for the snow example.

`./capture --play 181` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rain-snow-particles) · [↑ All options](#on-this-page)

<a name="item-182"></a>

## Wind System

**In short** — Shares wind direction and strength across grass, smoke and other moving things.

[![Wind System. A, left — The grass, flag and smoke change direction separately. B, right — The grass, flag and smoke lean with the same gust.](../../comparisons/previews/182.png)](../../comparisons/182.gif)

<!-- capture 182 -->
**Teaching model** · [Watch the GIF](../../comparisons/182.gif)

| A · Independent motion | B · One shared gust |
| --- | --- |
| The grass, flag and smoke change direction separately. | The grass, flag and smoke lean with the same gust. |

When the arrow reverses, compare the blade tips with the flag and smoke. One changing wind value drives three simplified motions.

`./capture --play 182` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#wind-system) · [↑ All options](#on-this-page)

<a name="item-197"></a>

## Foliage Wind Animation

**In short** — Makes plants sway with the breeze so a forest moves in waves.

[![Foliage Wind Animation. A, left — The courier crosses clumps that stay upright. B, right — A gust bends successive clumps from left to right.](../../comparisons/previews/197.png)](../../comparisons/197.gif)

<!-- capture 197 -->
**Gameplay** · [Watch the GIF](../../comparisons/197.gif)

| A · Still clumps | B · Traveling gust |
| --- | --- |
| The courier crosses clumps that stay upright. | A gust bends successive clumps from left to right. |

Follow the bending tips from left to right as the gust passes the courier. The gust is a moving band of vertex offsets and follows the same path on every replay.

`./capture --play 197` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#foliage-wind-animation) · [↑ All options](#on-this-page)

<a name="item-198"></a>

## Vertex Wind

**In short** — Moves points on a plant model as it’s drawn, bending the tips while keeping roots still.

[![Vertex Wind. A, left — All three gold dots hold their positions. B, right — The tip swings farthest while the root stays pinned.](../../comparisons/previews/198.png)](../../comparisons/198.gif)

<!-- capture 198 -->
**Gameplay** · [Watch the GIF](../../comparisons/198.gif)

| A · Rigid blade | B · Wind bends the tip |
| --- | --- |
| All three gold dots hold their positions. | The tip swings farthest while the root stays pinned. |

Compare the travel of the middle dot with the dots at the tip and root. The dots mark three vertices on one blade and use the same height-based bend as the mesh.

`./capture --play 198` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#vertex-wind) · [↑ All options](#on-this-page)

<a name="item-199"></a>

## Pivot Painter

**In short** — Stores the hinges of a plant’s branches and their connections in a texture. A twig can follow its branch and bend on its own.

[![Pivot Painter. A, left — The whole crown swings around the trunk base. B, right — The smaller branch inherits its parent’s bend and adds its own.](../../comparisons/previews/199.png)](../../comparisons/199.gif)

<!-- capture 199 -->
**Teaching model** · [Watch the GIF](../../comparisons/199.gif)

| A · One rigid tree | B · Nested branch hinges |
| --- | --- |
| The whole crown swings around the trunk base. | The smaller branch inherits its parent’s bend and adds its own. |

Follow the branch from hinge 1 to hinge 2 as the wind reverses. This model reads hinge offsets and parent links from an image on the CPU to illustrate Pivot Painter.

`./capture --play 199` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pivot-painter) · [↑ All options](#on-this-page)

<a name="item-201"></a>

## Grass Interaction

**In short** — Lets blades bend around a passing character or tire and spring back later.

[![Grass Interaction. A, left — The boots pass through upright blades. B, right — Clumps fold away and rise again in the courier’s wake.](../../comparisons/previews/201.png)](../../comparisons/201.gif)

<!-- capture 201 -->
**Gameplay** · [Watch the GIF](../../comparisons/201.gif)

| A · Grass clips through boots | B · Grass bends and recovers |
| --- | --- |
| The boots pass through upright blades. | Clumps fold away and rise again in the courier’s wake. |

Watch the gap behind the boots close after the courier leaves the frame. The shader uses a short trail of positions to imitate bending and springing back.

`./capture --play 201` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/water.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#grass-interaction) · [↑ All options](#on-this-page)

<a name="item-195"></a>

## Wet Surfaces

**In short** — Make soaked objects look darker or shinier, like rocks just above the waterline.

![Wet Surfaces. A, left — The rock has a dull surface down to the water. B, right — The lower band darkens and reflects more light.](../../comparisons/195.png)

<!-- capture 195 -->
**Gameplay**

| A · Dry rock | B · Wet band above the water |
| --- | --- |
| The rock has a dull surface down to the water. | The lower band darkens and reflects more light. |

Compare the face just above the blue water with the top of the rock. A height mask changes the color and roughness of the same rock.

`./capture --play 195` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#wet-surfaces) · [↑ All options](#on-this-page)

---

[← Make mist, haze and light beams](fog.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Fill the landscape with life →](plants.md)
