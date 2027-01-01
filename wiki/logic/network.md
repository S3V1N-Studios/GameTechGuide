[Home](../../README.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep players in agreement

**Try this.** Open one door while two players watch. Check that both see the same result and that a late arrival also sees the correct state.

## On this page

**Try first** · [Players disagree about the result](#item-424) — Server authority

**If the problem persists** · [The server checks too rarely](#item-425) — Tick rate

**Go deeper** · [Send only the changes](#item-434) — Delta compression

[Server authority](#item-424) · [Tick rate](#item-425) · [State replication](#item-426) · [Deterministic lockstep](#item-433) · [Delta compression](#item-434) · [Interest management](#item-435) · [Matchmaking](#item-436)

<a name="item-424"></a>

## Server authority

**In short** — Gives the server the final say on moves, hits and scores. It can reject a move that would take a player too far in one step.

[![Server authority. A, left — The server accepts a 226-pixel jump. B, right — The server keeps the previous position.](../../comparisons/previews/424.png)](../../comparisons/424.gif)

<!-- capture 424 -->
**Gameplay** · [Watch the GIF](../../comparisons/424.gif)

| A · Trust the requested position | B · Check the move on the server |
| --- | --- |
| The server accepts a 226-pixel jump. | The server keeps the previous position. |

Compare the blue courier with the gold request circle on tick 45. The client requests a position through a local message. The server can reject movement over three pixels in one tick.

`./capture --play 424` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-425"></a>

## Tick rate

**In short** — Counts how many times per second the game or server updates the simulation. The screen can draw frames at a different rate.

[![Tick rate. A, left — The blue courier moves in large steps. B, right — Smaller steps track the gold courier more closely.](../../comparisons/previews/425.png)](../../comparisons/425.gif)

<!-- capture 425 -->
**Gameplay** · [Watch the GIF](../../comparisons/425.gif)

| A · 4 simulation ticks per second | B · 20 simulation ticks per second |
| --- | --- |
| The blue courier moves in large steps. | Smaller steps track the gold courier more closely. |

Watch how often the blue position changes during the same run. The server sends 20 position updates per second over a local link while the physics step changes.

`./capture --play 425` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

**Related choices**

- [State replication](../../wiki/logic/network.md#item-426) — Sends important changes like a door opening from one machine to the others.
- [Snapshot interpolation](../../wiki/logic/lag.md#item-429) — Smooths other players’ movement by showing a point between two received updates, at the cost of a little delay.

[↑ All options](#on-this-page)

<a name="item-426"></a>

## State replication

**In short** — Sends important changes like a door opening from one machine to the others.

[![State replication. A, left — The observer still sees a closed gate. B, right — The observer sees the gate open after the update.](../../comparisons/previews/426.png)](../../comparisons/426.gif)

<!-- capture 426 -->
**Gameplay** · [Watch the GIF](../../comparisons/426.gif)

| A · No door update | B · Replicate the door state |
| --- | --- |
| The observer still sees a closed gate. | The observer sees the gate open after the update. |

Watch the lower gate after the gold courier steps on the switch. A local message carries the new door state to the observer after 14 ticks.

`./capture --play 426` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-433"></a>

## Deterministic lockstep

**In short** — Each machine waits for the same set of player commands before advancing a step. Given the same starting point and commands, all machines must produce the same result.

[![Deterministic lockstep. A, left — Peer one moves ahead while peer two waits. B, right — Both peers pause and resume together.](../../comparisons/previews/433.png)](../../comparisons/433.gif)

<!-- capture 433 -->
**Gameplay** · [Watch the GIF](../../comparisons/433.gif)

| A · Peers advance independently | B · Wait for both commands |
| --- | --- |
| Peer one moves ahead while peer two waits. | Both peers pause and resume together. |

Compare the tick counts and state check when command 40 arrives late. Each local peer sends its command and confirms receipt of the other command. Waiting for both confirmations keeps the peers together.

`./capture --play 433` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-434"></a>

## Delta compression

**In short** — Sends what changed since a known earlier update, like one player’s position instead of the whole match.

[![Delta compression. A, left — Each update sends 32 bytes. B, right — Two changed fields take 10 bytes after the first full state.](../../comparisons/previews/434.png)](../../comparisons/434.gif)

<!-- capture 434 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/434.gif)

| A · Send all eight values | B · Send only changed values |
| --- | --- |
| Each update sends 32 bytes. | Two changed fields take 10 bytes after the first full state. |

Compare the gold fields with the mint marks under the values sent and check the receiver result. Payload totals include the initial 32 bytes and one index byte per changed value. They exclude local message headers and delivery receipts.

`./capture --play 434` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/maze.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-435"></a>

## Interest management

**In short** — Sends each player only the updates they need, like events near them in a large world.

[![Interest management. A, left — Each snapshot includes the positions and tilt of all 32 boats. B, right — Only boats inside the white arc contribute to the snapshot.](../../comparisons/previews/435.png)](../../comparisons/435.gif)

<!-- capture 435 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/435.gif)

| A · Include the whole fleet | B · Send only nearby boats |
| --- | --- |
| Each snapshot includes the positions and tilt of all 32 boats. | Only boats inside the white arc contribute to the snapshot. |

Follow the moving arc and compare the byte counts as gold slashes mark excluded boats. The game serializes each snapshot locally and omits network protocol overhead.

`./capture --play 435` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-436"></a>

## Matchmaking

**In short** — Groups players using factors like skill, connection quality, party size and time spent waiting.

[![Matchmaking. A, left — The first player waits 5 simulated seconds. Bo and Kit split up and the teams are 76 points apart. B, right — After 3 more simulated seconds the duo stays together and both teams have 180 points.](../../comparisons/previews/436.png)](../../comparisons/436.gif)

<!-- capture 436 -->
**Gameplay** · [Watch the GIF](../../comparisons/436.gif)

| A · First three vs. next three | B · Keep the duo and balance skill |
| --- | --- |
| The first player waits 5 simulated seconds. Bo and Kit split up and the teams are 76 points apart. | After 3 more simulated seconds the duo stays together and both teams have 180 points. |

Watch Zeph’s ping in the waiting queue and compare the teams for Bo and Kit. The clock runs four times faster than playback. The game checks all three-player teams once every ping meets the limit.

`./capture --play 436` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/strategy.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Client prediction](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [Interpolation](https://www.gabrielgambetta.com/entity-interpolation.html) · [Lag compensation](https://www.gabrielgambetta.com/lag-compensation.html) · [Rollback networking](https://www.ggpo.net/)

---

[← Give enemies believable decisions](decisions.md) · [Enemies and online play](README.md) · [A–Z](../../INDEX.md) · [Hide network delay and correct mistakes →](lag.md)
