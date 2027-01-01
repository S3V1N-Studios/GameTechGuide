[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Add signs, tracks and painted details

**Try this.** Put a painted arrow across a wall seam or a curved panel. Check whether it sticks to the surface when the camera moves.

## On this page

**Try first** · [Place a single mark on a wall](#item-127) — Decals

**If the problem persists** · [Reuse decorative borders](#item-123) — Trim Sheets

**Go deeper** · [Pack several masks together](#item-262) — Channel packing

[Decals](#item-127) · [Deferred Decals](#item-128) · [Mesh Decals](#item-129) · [Texture Atlases](#item-122) · [Trim Sheets](#item-123) · [Texture arrays](#item-261) · [Channel packing](#item-262)

<a name="item-127"></a>

## Decals

**In short** — Stamp markings onto existing surfaces, like a single warning emblem that spans two doors.

![Decals. A, left — The painted doors meet at a narrow seam. B, right — A single lightning bolt emblem covers parts of both doors.](../../comparisons/127.png)

<!-- capture 127 -->
**Gameplay**

| A · Blank doors | B · Projected hazard emblem |
| --- | --- |
| The painted doors meet at a narrow seam. | A single lightning bolt emblem covers parts of both doors. |

Follow the white ring and lightning bolt across the central seam. A Godot decal projects a generated texture onto two separate surfaces.

`./capture --play 127` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#decals) · [↑ All options](#on-this-page)

<a name="item-128"></a>

## Deferred Decals

**In short** — Add stamps to stored surface information before lighting, so a mark can change shine as well as color.

[![Deferred Decals. A, left — A sharp reflection slides over the painted emblem. B, right — The reflection spreads out over the rougher emblem.](../../comparisons/previews/128.png)](../../comparisons/128.gif)

<!-- capture 128 -->
**Gameplay** · [Watch the GIF](../../comparisons/128.gif)

| A · Color stamp only | B · Color and roughness stamp |
| --- | --- |
| A sharp reflection slides over the painted emblem. | The reflection spreads out over the rougher emblem. |

Follow the reflection across the white bolt and check the seam in the roughness inset. A custom deferred renderer inside Godot Forward+ projects the mark into stored surface data before a separate lighting pass.

`./capture --play 128` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#deferred-decals) · [↑ All options](#on-this-page)

<a name="item-129"></a>

## Mesh Decals

**In short** — Carry a marking on a thin surface shaped to fit the object, like a stripe that wraps around a curved hull.

[![Mesh Decals. A, left — The flat strip touches the middle of the hull and its ends hang free. B, right — The strip bends around the hull and stays close to the metal.](../../comparisons/previews/129.png)](../../comparisons/129.gif)

<!-- capture 129 -->
**Gameplay** · [Watch the GIF](../../comparisons/129.gif)

| A · Flat stripe | B · Fitted mesh stripe |
| --- | --- |
| The flat strip touches the middle of the hull and its ends hang free. | The strip bends around the hull and stays close to the metal. |

Watch the left end of the stripe as the camera swings around the cylinder. The two strips have the same length and use different vertex positions.

`./capture --play 129` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mesh-decals) · [↑ All options](#on-this-page)

<a name="item-122"></a>

## Texture Atlases

**In short** — Pack several small pictures into one larger picture so objects can share a texture.

![Texture Atlases. A, left — Each item uses its own texture. B, right — All four items read different parts of one texture.](../../comparisons/122.png)

<!-- capture 122 -->
**Gameplay**

| A · Four separate textures | B · Four regions on one sheet |
| --- | --- |
| Each item uses its own texture. | All four items read different parts of one texture. |

Compare the outlines around the source pictures below the same four prizes. A shared sheet can let a renderer group draws when their other settings also agree.

`./capture --play 122` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-atlases) · [↑ All options](#on-this-page)

<a name="item-123"></a>

## Trim Sheets

**In short** — Put reusable strips of detail on one texture, like molding and metal edging for many buildings.

![Trim Sheets. A, left — Each full frame stores its own decorative edging. B, right — Both frames repeat one short piece of molding.](../../comparisons/123.png)

<!-- capture 123 -->
**Gameplay**

| A · A texture for each doorframe | B · One strip fits both frames |
| --- | --- |
| Each full frame stores its own decorative edging. | Both frames repeat one short piece of molding. |

Find the inset gems above both doors and compare the source artwork below. Repeating a strip saves artwork but a distinctive motif can reveal the repeats.

`./capture --play 123` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#trim-sheets) · [↑ All options](#on-this-page)

<a name="item-261"></a>

## Texture arrays

**In short** — Store equally sized images in separate layers so a tile can repeat without picking up its neighbor’s border.

![Texture arrays. A, left — The neighboring tile tints each repeat boundary. B, right — The filter wraps inside each layer.](../../comparisons/261.png)

<!-- capture 261 -->
**Gameplay**

| A · Adjacent tiles on one sheet | B · Separate texture layers |
| --- | --- |
| The neighboring tile tints each repeat boundary. | The filter wraps inside each layer. |

Look between the arrows for a green seam in the bricks and a rusty seam in the grass. The shader magnifies a smaller mip level of an unpadded sheet and two equally sized array layers.

`./capture --play 261` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-262"></a>

## Channel packing

**In short** — Stores several grayscale maps in the red, green and blue parts of one image, saving texture lookups.

![Channel packing. A, left — The hatch shader reads three separate masks. B, right — One read gives the same three masks.](../../comparisons/262.png)

<!-- capture 262 -->
**Gameplay**

| A · Three grayscale textures | B · Three masks in one RGB texture |
| --- | --- |
| The hatch shader reads three separate masks. | One read gives the same three masks. |

Compare the three gray outputs along the bottom with the texture or textures above. The counts describe texture lookups in this hatch shader and all three masks share the same coordinates.

`./capture --play 262` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/)

---

[← Add age, dirt and weather to surfaces](age.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Fix see-through layers and fringes →](alpha.md)
