[Home](../../README.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Avoid missing sounds and late effects

**Try this.** Trigger several effects while a warning plays. Make the warning easy to hear and check how soon the sound follows the button press.

## On this page

**Try first** · [Too many sounds play at once](#item-419) — Voice limiting and prioritization

**If the problem persists** · [Stop processing distant sounds](#item-420) — Voice virtualization

**Go deeper** · [Balance delay against audio dropouts](#item-423) — Audio buffer size

[Voice limiting and prioritization](#item-419) · [Voice virtualization](#item-420) · [Audio streaming](#item-421) · [Audio event middleware (FMOD Studio, Wwise)](#item-422) · [Audio buffer size](#item-423)

<a name="item-419"></a>

## Voice limiting and prioritization

**In short** — Cap how many sounds play at once and keep important ones like warning cues audible.

[![Voice limiting and prioritization. A, left — The warning competes with the motor, wind and surf. B, right — The alert takes a slot and pushes a lower priority sound out of the mix.](../../comparisons/previews/419.png)](../../comparisons/419.gif)

<!-- capture 419 -->
**Listening test** · [Watch the GIF](../../comparisons/419.gif) · [Hear A · WAV](../../comparisons/audio/419-a.wav) · [Hear B · WAV](../../comparisons/audio/419-b.wav)

| A · All sounds play | B · Two voice slots |
| --- | --- |
| The warning competes with the motor, wind and surf. | The alert takes a slot and pushes a lower priority sound out of the mix. |

Watch which two sounds keep their slots when the alert appears. The mixer ranks simultaneous sources by assigned priority and restores the next one when the alert ends.

`./capture --play 419` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-420"></a>

## Voice virtualization

**In short** — Skips mixing a sound while it is inaudible. Its clock keeps running so it comes back at the right moment.

[![Voice virtualization. A, left — The mixer keeps processing the engine at zero volume. B, right — The engine clock keeps running while the mixer skips silent blocks.](../../comparisons/previews/420.png)](../../comparisons/420.gif)

<!-- capture 420 -->
**Listening test** · [Watch the GIF](../../comparisons/420.gif) · [Hear A · WAV](../../comparisons/audio/420-a.wav) · [Hear B · WAV](../../comparisons/audio/420-b.wav)

| A · Mix even beyond range | B · Skip the silent engine |
| --- | --- |
| The mixer keeps processing the engine at zero volume. | The engine clock keeps running while the mixer skips silent blocks. |

Watch the block counts separate beyond the gold line, then listen for the same engine phase on return. The WAVs match exactly because both engines use the same clock, and the block count measures work in this mixer only.

`./capture --play 420` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-421"></a>

## Audio streaming

**In short** — Reads long sounds in small pieces as they play to save memory.

[![Audio streaming. A, left — The full wind recording takes 960 kB of source memory. B, right — The same wind plays from a 28.8 kB buffer that refills in chunks.](../../comparisons/previews/421.png)](../../comparisons/421.gif)

<!-- capture 421 -->
**Listening test** · [Watch the GIF](../../comparisons/421.gif) · [Hear A · WAV](../../comparisons/audio/421-a.wav) · [Hear B · WAV](../../comparisons/audio/421-b.wav)

| A · Load 20 seconds at once | B · Refill a 600 ms buffer |
| --- | --- |
| The full wind recording takes 960 kB of source memory. | The same wind plays from a 28.8 kB buffer that refills in chunks. |

Watch the right bar refill near the white line as both playheads keep moving. This example generates 24 kHz mono wind in sequence and counts only decoded source bytes, excluding the stereo output and any disk overhead.

`./capture --play 421` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-422"></a>

## Audio event middleware (FMOD Studio, Wwise)

**In short** — Lets sound designers build reactions and mixes that game code can trigger with an event like opening a door.

[![Audio event middleware (FMOD Studio, Wwise). A, left — Both doors play the same type of latch effect. B, right — The Door.Open event adds a creak for wood and a ring for steel.](../../comparisons/previews/422.png)](../../comparisons/422.gif)

<!-- capture 422 -->
**Listening test** · [Watch the GIF](../../comparisons/422.gif) · [Hear A · WAV](../../comparisons/audio/422-a.wav) · [Hear B · WAV](../../comparisons/audio/422-b.wav)

| A · Play one latch sound | B · Post a door event |
| --- | --- |
| Both doors play the same type of latch effect. | The Door.Open event adds a creak for wood and a ring for steel. |

Listen for the tail after the latch and check which material the second door sends. This small Godot event dispatcher demonstrates parameter routing without running FMOD Studio or Wwise.

`./capture --play 422` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-423"></a>

## Audio buffer size

**In short** — Controls how much sound is prepared ahead of time. Smaller buffers reduce delay but leave less room for a slow update.

[![Audio buffer size. A, left — Clicks wait 133 ms and the queue covers the refill stall. B, right — Clicks wait 33 ms and the queue runs dry once during the stall.](../../comparisons/previews/423.png)](../../comparisons/423.gif)

<!-- capture 423 -->
**Listening test** · [Watch the GIF](../../comparisons/423.gif) · [Hear A · WAV](../../comparisons/audio/423-a.wav) · [Hear B · WAV](../../comparisons/audio/423-b.wav)

| A · Queue 3,200 samples | B · Queue 800 samples |
| --- | --- |
| Clicks wait 133 ms and the queue covers the refill stall. | Clicks wait 33 ms and the queue runs dry once during the stall. |

Compare the button and click marks, then check the missing samples near two seconds. This 24 kHz queue inserts silence during an underrun and measures queue delay only, excluding hardware latency.

`./capture --play 423` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/ears.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Sound effects and mixing](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html) · [Managing simultaneous sounds](https://dev.epicgames.com/documentation/en-us/unreal-engine/audio-engine-overview-in-unreal-engine)

---

[← Keep dialogue clear and music responsive](mix.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md)
