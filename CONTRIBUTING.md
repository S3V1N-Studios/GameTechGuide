[Home](README.md) · [Find an entry](INDEX.md) · [Play a comparison](game/README.md#play-a-comparison)

# Help improve the guide

“I watched the jump twice and still couldn’t tell when the button was pressed” is a useful bug report. [Open an issue](https://github.com/S3V1N-Studios/GameTechGuide/issues/new/choose) with the entry number or link, what you expected and what you saw or heard. If you can, name the object, word or instant that was hard to follow. For a device-specific problem, include the game or engine version, hardware and settings.

## Start with the player’s question

Pick one result a reader can check. For [coyote time](wiki/play/input.md#item-520), the question is “Will my jump still count just after I leave the ledge?” Point to the gold press mark. Say where each courier lands. Then explain how much extra time this example gives the player.

- Write the outcome in everyday language before introducing the technical name. Give the reader something to try and a reason to follow a related link.
- Preserve the entry number and its anchor, such as `item-520`. For a new entry, choose an unused number that fits the three-digit media names. Add the topic heading, image reference, page menu link, section link and [index](INDEX.md) entry. Keep the name and definition consistent everywhere.
- Edit the topic under [wiki](wiki) for surrounding explanations, links and sources. For captions, labels or alternative text, edit the tables below. The launcher replaces the image and the text between its capture comments wherever that comparison appears.

## Keep the two tables together

Use UTF-8, one row per ID in each file, with the existing headers and literal tabs. Keep fields on one line. Avoid Markdown table pipes in the prose. Write the full number as a decimal integer in the tables. Media filenames use three digits, so ID 14 becomes `014.png`.

| File | Fields in order | What they control |
| --- | --- | --- |
| [game/cases.tsv](game/cases.tsv) | `id`, `scene`, `frames`, `start`, `name`, `method` | The script, recording window, exact topic heading and one sentence telling the reader where or when to look or listen. |
| [game/panels.tsv](game/panels.tsv) | `id`, `left`, `right`, `result_a`, `result_b`, `context`, `kind`, `definition` | The title strip, two outcomes, a limitation or tradeoff, the type of evidence and the short definition. |

For `scene`, use the script filename without its extension, such as `run` for [game/run.gd](game/run.gd). Set `frames` to 1 for a PNG or 2–120 for a GIF. The first saved simulation tick is `start`, which can be zero. At 60 ticks per second, frame `k` uses tick `start + 5 × k`, counting from zero. A 21-frame loop starting at zero therefore covers ticks 0 through 100.

Keep `left` and `right` short enough to fit the title strip. Aim for 33 characters or fewer per side. Give each outcome its own concrete sentence. These two sentences supply both the visible A/B table and the image’s alternative text. Put the setup or caveat in `context`. Keep the plain-language `definition` in sync with the topic and index when you edit it.

Choose the `kind` that matches the evidence. Keep the [implementation list](IMPLEMENTATIONS.md) in sync. For a teaching model, add a matching `model-ID` anchor there and identify the missing step. To replace one, check the result against a separate reference, a measured intermediate value or the named product’s actual output. Explain the inputs and limits of any independent implementation. Include source, licensing and adaptation details for recorded inputs.

| Value | What to show |
| --- | --- |
| `game` | A visible effect or rule that actually runs in the scene. |
| `model` | A working simplification. State which inputs, steps or hardware features it represents and what it leaves out. |
| `meter` | A measurement or count from the scene. Identify the workload, units and how the value was obtained. |
| `audio` | Matching A and B WAVs, a listening cue and a text explanation for readers who cannot hear the change. |

## Build a fair comparison

[game/main.gd](game/main.gd) loads the named script and creates one instance per side. Implement `build(id, side, viewport)` and `tick(frame, keys, manual)`. Side A receives `false` and B receives `true`. Expect the first call to be `tick(0, {}, false)`. During manual play, `keys` contains `x`, `z` and `jump`. See [the platformer](game/run.gd) for an example and [the shared 3D scene](game/base.gd) for reusable props.

1. Match the scene, seed, camera, crop, time and input. Change one thing. If the subject is a preset, list the settings that change together. Check that the named technique really runs on the indicated side.
2. Show the cause before the effect. Leave time to see the shared input and the result. Label slow motion. For a magnified detail, enlarge the same region at the same instant on each side. Keep unrelated counters out of the way.
3. For measured work, repeat the same workload and record the test setup. A count of objects and a measurement of frame time answer different questions. For audio, implement `save_audio(path)` on both sides and return the save result. Export mono or stereo 16-bit PCM WAVs with matching sample rate, channel count and length. Drive sound, captions and meters from the same events.
4. Add a behavioral check in [game/tests.gd](game/tests.gd). Test the result you promised, such as one accepted jump, identical object counts or a label that fits its box. If the publication format changes, extend [game/test_wiki.py](game/test_wiki.py) to cover first publication, a repeat run and a partial update.

## Review what readers receive

Follow the [setup and recording instructions](game/README.md#what-you-need). Start with the IDs you changed. A small pilot can cover color, object counts, text, two jump timings and speech.

```sh
./capture --check
./capture --only 14,144,404,520,521,581
```

Inspect the actual files in `.captures/ready`. Automated checks can pass when a moving counter supplies the only difference.

- View the full image and a 360-pixel-wide preview of the pair. Cover the titles. Check the intended edge, object, action or number. Read the Markdown table too.
- Open the GIF and watch a complete loop. Check the input frame, the held result and the loop boundary. Make sure the still preview is useful and readers can choose when to start motion.
- Listen to both WAVs at the same comfortable volume. Confirm the cue and any intentional silence or identical audio. Check the explanation still works without sound.

### Try a blind read

As a proposed editorial exercise, hide the technical title and show the saved example to five people unfamiliar with the term. Ask each person what changed, where or when they noticed it, and why a player might care. For an optimization, ask what stayed the same and which number changed. If fewer than four can explain the result, revise the example and try again. Report the number of readers and their actual observations only if you ran the exercise.

For [presentation and latency](game/README.md#presentation-and-latency) and [DirectStorage](game/README.md#windows-sdk-examples), compare the displayed numbers with the matching file in `.captures/ready/measurements`. Keep the data and recording from the same run. Use the capture command to regenerate them together. Leave downloaded SDKs and local build products in the ignored cache.

### Voxel experiments

For [624–679](wiki/acoustics/README.md), keep the two WAVs, preview, GIF and measurement log from the same run. The capture step checks their hashes and recomputes timing summaries. Test 649 also exports a six-channel WAV. Keep the custom ear profile in local playback only. When changing the [audio route](game/native/acoustics/route.cpp), run `./capture --audio-benchmark --preview --loopback` and review both soundtracks, timings and missing returns together before updating the [recorded results](comparisons/measurements/acoustics).

For [584–623](wiki/voxel/README.md), keep the native image, measurement table and caption together. Run `./capture --only 585 --force` for a fresh sample, replacing 585 with the affected IDs. The launcher checks paired samples and generates the Markdown numbers from the same TSV as the replay. Keep correctness checks independent of which side wins a timing test.

Changes to the [shared valley](game/native/voxel/valley.cpp) or [tour](game/native/voxel/tour.cpp) can change both paths. Rerun `./capture --benchmark --preview`, inspect the animation and compare the edit frames. Keep the example summary, frame log, preview and [route table](wiki/voxel/README.md#follow-the-benchmark-route) together when updating the recorded run.

## Credit sources and submit

Link technical claims to relevant documentation, research or reproducible code. Preserve existing attribution. For outside footage, include the creator, source, permission to redistribute, version and test settings. Use the [matched footage importer](game/README.md#import-matched-footage) only for material you can share publicly. Keep private messages, account details and unlicensed assets out of recordings. A link to the original is welcome when redistribution is unavailable.

When all selected IDs are ready, run `./capture --apply --only 14,144,404,520,521,581` with your reviewed selection. Check the diff, including copies on the home and reading pages. Confirm the links, captions, alternative text and source credits survive a second application. Run `./capture --check` again. Submit a pull request with the IDs, the reader’s problem, reproduction commands, results and anything you could not verify. Leave `.captures` and `.game-cache` out of the commit.
