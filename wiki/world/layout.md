[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Build a level people can read

**Try this.** Give a new player one destination and hide the map. Watch where they get lost. Move a landmark or change the lighting before adding arrows.

## On this page

**Try first** · [Test the route before decorating](#item-564) — Grayboxing / Whiteboxing

**If the problem persists** · [Players get lost](#item-562) — Landmarks & Wayfinding

**Go deeper** · [Reveal the next destination](#item-561) — Sightlines & Framing Corridors

[Grayboxing / Whiteboxing](#item-564) · [Scale Reference](#item-559) · [Composition](#item-554) · [Leading Lines](#item-555) · [Value Hierarchy](#item-556) · [Silhouette Readability](#item-558) · [Sightlines & Framing Corridors](#item-561) · [Landmarks & Wayfinding](#item-562) · [Verticality & Multi-Level Design](#item-563) · [Chokepoints & Flanking Routes](#item-565)

<a name="item-564"></a>

## Grayboxing / Whiteboxing

**In short** — Builds a playable level from simple blocks first so you can test distances and routes before making art.

[![Grayboxing / Whiteboxing. A, left — The courier jumps between two plain blocks. B, right — The same jump clears a gap between finished wooden docks.](../../comparisons/previews/564.png)](../../comparisons/564.gif)

<!-- capture 564 -->
**Gameplay** · [Watch the GIF](../../comparisons/564.gif)

| A · Blockout | B · Art pass |
| --- | --- |
| The courier jumps between two plain blocks. | The same jump clears a gap between finished wooden docks. |

Compare the takeoff point and where the boots first land on the right platform. Both versions use the same platform edges, movement speed and jump timing.

`./capture --play 564` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#grayboxing-whiteboxing) · [↑ All options](#on-this-page)

<a name="item-559"></a>

## Scale Reference

**In short** — Shows how big something is by placing a familiar figure or object nearby, like a person beside a tower.

![Scale Reference. A, left — The tower stands alone with a small doorway at its base. B, right — The familiar courier beside the doorway shows how tall the tower is.](../../comparisons/559.png)

<!-- capture 559 -->
**Gameplay**

| A · Tower alone | B · Courier at the entrance |
| --- | --- |
| The tower stands alone with a small doorway at its base. | The familiar courier beside the doorway shows how tall the tower is. |

Compare the figure with the door in the close-up, then find both at the foot of the full tower. The courier and doorway share the same ground level and distance from the camera.

`./capture --play 559` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#scale-reference) · [↑ All options](#on-this-page)

<a name="item-554"></a>

## Composition

**In short** — Arranges the view so the important object catches the eye first.

[![Composition. A, left — The tower and courier share opposite sides of the view. B, right — A camera turn centers the courier and leaves the tower outside the frame.](../../comparisons/previews/554.png)](../../comparisons/554.gif)

<!-- capture 554 -->
**Gameplay** · [Watch the GIF](../../comparisons/554.gif)

| A · Two competing subjects | B · Frame the courier |
| --- | --- |
| The tower and courier share opposite sides of the view. | A camera turn centers the courier and leaves the tower outside the frame. |

Find the courier before the framing guides appear. The camera turns in place while the lens, lighting and world stay fixed.

`./capture --play 554` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#composition) · [↑ All options](#on-this-page)

<a name="item-555"></a>

## Leading Lines

**In short** — Use shapes like rails or riverbanks to guide the eye toward a destination.

![Leading Lines. A, left — The posts stand apart on both sides of the pier. B, right — Dark rails with gold trim draw continuous lines toward the doorway.](../../comparisons/555.png)

<!-- capture 555 -->
**Gameplay**

| A · Separate posts | B · Rails lead to the door |
| --- | --- |
| The posts stand apart on both sides of the pier. | Dark rails with gold trim draw continuous lines toward the doorway. |

Follow the two upper rails from the foreground to the gold door. The camera, doorway and post positions stay fixed.

`./capture --play 555` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#leading-lines) · [↑ All options](#on-this-page)

<a name="item-556"></a>

## Value Hierarchy

**In short** — Uses light and dark areas to make important things stand out even without color.

![Value Hierarchy. A, left — The courier shares similar light and dark values with the cargo. B, right — The lighter costume stands out against darker cargo.](../../comparisons/556.png)

<!-- capture 556 -->
**Gameplay**

| A · Similar brightness | B · Darker surroundings |
| --- | --- |
| The courier shares similar light and dark values with the cargo. | The lighter costume stands out against darker cargo. |

Compare the helmet and coat against the crates in the grayscale close-ups. The scenery darkens while the courier keeps the original materials and shading.

`./capture --play 556` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#value-hierarchy) · [↑ All options](#on-this-page)

<a name="item-558"></a>

## Silhouette Readability

**In short** — Makes a shape recognizable by its outline alone, even at a distance.

![Silhouette Readability. A, left — The arm and bag overlap the courier in profile. B, right — Turning the arm outward opens a gap between the hanging bag and the coat.](../../comparisons/558.png)

<!-- capture 558 -->
**Gameplay**

| A · Bag overlaps the body | B · Bag clear of the body |
| --- | --- |
| The arm and bag overlap the courier in profile. | Turning the arm outward opens a gap between the hanging bag and the coat. |

Look for sky between the handle and torso on the right side of the outline. Only the carrying pose changes against the same sky.

`./capture --play 558` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#silhouette-readability) · [↑ All options](#on-this-page)

<a name="item-561"></a>

## Sightlines & Framing Corridors

**In short** — Guide what players can see along a route, like leaving a gap between stacks of crates to reveal a distant door.

[![Sightlines & Framing Corridors. A, left — Four crates block the view down the pier. B, right — Moving the stacks apart opens a view of the gold door.](../../comparisons/previews/561.png)](../../comparisons/561.gif)

<!-- capture 561 -->
**Gameplay** · [Watch the GIF](../../comparisons/561.gif)

| A · Cargo blocks the door | B · Cargo frames the door |
| --- | --- |
| Four crates block the view down the pier. | Moving the stacks apart opens a view of the gold door. |

Watch the space between the stacks as the camera takes its first steps forward. The camera takes the same route and only the crates move sideways.

`./capture --play 561` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#sightlines-and-framing-corridors) · [↑ All options](#on-this-page)

<a name="item-562"></a>

## Landmarks & Wayfinding

**In short** — Use distinctive features, like a striped tower visible from several paths, to help players find their way.

[![Landmarks & Wayfinding. A, left — Similar roofs make the two branches look alike. B, right — The striped tower marks the pier from both viewpoints.](../../comparisons/previews/562.png)](../../comparisons/562.gif)

<!-- capture 562 -->
**Gameplay** · [Watch the GIF](../../comparisons/562.gif)

| A · Repeating roofs | B · A striped landmark |
| --- | --- |
| Similar roofs make the two branches look alike. | The striped tower marks the pier from both viewpoints. |

Remember the pier in the opening shot and pick a branch when the view cuts to the fork. The second view shows how a landmark can guide a turn while its upper floors are still visible.

`./capture --play 562` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#landmarks-and-wayfinding) · [↑ All options](#on-this-page)

<a name="item-563"></a>

## Verticality & Multi-Level Design

**In short** — Put useful routes at different heights so players can cross over or under other paths.

[![Verticality & Multi-Level Design. A, left — The mint courier waits for the gold courier to pass. B, right — Both couriers cross at once on separate levels.](../../comparisons/previews/563.png)](../../comparisons/563.gif)

<!-- capture 563 -->
**Gameplay** · [Watch the GIF](../../comparisons/563.gif)

| A · One level at the crossing | B · Bridge over the lower route |
| --- | --- |
| The mint courier waits for the gold courier to pass. | Both couriers cross at once on separate levels. |

Watch the mint helmet pass under the wooden deck while the gold helmet moves across it. The walkers follow fixed routes and a yield rule delays one at the flat crossing.

`./capture --play 563` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#verticality-and-multi-level-design) · [↑ All options](#on-this-page)

<a name="item-565"></a>

## Chokepoints & Flanking Routes

**In short** — A chokepoint is a narrow passage that is easy to defend. A flanking route lets players approach from another side.

[![Chokepoints & Flanking Routes. A, left — The defender stops the runner at the central doorway. B, right — The runner reaches the ring through the upper gap.](../../comparisons/previews/565.png)](../../comparisons/565.gif)

<!-- capture 565 -->
**Gameplay** · [Watch the GIF](../../comparisons/565.gif)

| A · Center doorway only | B · Open two flanking routes |
| --- | --- |
| The defender stops the runner at the central doorway. | The runner reaches the ring through the upper gap. |

Look for the two mint openings at the ends of the wall. The route search adds a large cost to entering the defender’s tile.

`./capture --play 565` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#chokepoints-and-flanking-routes) · [↑ All options](#on-this-page)

---

[Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Build places quickly and tell a story →](building.md)
