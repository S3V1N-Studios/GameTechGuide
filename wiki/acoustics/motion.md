[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Hear weight and movement in first person

A boot hits the path, grit scatters and a pack swings back against the player. Listen to the space between impacts and to the quieter sounds after each step.

Compare [timing a step at sole contact](../movement/feet.md#item-364) and [choosing a footstep by surface](../sound/life.md#item-575). Here the individual layers respond to movement.

## On this page

[Layered procedural footsteps](#item-660) · [Wetness-dependent footsteps](#item-661) · [Gait-dependent movement audio](#item-662) · [Weight and equipment Foley](#item-663) · [Dynamic breathing and exertion](#item-664) · [Physics-based landing sounds](#item-665)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-660"></a>

## Layered procedural footsteps

**In short** — Builds each step from separate shoe, ground and loose particle sounds so each contact can vary.

[![Layered procedural footsteps. A, left — Each heel thumps before the toe rolls down. B, right — Stone resonates and small grains scatter outward under the same boot.](../../comparisons/previews/660.png)](../../comparisons/660.gif)

<!-- capture 660 -->
**Listening test** · [Watch the GIF](../../comparisons/660.gif) · [Hear A · WAV](../../comparisons/audio/660-a.wav) · [Hear B · WAV](../../comparisons/audio/660-b.wav) · [Measurements (TSV)](../../comparisons/measurements/660.tsv)

| A · Boot sole alone | B · Boot on loose gravel |
| --- | --- |
| Each heel thumps before the toe rolls down. | Stone resonates and small grains scatter outward under the same boot. |

Follow the left and right steps and listen for the short skitter after each heel strike. B adds two stone tones, a scuff and 22 grain contacts per step. Ground voices count those sounds over eight steps. The pair uses matched loudness.

| Measurement | A | B |
| --- | ---: | ---: |
| Ground voices | 0 | 200 |
| Loudness (LUFS) | -25.2 | -25.2 |
| True peak (dBTP) | -3.7 | -3 |

`./capture --play 660` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

<a name="item-661"></a>

## Wetness-dependent footsteps

**In short** — Uses the amount of water and mud underfoot to change each step.

[![Wetness-dependent footsteps. A, left — The same dry grit follows all eight contacts. B, right — The grit softens, mud releases with a pop and the last two steps send droplets sideways.](../../comparisons/previews/661.png)](../../comparisons/661.gif)

<!-- capture 661 -->
**Listening test** · [Watch the GIF](../../comparisons/661.gif) · [Hear A · WAV](../../comparisons/audio/661-a.wav) · [Hear B · WAV](../../comparisons/audio/661-b.wav) · [Measurements (TSV)](../../comparisons/measurements/661.tsv)

| A · Dry stone throughout | B · Damp stone, mud and puddle |
| --- | --- |
| The same dry grit follows all eight contacts. | The grit softens, mud releases with a pop and the last two steps send droplets sideways. |

Use the identical first second as a reference. Listen for suction in the third second and the splash in the fourth. The ground changes every two steps. Depths of 0, 1, 6 and 21 mm control grit damping and droplet count. A separate mud control adds suction as the boot lifts.

| Measurement | A | B |
| --- | ---: | ---: |
| Wet contacts | 0 | 6 |
| Droplets | 0 | 116 |
| Loudness (LUFS) | -25.2 | -24.8 |
| True peak (dBTP) | -3 | -5 |

`./capture --play 661` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

<a name="item-662"></a>

## Gait-dependent movement audio

**In short** — Changes step timing, pressure and the roll from heel to toe as a player changes pace.

[![Gait-dependent movement audio. A, left — Boots hit the ground every half second. B, right — A quiet crouch becomes a walk and a sprint, then a scrape replaces the steps.](../../comparisons/previews/662.png)](../../comparisons/662.gif)

<!-- capture 662 -->
**Listening test** · [Watch the GIF](../../comparisons/662.gif) · [Hear A · WAV](../../comparisons/audio/662-a.wav) · [Hear B · WAV](../../comparisons/audio/662-b.wav) · [Measurements (TSV)](../../comparisons/measurements/662.tsv)

| A · Steady walk | B · Crouch, walk, run and slide |
| --- | --- |
| Boots hit the ground every half second. | A quiet crouch becomes a walk and a sprint, then a scrape replaces the steps. |

Count the contacts during the third second. Follow the pitch of the slide as the player slows. The step counter integrates distance using the current speed and step length. The shortest gap is measured between consecutive contacts. Friction during braking follows the falling speed.

| Measurement | A | B |
| --- | ---: | ---: |
| Shortest step gap (ms) | 500 | 257.146 |
| Braking interval (µs) | 0 | 750,000 |
| Loudness (LUFS) | -27.9 | -22.5 |
| True peak (dBTP) | -7.3 | -3 |

`./capture --play 662` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

<a name="item-663"></a>

## Weight and equipment Foley

**In short** — Adds the motion of clothing and carried objects to the sound of walking.

[![Weight and equipment Foley. A, left — Only the boots mark the pace. B, right — Heavier steps move cloth, tug a strap and rattle buckles.](../../comparisons/previews/663.png)](../../comparisons/663.gif)

<!-- capture 663 -->
**Listening test** · [Watch the GIF](../../comparisons/663.gif) · [Hear A · WAV](../../comparisons/audio/663-a.wav) · [Hear B · WAV](../../comparisons/audio/663-b.wav) · [Measurements (TSV)](../../comparisons/measurements/663.tsv)

| A · Unloaded walk | B · Carry a 22 kg pack |
| --- | --- |
| Only the boots mark the pace. | Heavier steps move cloth, tug a strap and rattle buckles. |

Listen just before the boot lands for the rustle and just after it for a pair of metal tones. A 70 kg walker follows the same eight contacts. A damped spring simulates vertical pack motion in one millisecond steps. The speed at each strap stop drives the buckle sounds.

| Measurement | A | B |
| --- | ---: | ---: |
| Pack strikes | 0 | 8 |
| Peak strike speed (m/s) | 0 | 0.454 |
| Loudness (LUFS) | -25.4 | -22.5 |
| True peak (dBTP) | -4.4 | -3 |

`./capture --play 663` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

<a name="item-664"></a>

## Dynamic breathing and exertion

**In short** — Synthesizes air passing through the throat and mouth as activity, stamina and injury change.

[![Dynamic breathing and exertion. A, left — The same interval separates each breath. B, right — Breaths come faster, grow stronger and catch briefly before the runner slows.](../../comparisons/previews/664.png)](../../comparisons/664.gif)

<!-- capture 664 -->
**Listening test** · [Watch the GIF](../../comparisons/664.gif) · [Hear A · WAV](../../comparisons/audio/664-a.wav) · [Hear B · WAV](../../comparisons/audio/664-b.wav) · [Measurements (TSV)](../../comparisons/measurements/664.tsv)

| A · Steady breathing | B · Sprint and recovery |
| --- | --- |
| The same interval separates each breath. | Breaths come faster, grow stronger and catch briefly before the runner slows. |

Follow the change from the brighter inhale to the lower exhale. Compare the rate after the first full second. The sprint begins at 1.35 seconds and ends at 3.36 seconds. Effort drains stamina and an injury cue at 2.56 seconds interrupts the next inhale. Peak rate is the fastest setting of the air model during the clip.

| Measurement | A | B |
| --- | ---: | ---: |
| Peak breathing rate (breaths/min) | 28 | 72.854 |
| Inhales | 2 | 4 |
| Loudness (LUFS) | -25.4 | -20 |
| True peak (dBTP) | -12.2 | -4 |

`./capture --play 664` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

<a name="item-665"></a>

## Physics-based landing sounds

**In short** — Uses the speed at touchdown and the ground material to shape a landing sound.

[![Physics-based landing sounds. A, left — Every landing has the response of a 43 cm drop onto soil. B, right — The player lands on snow, soil, boards and loose rock from increasing heights.](../../comparisons/previews/665.png)](../../comparisons/665.gif)

<!-- capture 665 -->
**Listening test** · [Watch the GIF](../../comparisons/665.gif) · [Hear A · WAV](../../comparisons/audio/665-a.wav) · [Hear B · WAV](../../comparisons/audio/665-b.wav) · [Measurements (TSV)](../../comparisons/measurements/665.tsv)

| A · One drop height and soil | B · Four heights and surfaces |
| --- | --- |
| Every landing has the response of a 43 cm drop onto soil. | The player lands on snow, soil, boards and loose rock from increasing heights. |

Compare the matching second landing, the ring of wood on the third and the gravel spray on the last. A 75 kg body falls from rest. B varies height from 12 cm to 2.31 m. Descent speed sets the timing between feet and impact energy changes the strength of each contact.

| Measurement | A | B |
| --- | ---: | ---: |
| Peak descent speed (m/s) | 2.905 | 6.732 |
| Peak impact energy (J) | 316.373 | 1,699.582 |
| Loudness (LUFS) | -31.9 | -25.8 |
| True peak (dBTP) | -13.3 | -3 |

`./capture --play 665` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/motion.cpp) · [↑ All options](#on-this-page)

## Further reading

[Object interaction and Foley](https://www.gdcvault.com/play/1012708/Materials-vs-Audio-Object-Interaction) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)
