[Home](../../README.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep dialogue clear and music responsive

**Try this.** Play a quiet line over a loud scene at low volume. Keep words clear without making music pump up and down between syllables.

## On this page

**Try first** · [Speech drowned out by background noise](#item-581) — Sidechain Ducking

**If the problem persists** · [Loud peaks distort](#item-417) — Limiter

**Go deeper** · [Change musical layers on a beat](#item-573) — Adaptive Music

[Audio buses / submixes](#item-415) · [Dynamic range compression / night mode](#item-416) · [Limiter](#item-417) · [Dynamic Mixing](#item-574) · [Sidechain Ducking](#item-581) · [Adaptive Music](#item-573) · [Sound Bridge (Audio Pre-Lap)](#item-580)

<a name="item-415"></a>

## Audio buses / submixes

**In short** — Route groups of sounds through shared controls so players can adjust voices, effects and music separately.

[![Audio buses / submixes. A, left — Lowering the mix turns down wind, surf and speech together. B, right — The effects fader lowers wind and surf while the voice stays level.](../../comparisons/previews/415.png)](../../comparisons/415.gif)

<!-- capture 415 -->
**Listening test** · [Watch the GIF](../../comparisons/415.gif) · [Hear A · WAV](../../comparisons/audio/415-a.wav) · [Hear B · WAV](../../comparisons/audio/415-b.wav)

| A · One shared fader | B · Separate effects fader |
| --- | --- |
| Lowering the mix turns down wind, surf and speech together. | The effects fader lowers wind and surf while the voice stays level. |

Follow the two faders as the voice says “Watch the gate!” The mixer sums wind and surf before applying the effects gain and uses synthesized speech.

`./capture --play 415` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-416"></a>

## Dynamic range compression / night mode

**In short** — Reduces the gap between quiet and loud sounds so dialogue stays audible without explosions getting too loud.

[![Dynamic range compression / night mode. A, left — Quiet hits have much smaller peaks than loud hits. B, right — The soft and loud peaks move closer together.](../../comparisons/previews/416.png)](../../comparisons/416.gif)

<!-- capture 416 -->
**Listening test** · [Watch the GIF](../../comparisons/416.gif) · [Hear A · WAV](../../comparisons/audio/416-a.wav) · [Hear B · WAV](../../comparisons/audio/416-b.wav)

| A · Quiet and loud hits | B · Compressed hits |
| --- | --- |
| Quiet hits have much smaller peaks than loud hits. | The soft and loud peaks move closer together. |

Compare alternating peaks on the same two-second scale. This simplified compressor applies a four-to-one ratio above threshold and matches average power across the pair.

`./capture --play 416` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

**Related choices**

- [Limiter](../../wiki/sound/mix.md#item-417) — Keeps sudden peaks from exceeding a chosen level when many loud sounds play together.
- [Sidechain Ducking](../../wiki/sound/mix.md#item-581) — Uses one sound to turn another down automatically, like lowering the wind while someone speaks and bringing it back afterward.

[↑ All options](#on-this-page)

<a name="item-417"></a>

## Limiter

**In short** — Keeps sudden peaks from exceeding a chosen level when many loud sounds play together.

[![Limiter. A, left — The loud hits rise above the selected ceiling. B, right — The limiter lowers the gain of each loud hit to keep its peak at or below the line.](../../comparisons/previews/417.png)](../../comparisons/417.gif)

<!-- capture 417 -->
**Listening test** · [Watch the GIF](../../comparisons/417.gif) · [Hear A · WAV](../../comparisons/audio/417-a.wav) · [Hear B · WAV](../../comparisons/audio/417-b.wav)

| A · Peaks pass the line | B · Limited peaks |
| --- | --- |
| The loud hits rise above the selected ceiling. | The limiter lowers the gain of each loud hit to keep its peak at or below the line. |

Compare each spike with the gold ceiling line on the peak graph. The limiter uses a short lookahead and a gradual release on each prerecorded synthetic hit.

`./capture --play 417` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-574"></a>

## Dynamic Mixing

**In short** — Adjusts the balance of sounds as the action changes, like quieting the wind near a warning bell.

[![Dynamic Mixing. A, left — Wind competes with the bell throughout the walk. B, right — The wind level drops close to the bell and returns on departure.](../../comparisons/previews/574.png)](../../comparisons/574.gif)

<!-- capture 574 -->
**Listening test** · [Watch the GIF](../../comparisons/574.gif) · [Hear A · WAV](../../comparisons/audio/574-a.wav) · [Hear B · WAV](../../comparisons/audio/574-b.wav)

| A · Wind stays loud | B · Wind fades near the bell |
| --- | --- |
| Wind competes with the bell throughout the walk. | The wind level drops close to the bell and returns on departure. |

Follow the wind trace as the courier approaches and leaves the bell. Distance controls the mix even between rings of the bell.

`./capture --play 574` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#dynamic-mixing) · [↑ All options](#on-this-page)

<a name="item-581"></a>

## Sidechain Ducking

**In short** — Uses one sound to turn another down automatically, like lowering the wind while someone speaks and bringing it back afterward.

[![Sidechain Ducking. A, left — Wind and surf compete with the spoken warning. B, right — The background falls during the warning and recovers afterward.](../../comparisons/previews/581.png)](../../comparisons/581.gif)

<!-- capture 581 -->
**Listening test** · [Watch the GIF](../../comparisons/581.gif) · [Hear A · WAV](../../comparisons/audio/581-a.wav) · [Hear B · WAV](../../comparisons/audio/581-b.wav)

| A · Steady background | B · Speech ducks the background |
| --- | --- |
| Wind and surf compete with the spoken warning. | The background falls during the warning and recovers afterward. |

Follow the background trace through “Watch the gate!” and the pause after the last word. The level of the synthesized voice drives the reduction and a slow release brings the background back.

`./capture --play 581` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

**Related choices**

- [Audio buses / submixes](../../wiki/sound/mix.md#item-415) — Route groups of sounds through shared controls so players can adjust voices, effects and music separately.
- [Limiter](../../wiki/sound/mix.md#item-417) — Keeps sudden peaks from exceeding a chosen level when many loud sounds play together.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#sidechain-ducking) · [↑ All options](#on-this-page)

<a name="item-573"></a>

## Adaptive Music

**In short** — Changes musical layers or sections in response to play, like adding tension when danger approaches.

[![Adaptive Music. A, left — The bass loop continues unchanged as the courier crosses the light. B, right — Quick plucked notes join the same bass loop on the next beat and stop on the beat after the courier leaves.](../../comparisons/previews/573.png)](../../comparisons/573.gif)

<!-- capture 573 -->
**Listening test** · [Watch the GIF](../../comparisons/573.gif) · [Hear A · WAV](../../comparisons/audio/573-a.wav) · [Hear B · WAV](../../comparisons/audio/573-b.wav)

| A · Steady bass loop | B · Add plucks on the beat |
| --- | --- |
| The bass loop continues unchanged as the courier crosses the light. | Quick plucked notes join the same bass loop on the next beat and stop on the beat after the courier leaves. |

Listen for the green plucks from 1 to 2.5 seconds and compare their timing with the red danger bar. The game synthesizes both parts at 120 beats per minute, so a change can wait up to half a second for the next beat.

`./capture --play 573` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#adaptive-music) · [↑ All options](#on-this-page)

<a name="item-580"></a>

## Sound Bridge (Audio Pre-Lap)

**In short** — Starts a sound from the next scene early so the transition feels connected.

[![Sound Bridge (Audio Pre-Lap). A, left — The waves begin as the beach appears. B, right — The waves arrive while the doorway is still on screen.](../../comparisons/previews/580.png)](../../comparisons/580.gif)

<!-- capture 580 -->
**Listening test** · [Watch the GIF](../../comparisons/580.gif) · [Hear A · WAV](../../comparisons/audio/580-a.wav) · [Hear B · WAV](../../comparisons/audio/580-b.wav)

| A · Surf starts on the cut | B · Surf starts before the cut |
| --- | --- |
| The waves begin as the beach appears. | The waves arrive while the doorway is still on screen. |

Watch the playhead cross the surf bar relative to the white cut line at two seconds. Both shots use the same generated surf with a short fade starting 750 ms earlier on the right.

`./capture --play 580` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=audio#sound-bridge-audio-pre-lap) · [↑ All options](#on-this-page)

## Further reading

[Sound effects and mixing](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html) · [Managing simultaneous sounds](https://dev.epicgames.com/documentation/en-us/unreal-engine/audio-engine-overview-in-unreal-engine) · [Positional sound and acoustics](https://valvesoftware.github.io/steam-audio/)

---

[← Make the world sound alive](life.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [Avoid missing sounds and late effects →](playback.md)
