[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Hear the size and shape of a space

Strike metal once and listen to what comes back. The first few reflections tell you where the walls are. The fading sound that follows gives another clue about the space.

Compare the [fixed tunnel](../sound/position.md#item-569) and [synthetic hall response](../sound/position.md#item-570). Here the room and the surfaces can change between strikes.

## On this page

[Ray-traced audio reflections](#item-634) · [Dynamic room-size detection](#item-635) · [Material-based absorption](#item-636) · [Directional early reflections](#item-637) · [Dynamic reverberation decay](#item-638) · [Connected-room reverberation](#item-639) · [Outdoor canyon echoes](#item-640) · [Air absorption](#item-641)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-634"></a>

## Ray-traced audio reflections

**In short** — Ray tracing follows sound as it bounces off surfaces and checks whether each return can reach the listener.

[![Ray-traced audio reflections. A, left — The metal strikes cut off quickly. B, right — Each strike returns from the walls, floor, ceiling and a stone pillar.](../../comparisons/previews/634.png)](../../comparisons/634.gif)

<!-- capture 634 -->
**Listening test** · [Watch the GIF](../../comparisons/634.gif) · [Hear A · WAV](../../comparisons/audio/634-a.wav) · [Hear B · WAV](../../comparisons/audio/634-b.wav) · [Measurements (TSV)](../../comparisons/measurements/634.tsv)

| A · Direct strikes only | B · Trace up to two bounces |
| --- | --- |
| The metal strikes cut off quickly. | Each strike returns from the walls, floor, ceiling and a stone pillar. |

Listen for a short burst of reflections after each of the three strikes. The test traces rays through one-metre voxels and rejects blocked routes. Return time measures the extra path at 343 m/s. A zero means no reflected path.

| Measurement | A | B |
| --- | ---: | ---: |
| Returns per strike | 0 | 24 |
| First return (µs) | 0 | 26,233.707 |
| Loudness (LUFS) | -25 | -20 |
| True peak (dBTP) | -5.3 | -5 |

`./capture --play 634` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-635"></a>

## Dynamic room-size detection

**In short** — Room-size detection uses the space around the listener to estimate how far sound travels between reflections.

[![Dynamic room-size detection. A, left — Both strikes use the same tight cluster of returns. B, right — The second strike spreads out in a larger cave.](../../comparisons/previews/635.png)](../../comparisons/635.gif)

<!-- capture 635 -->
**Listening test** · [Watch the GIF](../../comparisons/635.gif) · [Hear A · WAV](../../comparisons/audio/635-a.wav) · [Hear B · WAV](../../comparisons/audio/635-b.wav) · [Measurements (TSV)](../../comparisons/measurements/635.tsv)

| A · Fixed room size | B · Measure connected air |
| --- | --- |
| Both strikes use the same tight cluster of returns. | The second strike spreads out in a larger cave. |

Compare the spacing of the echoes just after the strike at 1.92 seconds. A flood fill counts connected air cells and exposed faces. These determine the average distance between bounces in the second room, while both sides keep the same decay settings.

| Measurement | A | B |
| --- | ---: | ---: |
| Second room volume (m3) | 60 | 2,088 |
| Mean free path (m) | 2.553 | 8.093 |
| Loudness (LUFS) | -20.3 | -20.9 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 635` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-636"></a>

## Material-based absorption

**In short** — Absorption describes how much sound a surface removes from a reflection at different frequencies.

[![Material-based absorption. A, left — The stone chamber stays bright as the sound fades. B, right — The snow lining absorbs more of the ringing high notes.](../../comparisons/previews/636.png)](../../comparisons/636.gif)

<!-- capture 636 -->
**Listening test** · [Watch the GIF](../../comparisons/636.gif) · [Hear A · WAV](../../comparisons/audio/636-a.wav) · [Hear B · WAV](../../comparisons/audio/636-b.wav) · [Measurements (TSV)](../../comparisons/measurements/636.tsv)

| A · Exposed rock | B · Snow lining |
| --- | --- |
| The stone chamber stays bright as the sound fades. | The snow lining absorbs more of the ringing high notes. |

Compare the trailing hiss after each strike. The same room uses two sets of illustrative material coefficients. The table shows the fraction of treble energy absorbed per encounter and the predicted time for a 60 dB decay.

| Measurement | A | B |
| --- | ---: | ---: |
| Treble absorption (%) | 24 | 91 |
| Treble decay (ms) | 1,087.838 | 286.902 |
| Loudness (LUFS) | -20.7 | -21.8 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 636` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-637"></a>

## Directional early reflections

**In short** — Early reflections carry directional cues from nearby surfaces before the many later bounces blend together.

[![Directional early reflections. A, left — Each strike and its first echo stay in the middle. B, right — The first two echoes lean left and the last two lean right.](../../comparisons/previews/637.png)](../../comparisons/637.gif)

<!-- capture 637 -->
**Listening test** · [Watch the GIF](../../comparisons/637.gif) · [Hear A · WAV](../../comparisons/audio/637-a.wav) · [Hear B · WAV](../../comparisons/audio/637-b.wav) · [Measurements (TSV)](../../comparisons/measurements/637.tsv)

| A · Centred returns | B · Returns from the nearer wall |
| --- | --- |
| Each strike and its first echo stay in the middle. | The first two echoes lean left and the last two lean right. |

With headphones, listen just after each centred strike. The listener moves from the left wall to the right wall between pairs of strikes. Both mixes use the same ray delays and gains. The count tracks returns panned to a side.

| Measurement | A | B |
| --- | ---: | ---: |
| Lateral returns | 0 | 4 |
| Loudness (LUFS) | -22.1 | -22.1 |
| True peak (dBTP) | -3 | -3.1 |

`./capture --play 637` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-638"></a>

## Dynamic reverberation decay

**In short** — Reverberation decay controls how fast a room falls quiet after the original sound stops.

[![Dynamic reverberation decay. A, left — The second strike fades as quickly as the first. B, right — The second strike rings longer in the cave.](../../comparisons/previews/638.png)](../../comparisons/638.gif)

<!-- capture 638 -->
**Listening test** · [Watch the GIF](../../comparisons/638.gif) · [Hear A · WAV](../../comparisons/audio/638-a.wav) · [Hear B · WAV](../../comparisons/audio/638-b.wav) · [Measurements (TSV)](../../comparisons/measurements/638.tsv)

| A · Fixed decay | B · Decay follows the room |
| --- | --- |
| The second strike fades as quickly as the first. | The second strike rings longer in the cave. |

Compare how long the tail lasts after the strike at 1.92 seconds. Both sides use the same spacing between bounces. B sets two decay times from the room volume and absorbing area using the Sabine approximation. Values are target times for a 60 dB drop in the second room.

| Measurement | A | B |
| --- | ---: | ---: |
| Bass decay (ms) | 513.83 | 1,628.721 |
| Treble decay (ms) | 428.191 | 1,357.267 |
| Loudness (LUFS) | -21.4 | -21.6 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 638` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-639"></a>

## Connected-room reverberation

**In short** — Connected rooms share sound through an opening, so the room next door can extend a reverberant tail.

[![Connected-room reverberation. A, left — The strike fades inside one small room. B, right — Sound returns from a much larger chamber through the opening.](../../comparisons/previews/639.png)](../../comparisons/639.gif)

<!-- capture 639 -->
**Listening test** · [Watch the GIF](../../comparisons/639.gif) · [Hear A · WAV](../../comparisons/audio/639-a.wav) · [Hear B · WAV](../../comparisons/audio/639-b.wav) · [Measurements (TSV)](../../comparisons/measurements/639.tsv)

| A · Sealed chamber | B · Open passage |
| --- | --- |
| The strike fades inside one small room. | Sound returns from a much larger chamber through the opening. |

Follow the single strike at half a second into the quiet that follows. Two networks of eight delays exchange sound in both directions through a modelled opening. Late energy is the fraction of total energy remaining half a second after the strike, in parts per million.

| Measurement | A | B |
| --- | ---: | ---: |
| Open area (m2) | 0 | 9 |
| Late energy (ppm) | 0.507 | 1,288.951 |
| Loudness (LUFS) | -20.3 | -21.8 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 639` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-640"></a>

## Outdoor canyon echoes

**In short** — Long outdoor reflection paths delay a sound enough to hear it as a separate echo.

[![Outdoor canyon echoes. A, left — Three dry cracks mark the strikes. B, right — Each strike returns first from the left cliff and then from the right.](../../comparisons/previews/640.png)](../../comparisons/640.gif)

<!-- capture 640 -->
**Listening test** · [Watch the GIF](../../comparisons/640.gif) · [Hear A · WAV](../../comparisons/audio/640-a.wav) · [Hear B · WAV](../../comparisons/audio/640-b.wav) · [Measurements (TSV)](../../comparisons/measurements/640.tsv)

| A · Open field | B · Opposing cliffs |
| --- | --- |
| Three dry cracks mark the strikes. | Each strike returns first from the left cliff and then from the right. |

After the last strike at 2.67 seconds, count the separate replies. Two parallel voxel cliffs stand 155 metres apart. The ray tracer keeps paths with one or two reflections and uses a gentle distance curve so the distant returns remain audible. A zero means no return.

| Measurement | A | B |
| --- | ---: | ---: |
| Returns per strike | 0 | 4 |
| First return (µs) | 0 | 275,850.006 |
| Loudness (LUFS) | -22.8 | -25.1 |
| True peak (dBTP) | -3.1 | -3 |

`./capture --play 640` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

<a name="item-641"></a>

## Air absorption

**In short** — Air absorbs sound in transit, often taking more brightness out of distant sounds than bass.

[![Air absorption. A, left — Each of the three cracks retains its sharp edge. B, right — The edge softens as the source moves farther away.](../../comparisons/previews/641.png)](../../comparisons/641.gif)

<!-- capture 641 -->
**Listening test** · [Watch the GIF](../../comparisons/641.gif) · [Hear A · WAV](../../comparisons/audio/641-a.wav) · [Hear B · WAV](../../comparisons/audio/641-b.wav) · [Measurements (TSV)](../../comparisons/measurements/641.tsv)

| A · Unfiltered cracks | B · Air absorbs treble |
| --- | --- |
| Each of the three cracks retains its sharp edge. | The edge softens as the source moves farther away. |

Compare the first and last strikes at 5 and 500 metres. The test models three bands at 5, 150 and 500 metres and restores each strike's average power. For the final strike it reports the energy share from a high-pass filter and the model's treble loss before gain compensation.

| Measurement | A | B |
| --- | ---: | ---: |
| Treble energy (%) | 18.86 | 0.961 |
| Treble band loss (dB) | 0 | 45 |
| Loudness (LUFS) | -23.9 | -23.9 |
| True peak (dBTP) | -4 | -3 |

`./capture --play 641` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/echoes.cpp) · [↑ All options](#on-this-page)

## Further reading

[Reflection simulation](https://valvesoftware.github.io/steam-audio/doc/capi/guide.html) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)
