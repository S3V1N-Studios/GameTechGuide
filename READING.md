[Home](README.md) · [A–Z](INDEX.md)

# Reading a comparison

Start with something you can see, hear or feel. If you keep missing jumps, open [Make buttons and aiming feel right](wiki/play/input.md). You can fix two very different problems with a tiny change in timing.

| When you press jump | What happens now | What to try |
| --- | --- | --- |
| Just **after leaving** the ledge | Nothing happens because you’re in the air. | [Coyote time](wiki/play/input.md#item-520) accepts a late press. |
| Just **before landing** | Nothing happens because you haven’t landed yet. | [Input buffering](wiki/play/input.md#item-521) saves an early press. |

## What the pictures mean

Look below each picture. **Game capture** means a still or GIF from [Beacon Run](game/README.md). **Gameplay capture** means a matched pair from another game, with a note about its source. **Illustration** marks a teaching picture. A linked replay number tells you which example to play, even while the illustration is still in place.

**Without** shows a simpler baseline, an earlier state or the problem you might see. **With** shows a change. The second choice can cost more, change the look or simply be a matter of taste. Many options are alternatives.

- **Scenes** show where to look. Compare the same edge, surface or character on both sides. Some differences are exaggerated for small screens.
- **Paths and shapes** reveal things the game usually hides, such as the area a guard can see or a collision shape.
- **Timelines** run from left to right. A dot marks an event. A row of blocks marks work or a held action. Compare when the marks line up across rows. In the frame generation example, blue squares are inserted pictures.
- **Charts** show a pattern. For frame time, taller bars mean more time spent on a picture. For audio, a bigger wave can mean a stronger sound, while closer waves mean higher pitch.
- **Process diagrams** follow arrows from one step to the next. Rows inside a step show choices or work that can be handled together. They simplify what the software does.

![Input Buffering GIF. Without on the left, with on the right.](comparisons/521.gif)

<!-- capture 521 -->
**Game capture** · [Replay 521](game/README.md#play-a-comparison) · [Scene code](game/run.gd)

The button is pressed just before landing. The right view remembers it for nine ticks.
<!-- /capture -->

The diagrams are original teaching illustrations. They share scenes when several techniques aim for the same visible result. They don’t show exact vendor output, measured speedups or recorded audio. For motion, try the suggested test in your own game. For a larger picture, open the image.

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

The starting vocabulary comes from [WorkflowShelf](https://workflowshelf.com/vocab/), using the index dated December 16, 2026. The guide includes all 236 names from [Games & Real-Time 3D](https://workflowshelf.com/vocab/?domain=games), plus 147 selected names from [camera](https://workflowshelf.com/vocab/?domain=film), [art styles](https://workflowshelf.com/vocab/?domain=story), [animation and game feel](https://workflowshelf.com/vocab/?domain=motion) and [audio](https://workflowshelf.com/vocab/?domain=audio). Those entries link back to the original cards.

The other 200 entries give separate explanations to topics without a standalone card in that index, including a few concepts mentioned under other names. The count includes aliases, artistic techniques, game design choices and ways of organizing work inside an engine. Some named products have hardware requirements.

The guide uses original explanations, illustrations and game scenes. The links below the topic guides lead to engine documentation, research and worked examples. Outside gameplay contributions need permission and a source note.
