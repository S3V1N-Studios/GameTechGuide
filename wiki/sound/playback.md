[Home](../../README.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Avoid missing sounds and late effects

**Try this.** Trigger several effects while a warning plays. Make the warning easy to hear and check how soon the sound follows the button press.

## On this page

[Voice limiting and prioritization](#item-419) · [Voice virtualization](#item-420) · [Audio streaming](#item-421) · [Audio event middleware (FMOD Studio, Wwise)](#item-422) · [Audio buffer size](#item-423)

<a name="item-419"></a>

## Voice limiting and prioritization

**In short** — Cap how many sounds play at once and keep important ones like warning cues audible.

![Voice limiting and prioritization GIF. Without on the left, with on the right.](../../comparisons/419.gif)

<!-- capture 419 -->
**Game capture** · [Replay 419](../../game/README.md#play-a-comparison) · [Scene code](../../game/sound.gd)

Silent replay of live stereo output meters. In play mode, hold Tab to hear the right side. Release to hear the left.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-420"></a>

## Voice virtualization

**In short** — Stops spending work on an inaudible sound while tracking where it should resume if you move closer.

![Voice virtualization. Without — Process a silent sound. With — Keep time, skip silent work.](../../comparisons/420.png)

<!-- capture 420 -->
*Illustration* · [Contribute footage for 420](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-421"></a>

## Audio streaming

**In short** — Reads long sounds in small pieces as they play to save memory.

![Audio streaming. Without — Load a whole recording. With — Read it in small pieces.](../../comparisons/421.png)

<!-- capture 421 -->
*Illustration* · [Contribute footage for 421](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-422"></a>

## Audio event middleware (FMOD Studio, Wwise)

**In short** — Lets sound designers build reactions and mixes that game code can trigger with an event like opening a door.

![Audio event middleware (FMOD Studio, Wwise). Without — One sound per action. With — A designer combines reactions.](../../comparisons/422.png)

<!-- capture 422 -->
*Illustration* · [Contribute footage for 422](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-423"></a>

## Audio buffer size

**In short** — Controls how much sound is prepared ahead of time. Smaller buffers reduce delay but leave less room for a slow update.

![Audio buffer size. Without — Large buffer, longer delay. With — Small buffer, faster start.](../../comparisons/423.png)

<!-- capture 423 -->
*Illustration* · [Contribute footage for 423](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Sound effects and mixing](https://docs.godotengine.org/en/stable/tutorials/audio/audio_effects.html) · [Managing simultaneous sounds](https://dev.epicgames.com/documentation/en-us/unreal-engine/audio-engine-overview-in-unreal-engine)

---

[← Keep dialogue clear and music responsive](mix.md) · [Audio and music](README.md) · [A–Z](../../INDEX.md)
