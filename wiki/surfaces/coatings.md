[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make paint, cloth, skin and glass believable

**Try this.** Move a light behind each object. Watch the glow through skin, the shine across fabric and how much scenery shows through glass.

## On this page

[Clear Coat](#item-110) · [Anisotropy](#item-111) · [Sheen](#item-112) · [Thin-Film Iridescence](#item-113) · [Subsurface Scattering (SSS)](#item-114) · [Screen-Space Subsurface Scattering](#item-115) · [Translucency](#item-116) · [Transmission](#item-118)

<a name="item-110"></a>

## Clear Coat

**In short** — Adds a smooth transparent layer over a material, like lacquer over car paint.

![Clear Coat GIF. Without on the left, with on the right.](../../comparisons/110.gif)

<!-- capture 110 -->
**Game capture** · [Replay 110](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look for changes to the reflection as the camera moves.
<!-- /capture -->

Compare [Roughness Maps](../../wiki/surfaces/finish.md#item-99) · [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#clear-coat) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-111"></a>

## Anisotropy

**In short** — Stretches highlights along a preferred direction, like the shine on brushed metal or hair.

![Anisotropy GIF. Without on the left, with on the right.](../../comparisons/111.gif)

<!-- capture 111 -->
**Game capture** · [Replay 111](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look for changes to the reflection as the camera moves.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#anisotropy) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-112"></a>

## Sheen

**In short** — Adds a soft, fuzzy glow near the edges of fabrics like velvet.

![Sheen screenshot. Without on the left, with on the right.](../../comparisons/112.png)

<!-- capture 112 -->
**Game capture** · [Replay 112](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Godot’s rim response models a fabric-like sheen at glancing angles.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#sheen) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-113"></a>

## Thin-Film Iridescence

**In short** — Makes a thin coating change color with the viewing angle, like a soap bubble.

![Thin-Film Iridescence GIF. Without on the left, with on the right.](../../comparisons/113.gif)

<!-- capture 113 -->
**Game capture** · [Replay 113](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

A view-dependent interference approximation shifts the color on the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#thin-film-iridescence) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-114"></a>

## Subsurface Scattering (SSS)

**In short** — Lets light enter a material and come out nearby, giving skin or wax a soft glow.

![Subsurface Scattering (SSS) GIF. Without on the left, with on the right.](../../comparisons/114.gif)

<!-- capture 114 -->
**Game capture** · [Replay 114](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the backlit sphere with and without the material’s scattering or transmission.
<!-- /capture -->

Compare [Skin Shading](../../wiki/movement/personality.md#item-498) · [Screen-Space Subsurface Scattering](../../wiki/surfaces/coatings.md#item-115) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#subsurface-scattering-sss) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-115"></a>

## Screen-Space Subsurface Scattering

**In short** — Blends light across nearby visible pixels to mimic the soft look of skin.

![Screen-Space Subsurface Scattering GIF. Without on the left, with on the right.](../../comparisons/115.gif)

<!-- capture 115 -->
**Game capture** · [Replay 115](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the backlit sphere with and without the material’s scattering or transmission.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-subsurface-scattering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-116"></a>

## Translucency

**In short** — Lets some light pass through while scattering it, like frosted glass.

![Translucency GIF. Without on the left, with on the right.](../../comparisons/116.gif)

<!-- capture 116 -->
**Game capture** · [Replay 116](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the backlit sphere with and without the material’s scattering or transmission.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#translucency) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-118"></a>

## Transmission

**In short** — Describes light passing through a surface, whether the result looks clear or cloudy.

![Transmission GIF. Without on the left, with on the right.](../../comparisons/118.gif)

<!-- capture 118 -->
**Game capture** · [Replay 118](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the backlit sphere with and without the material’s scattering or transmission.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#transmission) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Give flat stone a rough surface](depth.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Keep roads sharp and hide texture seams →](coverage.md)
