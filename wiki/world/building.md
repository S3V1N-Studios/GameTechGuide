[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Build places quickly and tell a story

**Try this.** Build one street from reusable pieces. Give each doorway a clue about who lives there. Check the route still reads in black and white.

## On this page

**Try first** · [Reuse walls and corners](#item-155) — Modular Assets

**If the problem persists** · [Update several buildings together](#item-548) — Level Instances

**Go deeper** · [Bend a path through the scene](#item-550) — Spline Tools

[Kitbashing](#item-154) · [Modular Assets](#item-155) · [Level Instances](#item-548) · [Data Layers](#item-547) · [Spline Tools](#item-550) · [Road Generation](#item-551) · [Set Dressing](#item-552) · [Environmental Storytelling](#item-553) · [Clutter / Props](#item-560) · [Color Scripting](#item-557)

<a name="item-154"></a>

## Kitbashing

**In short** — Builds a new object from existing models, like fitting a boiler and a chimney onto a boat hull to make a tugboat.

[![Kitbashing. A, left — A boiler and chimney hang above a boat hull. B, right — The same boiler and chimney fit together on deck.](../../comparisons/previews/154.png)](../../comparisons/154.gif)

<!-- capture 154 -->
**Gameplay** · [Watch the GIF](../../comparisons/154.gif)

| A · Separate parts | B · Parts assembled into a tugboat |
| --- | --- |
| A boiler and chimney hang above a boat hull. | The same boiler and chimney fit together on deck. |

Follow the yellow boiler down to the deck, then watch the striped chimney settle on top. Each part keeps its original shape and moves as a unit.

`./capture --play 154` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#kitbashing) · [↑ All options](#on-this-page)

<a name="item-155"></a>

## Modular Assets

**In short** — Fit together like building blocks so a few walls, doors and corners can become many rooms.

![Modular Assets. A, left — Spaces break up the walls around both floors. B, right — The same set of pieces fits a square and a rectangle.](../../comparisons/155.png)

<!-- capture 155 -->
**Gameplay**

| A · Loose wall units | B · Two rooms from one kit |
| --- | --- |
| Spaces break up the walls around both floors. | The same set of pieces fits a square and a rectangle. |

Count the gold corners and follow the white wall caps around each floor. Each plan uses eleven wall panels, one red doorway and four corner posts.

`./capture --play 155` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#modular-assets) · [↑ All options](#on-this-page)

<a name="item-548"></a>

## Level Instances

**In short** — Let designers place a whole arrangement in several locations and update the copies by editing the original.

[![Level Instances. A, left — Only the source house receives a new roof color. B, right — Two copies appear and all three roofs change together.](../../comparisons/previews/548.png)](../../comparisons/548.gif)

<!-- capture 548 -->
**Gameplay** · [Watch the GIF](../../comparisons/548.gif)

| A · One source house | B · Two copies of the whole house |
| --- | --- |
| Only the source house receives a new roof color. | Two copies appear and all three roofs change together. |

Check the shrubs, steps and chimney on Copy 1, then watch all three roofs turn gold. The copies share a roof material, while each house keeps its own position.

`./capture --play 548` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#level-instances) · [↑ All options](#on-this-page)

<a name="item-547"></a>

## Data Layers

**In short** — Group objects so they can appear or disappear together, like a stand of trees beside a road.

[![Data Layers. A, left — The road and houses stay in place. B, right — Fourteen pines appear together and disappear together.](../../comparisons/previews/547.png)](../../comparisons/547.gif)

<!-- capture 547 -->
**Gameplay** · [Watch the GIF](../../comparisons/547.gif)

| A · Road and houses only | B · Pines layer switched on and off |
| --- | --- |
| The road and houses stay in place. | Fourteen pines appear together and disappear together. |

Watch the count above the roofs as the pines switch on and back off. One parent node controls visibility, so hiding the layer keeps the trees in memory.

`./capture --play 547` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#data-layers) · [↑ All options](#on-this-page)

<a name="item-550"></a>

## Spline Tools

**In short** — Let artists draw smooth paths through a few control points to guide roads, rails or camera moves.

[![Spline Tools. A, left — The courier turns sharply at each gold marker. B, right — The courier rounds both bends through the same markers.](../../comparisons/previews/550.png)](../../comparisons/550.gif)

<!-- capture 550 -->
**Gameplay** · [Watch the GIF](../../comparisons/550.gif)

| A · Straight segments | B · Smooth turns with handles |
| --- | --- |
| The courier turns sharply at each gold marker. | The courier rounds both bends through the same markers. |

Watch the two mint handles at each bend as the courier passes between them. The handles set the direction of the curve at each marker and the courier travels by distance along it.

`./capture --play 550` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#spline-tools) · [↑ All options](#on-this-page)

<a name="item-551"></a>

## Road Generation

**In short** — Builds the road surface and its edges along a path, so changing a bend also moves the pavement.

[![Road Generation. A, left — The gold line follows the moving middle point. B, right — The pavement and both verges follow the same line.](../../comparisons/previews/551.png)](../../comparisons/551.gif)

<!-- capture 551 -->
**Gameplay** · [Watch the GIF](../../comparisons/551.gif)

| A · Moving guide line | B · Road built along the guide |
| --- | --- |
| The gold line follows the moving middle point. | The pavement and both verges follow the same line. |

Track the white edges as the middle point moves from the top of the field to the bottom. The builder samples the path and places each edge a fixed distance to the side.

`./capture --play 551` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#road-generation) · [↑ All options](#on-this-page)

<a name="item-552"></a>

## Set Dressing

**In short** — Places details that suggest how people use a space, like crates and coiled rope beside a dock post.

![Set Dressing. A, left — The courier stands on a bare stretch of dock. B, right — Crates, a barrel and coiled rope sit together by the mooring post.](../../comparisons/552.png)

<!-- capture 552 -->
**Gameplay**

| A · Open dock | B · Ready for loading |
| --- | --- |
| The courier stands on a bare stretch of dock. | Crates, a barrel and coiled rope sit together by the mooring post. |

Look beside the post and ask what job happens here. Grouping props on one side leaves the middle open for walking.

`./capture --play 552` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#set-dressing) · [↑ All options](#on-this-page)

<a name="item-553"></a>

## Environmental Storytelling

**In short** — Lets players piece together an event from clues in the scene, like a broken crate and a trail of spilled fruit.

![Environmental Storytelling. A, left — A full crate sits beside two closed boxes. B, right — Loose boards and a trail of fruit lead to a final piece in the water.](../../comparisons/553.png)

<!-- capture 553 -->
**Gameplay**

| A · Delivery on the dock | B · Follow the fruit |
| --- | --- |
| A full crate sits beside two closed boxes. | Loose boards and a trail of fruit lead to a final piece in the water. |

Follow the fruit from the open crate to the far right and infer what happened. Both scenes contain twelve pieces of fruit and the same boards.

`./capture --play 553` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#environmental-storytelling) · [↑ All options](#on-this-page)

<a name="item-560"></a>

## Clutter / Props

**In short** — Add everyday objects that give spaces a purpose. Too many can hide important items.

![Clutter / Props. A, left — The route to the gold ring is bare beyond the loading area. B, right — Barrels, rope and a crate line the walkway while the ring remains in view.](../../comparisons/560.png)

<!-- capture 560 -->
**Gameplay**

| A · Bare walkway | B · Props along the edges |
| --- | --- |
| The route to the gold ring is bare beyond the loading area. | Barrels, rope and a crate line the walkway while the ring remains in view. |

Find the ring on the deck and then try to spot it in the overfilled inset. The inset shows the same pickup surrounded by extra crates.

`./capture --play 560` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#clutter-props) · [↑ All options](#on-this-page)

<a name="item-557"></a>

## Color Scripting

**In short** — Plans how colors change through a story, like shifting from cool blue to red as danger approaches.

[![Color Scripting. A, left — Morning, danger and relief use one set of colors. B, right — The crossing moves from cool blue through dark red to warm gold.](../../comparisons/previews/557.png)](../../comparisons/557.gif)

<!-- capture 557 -->
**Gameplay** · [Watch the GIF](../../comparisons/557.gif)

| A · One palette for three beats | B · Colors follow the crossing |
| --- | --- |
| Morning, danger and relief use one set of colors. | The crossing moves from cool blue through dark red to warm gold. |

Compare the three swatches when lightning appears and when the courier reaches shelter. The strip shows the sky, water and deck colors chosen before lighting.

`./capture --play 557` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#color-scripting) · [↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Build a level people can read](layout.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Make hills, cliffs and caves →](terrain.md)
