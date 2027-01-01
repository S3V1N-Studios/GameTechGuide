[Home](README.md) · [A–Z](INDEX.md)

# Reading a comparison

Start with something you can see, hear or feel. If you keep missing jumps, open [Make buttons and aiming feel right](wiki/play/input.md). You can fix two very different problems with a tiny change in timing.

| When you press jump | What happens now | What to try |
| --- | --- | --- |
| Just **after leaving** the ledge | Nothing happens because you’re in the air. | [Coyote time](wiki/play/input.md#item-520) accepts a late press. |
| Just **before landing** | Nothing happens because you haven’t landed yet. | [Input buffering](wiki/play/input.md#item-521) saves an early press. |

[![Input Buffering. A, left — The courier lands and stays on the lower deck. B, right — The stored press launches a jump as soon as the courier can jump again.](comparisons/previews/521.png)](comparisons/521.gif)

<!-- capture 521 -->
**Gameplay** · [Watch the GIF](comparisons/521.gif)

| A · Early tap discarded | B · Remember the tap |
| --- | --- |
| The courier lands and stays on the lower deck. | The stored press launches a jump as soon as the courier can jump again. |

Watch for the gold tap just before touchdown and compare the final height. The buffer keeps a press for up to nine ticks and this one waits four ticks before use.

`./capture --play 521` · [How to replay](game/README.md#play-a-comparison) · [Scene code](game/run.gd)
<!-- /capture -->

## Which problem do you have?

| Question | One possibility | Another possibility |
| --- | --- | --- |
| When does the image break up? | [The road looks blurry while still](wiki/surfaces/coverage.md#item-259). Compare how the texture is filtered at an angle. | [Edges shimmer as you move](wiki/picture/jaggies.md#item-213). Look at how much the view changes between frames. |
| What feels slow? | [The player responds late](wiki/speed/display.md#item-321). Follow the wait between a press and a visible action. | [The picture looks choppy](wiki/speed/measure.md#item-315). Compare the spaces between updates. |
| Why did the guard stop? | [It cannot find a route](wiki/logic/routes.md#item-371). Check the walkable path around the obstacle. | [It forgot the player](wiki/logic/decisions.md#item-381). Check the last sighting and how long it lasts. |
| Why is the voice hard to hear? | [Other sounds cover the words](wiki/sound/mix.md#item-581). Turn the background down while the voice is speaking. | [The listener needs the words on screen](wiki/play/access.md#item-406). Keep dialogue readable with the volume off. |

## What the pictures mean

Read **A on the left** and **B on the right**. Both sides use the same test. The two headings identify the change. Sometimes both are good choices. If you prefer still images, the preview and the two sentences under it give you the result without playing a loop.

- **Gameplay** shows the game doing the work. Select **Watch the GIF** for movement. Some loops hold the outcome to make a short event easier to spot. Use the local replay to judge timing.
- **Measured in this scene** shows a count or duration from this particular test. When the pictures match, compare the numbers and their units. Fewer objects, fewer drawing requests and a faster frame are three different results.
- **Teaching model** makes a process visible using a small simulation. See [all 5 remaining models and what each needs](IMPLEMENTATIONS.md#remaining-teaching-models). A named product can use a different method. A simulated timing chart cannot measure your computer, screen or network.
- [**First-person sound**](wiki/acoustics/README.md) pairs each recording with a channel trace and measurements. Start with [water through a wall](wiki/acoustics/paths.md#item-625). Listen at a fixed volume. The moving line shows when each sound reaches the left and right channels.
- **Listening test** gives you separate WAV files. Begin at low volume, then keep it fixed. Follow the captions or meters if you prefer to read. The GIFs are silent. Some tests deliberately keep the sound identical to show a difference in memory use or mixing work.

Use the [replay guide](game/README.md#play-a-comparison) for interactive controls and controller vibration. A browser may offer a download when you open a WAV. The number beside each replay is the same ID used in the [index](INDEX.md).

[Voxel experiments](wiki/voxel/README.md) include the measurements from the same run as each picture. A median is the middle observation after sorting. A microsecond (µs) is one thousandth of a millisecond (ms). The [valley benchmark](game/README.md#voxel-benchmark) also reports frame times for a moving camera and edits.

## Words you’ll see often

| Word | Everyday meaning |
| --- | --- |
| Frame | One picture in the sequence you see while playing. FPS counts pictures per second. |
| Frame time | How long one picture takes. At 60 FPS, a steady pace means about 16.7 milliseconds per picture. |
| CPU and GPU | The CPU handles general game work. The GPU is the chip that draws the scene and handles many calculations in parallel. |
| Mesh | The shape of a model, usually built from triangles. |
| Texture | A picture or a sheet of data used to color a surface or control a detail like shine. |
| Shader | A small program that runs on the graphics chip. It might place a corner of a model or calculate a pixel’s color. |
| Render | Turn a description of the world into a picture. |
| Screen space | Use the current camera view. A reflection can disappear if its source leaves the screen. |
| Spatial and temporal | Spatial methods look across one picture. Temporal methods also use information from other moments. |
| Latency | The wait between an action and the result you see, hear or feel. |

## Make a fair test

1. Save a short scene that reliably shows the problem. Use the same camera, resolution and movement for both tries.
2. Change one option. Watch while standing still and while moving. Compare the important detail first.
3. Check the tradeoff. Do you still see the target? Do controls respond as quickly? Does the slowest device you support still run smoothly?
4. Keep the version that helps your player. If you use a game-making assistant, describe the visible result and ask which options your engine supports.

For example, “Keep the character and camera unchanged. Let a jump count just after I leave the ledge. Show me how to adjust the grace period and check that I can’t jump twice.”

## Sources and scope

The starting vocabulary comes from [WorkflowShelf](https://workflowshelf.com/vocab/), using the index dated December 16, 2026. The guide includes all 236 names from [Games & Real-Time 3D](https://workflowshelf.com/vocab/?domain=games), plus 147 selected names from [camera](https://workflowshelf.com/vocab/?domain=film), [art styles](https://workflowshelf.com/vocab/?domain=story), [animation and game feel](https://workflowshelf.com/vocab/?domain=motion) and [audio](https://workflowshelf.com/vocab/?domain=audio). Links below the examples lead to the original cards. Some titles specify the method you can actually replay.

The other 296 entries give separate explanations to topics without a standalone card in that index, including a few concepts mentioned under other names. The count includes aliases, artistic techniques, game design choices and ways of organizing work inside an engine. Some named products have hardware requirements.

The guide uses original explanations and reproducible game scenes. The links below the topic guides lead to engine documentation, research and worked examples. Outside gameplay contributions need permission and a source note.
