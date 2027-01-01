[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Create skies and a sense of distance

**Try this.** Frame a near tree against three distant hills. Let each hill lose contrast gradually while the tree keeps a dark outline.

## On this page

**Try first** · [The sky looks flat](#item-165) — Physical Sky Atmosphere

**If the problem persists** · [Keep the scene readable at night](#item-179) — Moonlight

**Go deeper** · [Change the color of scattered sunlight](#item-166) — Rayleigh Scattering

[Physical Sky Atmosphere](#item-165) · [Rayleigh Scattering](#item-166) · [Mie Scattering](#item-167) · [Aerial Perspective](#item-168) · [Sky Dome](#item-177) · [Star Field / Night Sky](#item-178) · [Moonlight](#item-179) · [Volumetric Clouds](#item-175)

<a name="item-165"></a>

## Physical Sky Atmosphere

**In short** — Calculates how air scatters sunlight so the sky changes as the sun sets or the camera climbs.

[![Physical Sky Atmosphere. A, left — The sky keeps the same colors throughout the climb. B, right — The upper sky darkens as the camera climbs above more of the air.](../../comparisons/previews/165.png)](../../comparisons/165.gif)

<!-- capture 165 -->
**Gameplay** · [Watch the GIF](../../comparisons/165.gif)

| A · Fixed sky gradient | B · Thinner air at altitude |
| --- | --- |
| The sky keeps the same colors throughout the climb. | The upper sky darkens as the camera climbs above more of the air. |

Follow the altitude readout and compare the blue above the horizon at 18 kilometres. The sky shader follows light through a curved layer of air as the camera climbs with fixed exposure.

`./capture --play 165` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#physical-sky-atmosphere) · [↑ All options](#on-this-page)

<a name="item-166"></a>

## Rayleigh Scattering

**In short** — Describes how tiny air molecules scatter blue light more strongly, giving us blue skies and reddish sunsets.

[![Rayleigh Scattering. A, left — The sky stays dark and the sun stays white. B, right — The upper sky turns blue and low sunlight turns warm.](../../comparisons/previews/166.png)](../../comparisons/166.gif)

<!-- capture 166 -->
**Gameplay** · [Watch the GIF](../../comparisons/166.gif)

| A · No molecular scattering | B · Molecules scatter sunlight |
| --- | --- |
| The sky stays dark and the sun stays white. | The upper sky turns blue and low sunlight turns warm. |

Compare the sky at the same sun angles at the start and end of the descent. The sky shader calculates scattering in three color bands and leaves out dust and mist.

`./capture --play 166` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rayleigh-scattering) · [↑ All options](#on-this-page)

<a name="item-167"></a>

## Mie Scattering

**In short** — Models scattering by larger particles like mist or dust, producing pale haze and a halo near the sun.

![Mie Scattering. A, left — The bright disc has a tight edge. B, right — A pale halo spreads outward from the disc.](../../comparisons/167.png)

<!-- capture 167 -->
**Gameplay**

| A · Clear air | B · Haze around the sun |
| --- | --- |
| The bright disc has a tight edge. | A pale halo spreads outward from the disc. |

Look just outside the sun and compare that patch with the corners of the sky. The shader uses one wavelength of visible light to calculate how droplets of seven sizes scatter sunlight.

`./capture --play 167` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mie-scattering) · [↑ All options](#on-this-page)

<a name="item-168"></a>

## Aerial Perspective

**In short** — Makes distant hills fade toward the sky color and lose contrast, helping you judge distance.

![Aerial Perspective. A, left — The three hill layers retain similar contrast. B, right — More distant hills fade toward the sky color.](../../comparisons/168.png)

<!-- capture 168 -->
**Gameplay**

| A · Clear view across the bay | B · Distant hills fade |
| --- | --- |
| The three hill layers retain similar contrast. | More distant hills fade toward the sky color. |

Compare the dark foreground rail with the farthest ridge above it. Godot uses distance and the surrounding sky to color the air between the viewpoint and the hills.

`./capture --play 168` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#aerial-perspective) · [↑ All options](#on-this-page)

<a name="item-177"></a>

## Sky Dome

**In short** — Wraps a painted or generated sky around the scene like the inside of a giant bowl.

[![Sky Dome. A, left — The background stays the same solid blue. B, right — The camera turns past clouds painted around the inside of a dome.](../../comparisons/previews/177.png)](../../comparisons/177.gif)

<!-- capture 177 -->
**Gameplay** · [Watch the GIF](../../comparisons/177.gif)

| A · Single sky color | B · Clouds on a sky dome |
| --- | --- |
| The background stays the same solid blue. | The camera turns past clouds painted around the inside of a dome. |

Follow the cloud shapes as the view turns away from the pier and tilts upward. The dome surrounds the camera with a generated sky pattern at a fixed distance.

`./capture --play 177` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#sky-dome) · [↑ All options](#on-this-page)

<a name="item-178"></a>

## Star Field / Night Sky

**In short** — Places stars across the night sky so patterns of bright stars can help players find their bearings.

![Star Field / Night Sky. A, left — The sky above the beacon is empty. B, right — Five bright stars form a W among dimmer stars.](../../comparisons/178.png)

<!-- capture 178 -->
**Gameplay**

| A · Empty night sky | B · Star field |
| --- | --- |
| The sky above the beacon is empty. | Five bright stars form a W among dimmer stars. |

Look straight above the beacon for the W formed by the five brightest stars. The stars are fixed points arranged for this view of the harbor.

`./capture --play 178` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#star-field-night-sky) · [↑ All options](#on-this-page)

<a name="item-179"></a>

## Moonlight

**In short** — Lights the scene faintly from the moon’s direction so roof edges and shadows remain visible at night.

![Moonlight. A, left — The windows stand out against dim houses. B, right — Cool light picks out the roof edges and casts long post shadows.](../../comparisons/179.png)

<!-- capture 179 -->
**Gameplay**

| A · Window glow alone | B · Cool moonlight |
| --- | --- |
| The windows stand out against dim houses. | Cool light picks out the roof edges and casts long post shadows. |

Compare the roof slopes and the ground behind each post while the windows stay equally bright. One dim directional light represents the moon.

`./capture --play 179` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#moonlight) · [↑ All options](#on-this-page)

<a name="item-175"></a>

## Volumetric Clouds

**In short** — Build clouds with depth so light can pass through thin edges and you can fly inside.

[![Volumetric Clouds. A, left — The glider crosses one thin layer. B, right — The view fills with mist before the glider emerges.](../../comparisons/previews/175.png)](../../comparisons/175.gif)

<!-- capture 175 -->
**Gameplay** · [Watch the GIF](../../comparisons/175.gif)

| A · One painted cloud sheet | B · Flying through a cloud |
| --- | --- |
| The glider crosses one thin layer. | The view fills with mist before the glider emerges. |

Watch the cloud edges at different distances pass the wings halfway through the climb. The shader samples cloud density along each view ray and estimates sunlight with two extra samples.

`./capture --play 175` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#volumetric-clouds) · [↑ All options](#on-this-page)

---

[← Create varied maps with rules](generation.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Make mist, haze and light beams →](fog.md)
