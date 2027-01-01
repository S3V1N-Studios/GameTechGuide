[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Follow sound through a changing world

A chisel is tapping somewhere in the rock. Can the sound reach you through the shaft? Knock a hole in the next wall and listen to the water beyond it.

[The single-wall filter](../sound/position.md#item-568) makes a useful starting point. These examples trace paths in three dimensions, including above and below the listener.

## On this page

[Voxel sound propagation](#item-624) · [Dynamic acoustic geometry](#item-625) · [Material-based sound transmission](#item-626) · [Wall thickness attenuation](#item-627) · [Sound diffraction](#item-628) · [Partial occlusion](#item-629) · [Portal-based directional audio](#item-630) · [Multiple propagation paths](#item-631) · [Acoustic path smoothing](#item-632) · [Speed-of-sound simulation](#item-633)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-624"></a>

## Voxel sound propagation

**In short** — Sound can reach a listener by following open spaces around blocks, even when a wall hides the source.

[![Voxel sound propagation. A, left — Both chisels sound muffled through solid stone. B, right — The chisel on the right reaches you through a high shaft.](../../comparisons/previews/624.png)](../../comparisons/624.gif)

<!-- capture 624 -->
**Listening test** · [Watch the GIF](../../comparisons/624.gif) · [Hear A · WAV](../../comparisons/audio/624-a.wav) · [Hear B · WAV](../../comparisons/audio/624-b.wav) · [Measurements (TSV)](../../comparisons/measurements/624.tsv)

| A · Straight lines only | B · Search open cells |
| --- | --- |
| Both chisels sound muffled through solid stone. | The chisel on the right reaches you through a high shaft. |

Listen for alternating taps on the right and left. The search moves between air cells sharing a face, including up and down. Both sides retain a faint filtered hit from each blocked source.

| Measurement | A | B |
| --- | ---: | ---: |
| Reachable sources | 0 | 1 |
| Loudness (LUFS) | -36.7 | -23.5 |
| True peak (dBTP) | -18.6 | -3 |

`./capture --play 624` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-625"></a>

## Dynamic acoustic geometry

**In short** — Rechecking a sound path after digging or building lets a new opening reveal the space beyond.

[![Dynamic acoustic geometry. A, left — The water stays muffled after the wall breaks. B, right — The rush becomes clear while the hole is open and fades behind the repair.](../../comparisons/previews/625.png)](../../comparisons/625.gif)

<!-- capture 625 -->
**Listening test** · [Watch the GIF](../../comparisons/625.gif) · [Hear A · WAV](../../comparisons/audio/625-a.wav) · [Hear B · WAV](../../comparisons/audio/625-b.wav) · [Measurements (TSV)](../../comparisons/measurements/625.tsv)

| A · Frozen sound paths | B · Recheck after edits |
| --- | --- |
| The water stays muffled after the wall breaks. | The rush becomes clear while the hole is open and fades behind the repair. |

Listen between the chisel at one second and the thud at three. Both walls change twice. B repeats a search through connected air after each edit, then blends between filtered and clear water.

| Measurement | A | B |
| --- | ---: | ---: |
| Searches | 1 | 3 |
| Loudness (LUFS) | -33.6 | -20 |
| True peak (dBTP) | -11.3 | -8.5 |

`./capture --play 625` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-626"></a>

## Material-based sound transmission

**In short** — The material between you and a sound source determines how much bass, middle and treble get through.

[![Material-based sound transmission. A, left — Four identical strikes pass through the same stone filter. B, right — Each strike takes on the sound of a different barrier.](../../comparisons/previews/626.png)](../../comparisons/626.gif)

<!-- capture 626 -->
**Listening test** · [Watch the GIF](../../comparisons/626.gif) · [Hear A · WAV](../../comparisons/audio/626-a.wav) · [Hear B · WAV](../../comparisons/audio/626-b.wav) · [Measurements (TSV)](../../comparisons/measurements/626.tsv)

| A · Stone for every wall | B · Test four wall materials |
| --- | --- |
| Four identical strikes pass through the same stone filter. | Each strike takes on the sound of a different barrier. |

Compare wood, glass, steel and stone in that order. A ray crosses one metre of material. Three frequency bands use illustrative losses, with the first strike’s high band shown below.

| Measurement | A | B |
| --- | ---: | ---: |
| First high loss (dB) | 14 | 8 |
| Loudness (LUFS) | -24.1 | -22.8 |
| True peak (dBTP) | -6.7 | -3 |

`./capture --play 626` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-627"></a>

## Wall thickness attenuation

**In short** — More solid material along the same ray can absorb more sound.

[![Wall thickness attenuation. A, left — All four thumps pass through one layer. B, right — The thumps become fainter as the wall grows.](../../comparisons/previews/627.png)](../../comparisons/627.gif)

<!-- capture 627 -->
**Listening test** · [Watch the GIF](../../comparisons/627.gif) · [Hear A · WAV](../../comparisons/audio/627-a.wav) · [Hear B · WAV](../../comparisons/audio/627-b.wav) · [Measurements (TSV)](../../comparisons/measurements/627.tsv)

| A · One layer throughout | B · Measure depth in stone |
| --- | --- |
| All four thumps pass through one layer. | The thumps become fainter as the wall grows. |

Follow the deep thump and the bright grit at the start of each impact. B adds one metre of rock per strike. A ray sums the loss over the length inside each cell, with the final high band shown below.

| Measurement | A | B |
| --- | ---: | ---: |
| Final high loss (dB) | 14 | 56 |
| Loudness (LUFS) | -20 | -25.3 |
| True peak (dBTP) | -5.3 | -5.3 |

`./capture --play 627` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-628"></a>

## Sound diffraction

**In short** — Diffraction lets sound spread around an edge, with low tones often carrying farther into the shadow.

[![Sound diffraction. A, left — Each strike has the same level and tone behind the wall. B, right — The strike loses brightness as you move deeper into shadow.](../../comparisons/previews/628.png)](../../comparisons/628.gif)

<!-- capture 628 -->
**Listening test** · [Watch the GIF](../../comparisons/628.gif) · [Hear A · WAV](../../comparisons/audio/628-a.wav) · [Hear B · WAV](../../comparisons/audio/628-b.wav) · [Measurements (TSV)](../../comparisons/measurements/628.tsv)

| A · Fixed attenuation | B · Bend around the edge |
| --- | --- |
| Each strike has the same level and tone behind the wall. | The strike loses brightness as you move deeper into shadow. |

Listen for the sharp chips disappearing before the low thud. Two clear ray segments find a detour through the nearest usable opening. A three-band single-edge approximation uses the extra distance and wavelength to estimate loss.

| Measurement | A | B |
| --- | ---: | ---: |
| Final detour (m) | 0 | 4.865 |
| Loudness (LUFS) | -20.7 | -31.3 |
| True peak (dBTP) | -3 | -9.2 |

`./capture --play 628` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-629"></a>

## Partial occlusion

**In short** — Testing several points across a broad source reveals how much of it an obstacle covers.

[![Partial occlusion. A, left — A small hole reveals the full rush at once. B, right — More of the waterfall comes through as the window widens.](../../comparisons/previews/629.png)](../../comparisons/629.gif)

<!-- capture 629 -->
**Listening test** · [Watch the GIF](../../comparisons/629.gif) · [Hear A · WAV](../../comparisons/audio/629-a.wav) · [Hear B · WAV](../../comparisons/audio/629-b.wav) · [Measurements (TSV)](../../comparisons/measurements/629.tsv)

| A · One center ray | B · 135 rays across the water |
| --- | --- |
| A small hole reveals the full rush at once. | More of the waterfall comes through as the window widens. |

Compare the three openings at half a second, one and a half seconds and two and a half seconds. B samples a 15 by 9 grid of points on the source. The fraction of clear rays controls the blend between muffled and direct sound.

| Measurement | A | B |
| --- | ---: | ---: |
| First opening (%) | 100 | 0.741 |
| Rays per opening | 1 | 135 |
| Loudness (LUFS) | -20 | -20.7 |
| True peak (dBTP) | -9.1 | -10.8 |

`./capture --play 629` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-630"></a>

## Portal-based directional audio

**In short** — The direction of a doorway can tell you where sound enters a room.

[![Portal-based directional audio. A, left — The ringing comes from the right, behind a wall. B, right — The same ringing comes from the open passage on the left.](../../comparisons/previews/630.png)](../../comparisons/630.gif)

<!-- capture 630 -->
**Listening test** · [Watch the GIF](../../comparisons/630.gif) · [Hear A · WAV](../../comparisons/audio/630-a.wav) · [Hear B · WAV](../../comparisons/audio/630-b.wav) · [Measurements (TSV)](../../comparisons/measurements/630.tsv)

| A · Pan toward the source | B · Pan toward the opening |
| --- | --- |
| The ringing comes from the right, behind a wall. | The same ringing comes from the open passage on the left. |

Use headphones and follow the ringing against the wall. A search through air cells finds the opening. Both mixes use equal-power stereo panning and the same five knocks.

| Measurement | A | B |
| --- | ---: | ---: |
| Left power (%) | 16.552 | 90.687 |
| Loudness (LUFS) | -22.1 | -22.1 |
| True peak (dBTP) | -3.3 | -3 |

`./capture --play 630` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-631"></a>

## Multiple propagation paths

**In short** — A single source can reach you by several routes with different directions and travel times.

[![Multiple propagation paths. A, left — Each strike arrives through the short tunnel on the left. B, right — The longer tunnel delivers a second arrival on the right.](../../comparisons/previews/631.png)](../../comparisons/631.gif)

<!-- capture 631 -->
**Listening test** · [Watch the GIF](../../comparisons/631.gif) · [Hear A · WAV](../../comparisons/audio/631-a.wav) · [Hear B · WAV](../../comparisons/audio/631-b.wav) · [Measurements (TSV)](../../comparisons/measurements/631.tsv)

| A · Shortest tunnel only | B · Both tunnels |
| --- | --- |
| Each strike arrives through the short tunnel on the left. | The longer tunnel delivers a second arrival on the right. |

Listen for a sharp rightward answer after each tap. The search isolates each branch in turn. Each metre along a tunnel adds travel time at 343 metres per second, with a softer arrival for the longer route.

| Measurement | A | B |
| --- | ---: | ---: |
| Arrivals per hit | 1 | 2 |
| Second arrival gap (µs) | 0 | 151,603.5 |
| Loudness (LUFS) | -24.4 | -23.6 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 631` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-632"></a>

## Acoustic path smoothing

**In short** — Gradually updating the direction of a sound can soften the jump when a different path becomes shorter.

[![Acoustic path smoothing. A, left — The rush jumps between the two sides. B, right — The rush slides across as the preferred path changes.](../../comparisons/previews/632.png)](../../comparisons/632.gif)

<!-- capture 632 -->
**Listening test** · [Watch the GIF](../../comparisons/632.gif) · [Hear A · WAV](../../comparisons/audio/632-a.wav) · [Hear B · WAV](../../comparisons/audio/632-b.wav) · [Measurements (TSV)](../../comparisons/measurements/632.tsv)

| A · Switch sides instantly | B · Ease between openings |
| --- | --- |
| The rush jumps between the two sides. | The rush slides across as the preferred path changes. |

Follow the water as the listener steps across the midpoint every half second. The same seven route changes select the same two openings. B eases the stereo position over time. The largest change between adjacent samples is measured as a fraction of the full left-to-right span.

| Measurement | A | B |
| --- | ---: | ---: |
| Largest pan step (% of span) | 94.868 | 0.023 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -7.2 | -7.2 |

`./capture --play 632` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

<a name="item-633"></a>

## Speed-of-sound simulation

**In short** — Sound takes time to travel, so a distant event can be visible before you hear it.

[![Speed-of-sound simulation. A, left — The rumble begins with each timing click. B, right — The rumble follows each click after a longer wait.](../../comparisons/previews/633.png)](../../comparisons/633.gif)

<!-- capture 633 -->
**Listening test** · [Watch the GIF](../../comparisons/633.gif) · [Hear A · WAV](../../comparisons/audio/633-a.wav) · [Hear B · WAV](../../comparisons/audio/633-b.wav) · [Measurements (TSV)](../../comparisons/measurements/633.tsv)

| A · Instant thunder | B · Delay by distance |
| --- | --- |
| The rumble begins with each timing click. | The rumble follows each click after a longer wait. |

Hear the last click just after two seconds, then wait for the last boom. The clicks mark the flashes at 70, 176 and 343 metres. Only the thunder moves in time, using 343 metres per second and fixed gain.

| Measurement | A | B |
| --- | ---: | ---: |
| Final delay (µs) | 0 | 1,000,000 |
| Loudness (LUFS) | -23.5 | -25.3 |
| True peak (dBTP) | -3 | -4.9 |

`./capture --play 633` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/paths.cpp) · [↑ All options](#on-this-page)

## Further reading

[How destruction affects the path](https://www.ubisoft.com/en-ca/game/rainbow-six/siege/news-updates/HyDyYTuRkWtyYQ3WDFeEL/rainbow-six-siege-status-report) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)
