[Home](../../README.md) · [First-person audio](README.md) · [A–Z](../../INDEX.md) · [Benchmark setup](../../game/README.md#first-person-audio-benchmark)

# Keep important cues clear under load

Try to pick out a warning over a motor. Then listen to a rockfall and check what it costs to give each stone its own position.

In 675, 676 and 678 the two WAV files are intentionally identical. Look at the time and work in the tables. The other tests change the signal. Check [voice limiting](../sound/playback.md#item-419) and [virtualization](../sound/playback.md#item-420) for simpler alternatives.

## On this page

[Context-aware sound prioritization](#item-672) · [Frequency-selective ducking](#item-673) · [Audio level of detail](#item-674) · [Asynchronous acoustic simulation](#item-675) · [Incremental acoustic chunk updates](#item-676) · [Audio emitter clustering](#item-677) · [Real audio performance profiling](#item-678) · [Hearing accessibility and output calibration](#item-679)

**Listen at a fixed volume.** Each pair lasts four seconds. The still sets the scene. The moving cursor follows the two channel traces. Pick **Hear A** or **Hear B** for sound, or hold Tab for B during [live playback](../../game/README.md#first-person-audio-benchmark).

<a name="item-672"></a>

## Context-aware sound prioritization

**In short** — The mixer uses what is happening in the game to decide which sounds need the player's attention.

[![Context-aware sound prioritization. A, left — Both carts signal together at equal levels. B, right — The warning from the approaching cart stands out.](../../comparisons/previews/672.png)](../../comparisons/672.gif)

<!-- capture 672 -->
**Listening test** · [Watch the GIF](../../comparisons/672.gif) · [Hear A · WAV](../../comparisons/audio/672-a.wav) · [Hear B · WAV](../../comparisons/audio/672-b.wav) · [Measurements (TSV)](../../comparisons/measurements/672.tsv)

| A · Equal horn levels | B · Collision course first |
| --- | --- |
| Both carts signal together at equal levels. | The warning from the approaching cart stands out. |

Listen for two warnings on the left and then two on the right. Closest approach over the next second decides which cart passes within a metre. The percentage measures the threatening horn's share of the two signals' separate energies before the motor joins them.

| Measurement | A | B |
| --- | ---: | ---: |
| Threat power share (%) | 50 | 99.106 |
| Loudness (LUFS) | -20 | -22.6 |
| True peak (dBTP) | -11 | -11.8 |

`./capture --play 672` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-673"></a>

## Frequency-selective ducking

**In short** — Ducking can leave space for a warning by lowering only the part of a competing sound that masks it.

[![Frequency-selective ducking. A, left — The low motor throb fades with each warning. B, right — The motor keeps running under a clearer double beep.](../../comparisons/previews/673.png)](../../comparisons/673.gif)

<!-- capture 673 -->
**Listening test** · [Watch the GIF](../../comparisons/673.gif) · [Hear A · WAV](../../comparisons/audio/673-a.wav) · [Hear B · WAV](../../comparisons/audio/673-b.wav) · [Measurements (TSV)](../../comparisons/measurements/673.tsv)

| A · Turn down the whole pump | B · Cut the warning band |
| --- | --- |
| The low motor throb fades with each warning. | The motor keeps running under a clearer double beep. |

Listen to the bass between and beneath the warning pulses. The same detector reduces either the whole pump or a band around 1,200 Hz. The percentage compares low-pass RMS levels in the pump before and after processing during deep cuts.

| Measurement | A | B |
| --- | ---: | ---: |
| Bass retained (%) | 12.704 | 99.752 |
| Loudness (LUFS) | -21.9 | -20 |
| True peak (dBTP) | -12.5 | -10.5 |

`./capture --play 673` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-674"></a>

## Audio level of detail

**In short** — An audio engine can spend less processing time on distant sounds and preserve nearby detail.

[![Audio level of detail. A, left — All the falling stones keep their bright edges and echoes. B, right — The distant shower sounds softer around the four nearby impacts.](../../comparisons/previews/674.png)](../../comparisons/674.gif)

<!-- capture 674 -->
**Listening test** · [Watch the GIF](../../comparisons/674.gif) · [Hear A · WAV](../../comparisons/audio/674-a.wav) · [Hear B · WAV](../../comparisons/audio/674-b.wav) · [Measurements (TSV)](../../comparisons/measurements/674.tsv)

| A · 32 full-detail sources | B · Simplify distant sounds |
| --- | --- |
| All the falling stones keep their bright edges and echoes. | The distant shower sounds softer around the four nearby impacts. |

Listen behind the nearest stones for a change in the high-frequency crackle. Above 15 metres the second mixer uses a 12 kHz copy without reflection taps. Times cover each 256-sample stereo block including interpolation. Both source rates are prepared before timing.

| Measurement | A | B |
| --- | ---: | ---: |
| Mix block (µs) · median of 750 | 5.779 | 1.863 |
| Full rate voices | 32 | 4 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -8.1 | -6.7 |

`./capture --play 674` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-675"></a>

## Asynchronous acoustic simulation

**In short** — Another thread can compute the next acoustic response while the sound thread plays the current one.

[![Asynchronous acoustic simulation. A, left — The mixer checks 144 paths before filtering the pump. B, right — A worker checks the next position while the mixer uses the ready result.](../../comparisons/previews/675.png)](../../comparisons/675.gif)

<!-- capture 675 -->
**Listening test** · [Watch the GIF](../../comparisons/675.gif) · [Hear A · WAV](../../comparisons/audio/675-a.wav) · [Hear B · WAV](../../comparisons/audio/675-b.wav) · [Measurements (TSV)](../../comparisons/measurements/675.tsv)

| A · Update inside mixer | B · Worker looks ahead |
| --- | --- |
| The mixer checks 144 paths before filtering the pump. | A worker checks the next position while the mixer uses the ready result. |

Listen for the pump through the opening twice, then compare both timing rows. A known route allows one block of lookahead. The mixer clock excludes the sequencer's wait for the worker, while request to output includes scheduling, overlap and waiting. Both recordings use the same 750 responses and match exactly.

| Measurement | A | B |
| --- | ---: | ---: |
| Mixer block (µs) · median of 750 | 11.439 | 0.426 |
| Request to output (µs) · median of 750 | 11.439 | 15.72 |
| Worker requests | 0 | 750 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -8.3 | -8.3 |

`./capture --play 675` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-676"></a>

## Incremental acoustic chunk updates

**In short** — Store the way sound crosses small parts of a wall so that an edit only requires recomputing the parts it touches.

[![Incremental acoustic chunk updates. A, left — Every edit rebuilds the wall data for all 72 chunks. B, right — Each edit updates only the two chunks that share the hole.](../../comparisons/previews/676.png)](../../comparisons/676.gif)

<!-- capture 676 -->
**Listening test** · [Watch the GIF](../../comparisons/676.gif) · [Hear A · WAV](../../comparisons/audio/676-a.wav) · [Hear B · WAV](../../comparisons/audio/676-b.wav) · [Measurements (TSV)](../../comparisons/measurements/676.tsv)

| A · Rebuild all chunks | B · Update changed chunks |
| --- | --- |
| Every edit rebuilds the wall data for all 72 chunks. | Each edit updates only the two chunks that share the hole. |

Hear the opening widen for two seconds and close again, then compare rebuild time. Each trial times a two-cell edit and refresh of the solid counts along parallel rays through eight-cell chunks. All cached counts match after every edit, and the time excludes checks and audio filtering. The two recordings are identical.

| Measurement | A | B |
| --- | ---: | ---: |
| Edit and rebuild (µs) · median of 120 | 4.475 | 0.148 |
| Chunks per edit | 72 | 2 |
| Loudness (LUFS) | -21.5 | -21.5 |
| True peak (dBTP) | -3 | -3 |

`./capture --play 676` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-677"></a>

## Audio emitter clustering

**In short** — Clustering combines nearby sounds before spatial processing, trading precise placement for fewer calculations.

[![Audio emitter clustering. A, left — Each falling stone gets its own level, pan and echo. B, right — Nearby stones share one position and echo per group.](../../comparisons/previews/677.png)](../../comparisons/677.gif)

<!-- capture 677 -->
**Listening test** · [Watch the GIF](../../comparisons/677.gif) · [Hear A · WAV](../../comparisons/audio/677-a.wav) · [Hear B · WAV](../../comparisons/audio/677-b.wav) · [Measurements (TSV)](../../comparisons/measurements/677.tsv)

| A · 48 separate stones | B · Four spatial groups |
| --- | --- |
| Each falling stone gets its own level, pan and echo. | Nearby stones share one position and echo per group. |

Compare the position of the isolated stones at the start and end of the rockfall. The second mixer groups sources by side and depth. Each 256-sample block includes summing tracks, applying delays and mixing stereo. Source clips and fixed group centers are prepared beforehand.

| Measurement | A | B |
| --- | ---: | ---: |
| Mix block (µs) · median of 750 | 12.756 | 2.231 |
| Spatial voices | 48 | 4 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -3.4 | -4.7 |

`./capture --play 677` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-678"></a>

## Real audio performance profiling

**In short** — Profiling records how much time mixing takes. Detailed timing can itself add work to playback.

[![Real audio performance profiling. A, left — The mixer times a complete block of sound. B, right — The mixer also records each voice's time and position in the stream.](../../comparisons/previews/678.png)](../../comparisons/678.gif)

<!-- capture 678 -->
**Listening test** · [Watch the GIF](../../comparisons/678.gif) · [Hear A · WAV](../../comparisons/audio/678-a.wav) · [Hear B · WAV](../../comparisons/audio/678-b.wav) · [Measurements (TSV)](../../comparisons/measurements/678.tsv)

| A · Block timer only | B · Trace every voice |
| --- | --- |
| The mixer times a complete block of sound. | The mixer also records each voice's time and position in the stream. |

The sound should match exactly as the load doubles every 0.8 seconds. Both sides time 750 blocks of 256 samples with 32 to 512 voices. The trace size counts stored records and the budget counts blocks taking longer than 5.33 ms. This offline test measures profiling overhead and cannot detect hardware underruns.

| Measurement | A | B |
| --- | ---: | ---: |
| Mix block (µs) · median of 750 | 12.906 | 17.296 |
| Trace entries | 0 | 148,800 |
| Trace payload (bytes) | 0 | 2,380,800 |
| Over budget (blocks) | 0 | 0 |
| Loudness (LUFS) | -20 | -20 |
| True peak (dBTP) | -9.6 | -9.6 |

`./capture --play 678` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

<a name="item-679"></a>

## Hearing accessibility and output calibration

**In short** — Mono playback, separate category levels and channel trims can help players catch cues even if they listen on one side.

[![Hearing accessibility and output calibration. A, left — Warnings alternate between the quieter right channel and the left. B, right — Both channels carry every warning over a quieter motor.](../../comparisons/previews/679.png)](../../comparisons/679.gif)

<!-- capture 679 -->
**Listening test** · [Watch the GIF](../../comparisons/679.gif) · [Hear A · WAV](../../comparisons/audio/679-a.wav) · [Hear B · WAV](../../comparisons/audio/679-b.wav) · [Measurements (TSV)](../../comparisons/measurements/679.tsv)

| A · Stereo on uneven channels | B · Balanced mono and trims |
| --- | --- |
| Warnings alternate between the quieter right channel and the left. | Both channels carry every warning over a quieter motor. |

Listen to the left channel for the first and third double beep. The right output has 70% of the left gain in this model. A preset adjusts category levels, folds to mono and matches both sides to the quieter output. The percentage measures how much of a right-only cue reaches the left channel by RMS level.

| Measurement | A | B |
| --- | ---: | ---: |
| R cue in left ear (%) | 0 | 70 |
| Loudness (LUFS) | -20 | -25.5 |
| True peak (dBTP) | -8 | -17.4 |

`./capture --play 679` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/acoustics.gd) · [Native runner](../../game/native/acoustics/main.cpp) · [Test setup](../../game/README.md#first-person-audio-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/acoustics/mix.cpp) · [↑ All options](#on-this-page)

## Further reading

[Player audio controls](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/105) · [How the results are measured](../../game/README.md#first-person-audio-benchmark)
