[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Build a responsive outdoor soundscape

Move past a shelter in a storm. Rain hits a roof and a pool differently, wind whistles through a narrowing gap and birds react to your approach.

Try [wind and surf](../sound/life.md#item-577) first. The new scenes use seeded weather, droplets and calls, which makes the same performance repeatable.

## On this page

[Procedural biome soundscapes](#item-666) · [Weather-responsive acoustics](#item-667) · [Material-specific rainfall](#item-668) · [Wind interaction with geometry](#item-669) · [Dynamic wildlife sound systems](#item-670) · [Underwater acoustics](#item-671)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-666"></a>

## Procedural biome soundscapes

**In short** — A biome soundscape blends layers according to the nearby terrain and vegetation.

[![Procedural biome soundscapes. A, left — Birds and rustling leaves follow the listener everywhere. B, right — Ridge wind replaces the birds, then water and frogs come forward.](../../comparisons/previews/666.png)](../../comparisons/666.gif)

<!-- capture 666 -->
**Listening test** · [Watch the GIF](../../comparisons/666.gif) · [Hear A · WAV](../../comparisons/audio/666-a.wav) · [Hear B · WAV](../../comparisons/audio/666-b.wav) · [Measurements (TSV)](../../comparisons/measurements/666.tsv)

| A · Fixed forest bed | B · Local habitat blend |
| --- | --- |
| Birds and rustling leaves follow the listener everywhere. | Ridge wind replaces the birds, then water and frogs come forward. |

Follow the high bird calls through the first second and listen for the lower croaks near the end. The mixer counts woods, rock and marsh in a moving seven by seven patch of terrain cells. The table counts successive dominant habitats along the route.

| Measurement | A | B |
| --- | ---: | ---: |
| Dominant habitats | 1 | 3 |
| Loudness (LUFS) | -22.3 | -20 |
| True peak (dBTP) | -12.9 | -7.8 |

`./capture --play 666` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

<a name="item-667"></a>

## Weather-responsive acoustics

**In short** — Weather can change the strength, density and timing of environmental sounds together.

[![Weather-responsive acoustics. A, left — The breeze stays light throughout the recording. B, right — Gusts rise, rain hits the canopy and thunder rolls away.](../../comparisons/previews/667.png)](../../comparisons/667.gif)

<!-- capture 667 -->
**Listening test** · [Watch the GIF](../../comparisons/667.gif) · [Hear A · WAV](../../comparisons/audio/667-a.wav) · [Hear B · WAV](../../comparisons/audio/667-b.wav) · [Measurements (TSV)](../../comparisons/measurements/667.tsv)

| A · Fair weather | B · Passing squall |
| --- | --- |
| The breeze stays light throughout the recording. | Gusts rise, rain hits the canopy and thunder rolls away. |

Follow the wind from the first half second through the low rumble just after two seconds. The storm intensity controls wind gain, distant rain and the chance of each nearby leaf impact. The count excludes the continuous rain layer.

| Measurement | A | B |
| --- | ---: | ---: |
| Leaf impacts | 0 | 245 |
| Loudness (LUFS) | -28.1 | -20 |
| True peak (dBTP) | -17.6 | -5.5 |

`./capture --play 667` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

<a name="item-668"></a>

## Material-specific rainfall

**In short** — A raindrop can excite a short rustle, a ringing panel or a bubble depending on what it strikes.

[![Material-specific rainfall. A, left — Each nearby drop makes the same kind of short tick. B, right — Leaves patter on the left, metal rings in the middle and water plinks on the right.](../../comparisons/previews/668.png)](../../comparisons/668.gif)

<!-- capture 668 -->
**Listening test** · [Watch the GIF](../../comparisons/668.gif) · [Hear A · WAV](../../comparisons/audio/668-a.wav) · [Hear B · WAV](../../comparisons/audio/668-b.wav) · [Measurements (TSV)](../../comparisons/measurements/668.tsv)

| A · One drop sound | B · Leaves, metal and water |
| --- | --- |
| Each nearby drop makes the same kind of short tick. | Leaves patter on the left, metal rings in the middle and water plinks on the right. |

Listen for the tail after each hit as the focus moves across the three surfaces. Both mixes share the arrival times, positions and distant drizzle. The drop count covers individual close hits.

| Measurement | A | B |
| --- | ---: | ---: |
| Surface responses | 1 | 3 |
| Drop impacts | 360 | 360 |
| Loudness (LUFS) | -24 | -24 |
| True peak (dBTP) | -3 | -3.3 |

`./capture --play 668` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

<a name="item-669"></a>

## Wind interaction with geometry

**In short** — Openings change the amount of wind that reaches the listener and can create a whistle at an edge.

[![Wind interaction with geometry. A, left — The wind keeps rushing past at full exposure. B, right — The opening whistles as it narrows, then only a muffled gust remains.](../../comparisons/previews/669.png)](../../comparisons/669.gif)

<!-- capture 669 -->
**Listening test** · [Watch the GIF](../../comparisons/669.gif) · [Hear A · WAV](../../comparisons/audio/669-a.wav) · [Hear B · WAV](../../comparisons/audio/669-b.wav) · [Measurements (TSV)](../../comparisons/measurements/669.tsv)

| A · Unobstructed gusts | B · Changing window opening |
| --- | --- |
| The wind keeps rushing past at full exposure. | The opening whistles as it narrows, then only a muffled gust remains. |

Listen at one and a third seconds as the window narrows, then again as it closes. The mixer counts clear paths through a two-block-thick wall and estimates the whistle pitch from wind speed and edge thickness. Strong edge tone measures time above half the maximum constriction factor.

| Measurement | A | B |
| --- | ---: | ---: |
| Strong edge tone (µs) | 0 | 1,339,979.167 |
| Loudness (LUFS) | -20 | -20.1 |
| True peak (dBTP) | -8.7 | -8.7 |

`./capture --play 669` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

<a name="item-670"></a>

## Dynamic wildlife sound systems

**In short** — Wildlife can respond to habitat, time of day and disturbances near each animal.

[![Dynamic wildlife sound systems. A, left — Birds continue calling through a nearby crunch. B, right — The birds fall quiet after the crunch and the marsh animals call at dusk.](../../comparisons/previews/670.png)](../../comparisons/670.gif)

<!-- capture 670 -->
**Listening test** · [Watch the GIF](../../comparisons/670.gif) · [Hear A · WAV](../../comparisons/audio/670-a.wav) · [Hear B · WAV](../../comparisons/audio/670-b.wav) · [Measurements (TSV)](../../comparisons/measurements/670.tsv)

| A · Fixed daylight calls | B · Alarm and dusk |
| --- | --- |
| Birds continue calling through a nearby crunch. | The birds fall quiet after the crunch and the marsh animals call at dusk. |

Follow the birds after the footfall at 1.4 seconds and listen for crickets and frogs in the final second. Habitat controls which calls can play. A footfall within seven cells suppresses nearby birds and an accelerated clock reaches dusk at 2.65 seconds.

| Measurement | A | B |
| --- | ---: | ---: |
| Bird calls | 8 | 3 |
| Dusk calls | 0 | 4 |
| Loudness (LUFS) | -20 | -21.3 |
| True peak (dBTP) | -10.7 | -6.6 |

`./capture --play 670` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

<a name="item-671"></a>

## Underwater acoustics

**In short** — Underwater acoustics change how airborne sounds reach a submerged listener and bring nearby water movement into focus.

[![Underwater acoustics. A, left — The shore and birds stay clear between both splashes. B, right — The birds fade behind a low underwater rush and rising bubbles.](../../comparisons/previews/671.png)](../../comparisons/671.gif)

<!-- capture 671 -->
**Listening test** · [Watch the GIF](../../comparisons/671.gif) · [Hear A · WAV](../../comparisons/audio/671-a.wav) · [Hear B · WAV](../../comparisons/audio/671-b.wav) · [Measurements (TSV)](../../comparisons/measurements/671.tsv)

| A · Surface mix throughout | B · Dive and resurface |
| --- | --- |
| The shore and birds stay clear between both splashes. | The birds fade behind a low underwater rush and rising bubbles. |

Listen for the same bird above the surface, during the dive from one to three seconds and after surfacing. The listener depth blends in two stages of filtering and separate underwater sources. The percentage compares the root mean square level above a gentle 430 Hz high-pass filter on the transmitted surface signal during the dive, before adding the bubbles and current.

| Measurement | A | B |
| --- | ---: | ---: |
| High band passed (%) | 100 | 10.4 |
| Loudness (LUFS) | -20 | -21.6 |
| True peak (dBTP) | -7 | -5.5 |

`./capture --play 671` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/nature.cpp) · [↑ All options](#on-this-page)

## Further reading

[Designing a living world](https://www.gamedeveloper.com/audio/deep-dive-sound-design-for-the-living-world-in-avatar-frontiers-of-pandora) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)
