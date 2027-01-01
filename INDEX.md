[Home](README.md) · [Reading the comparisons](READING.md)

# A–Z of game technology

All 583 names. Search with **Ctrl+F** or **⌘F**, or choose a letter. Each name opens its comparison.

## Letters

[0–9](#numbers) · [A](#a) · [B](#b) · [C](#c) · [D](#d) · [E](#e) · [F](#f) · [G](#g) · [H](#h) · [I](#i) · [J](#j) · [K](#k) · [L](#l) · [M](#m) · [N](#n) · [O](#o) · [P](#p) · [R](#r) · [S](#s) · [T](#t) · [U](#u) · [V](#v) · [W](#w) · [X](#x)

## Numbers

| Name | What it does |
| --- | --- |
| [2D normal mapping](wiki/art/pixel.md#item-306) | Gives a flat drawing directions for light to bounce from, so a torch reveals bumps as it passes. |
| [2D shadow casting](wiki/art/pixel.md#item-307) | Uses outlines of walls or sprites to block light, like a flashlight stopping at a corner. |
| [3D Gaussian splatting](wiki/world/terrain.md#item-394) | Recreates a photographed scene with many soft, overlapping colored shapes. A game still needs collision shapes for walking around it. |

[↑ A–Z](#letters)

## A

| Name | What it does |
| --- | --- |
| [A* pathfinding](wiki/logic/routes.md#item-371) | Searches for a low-cost route by combining the distance already traveled with a guess at what’s left. |
| [Acceleration and braking curves](wiki/movement/timing.md#item-358) | Control how quickly movement starts, reaches full speed and stops, changing whether a character feels nimble or heavy. |
| [ACES](wiki/picture/brightness.md#item-439) | A color management system for keeping colors consistent. Games often borrow its way of showing bright highlights. |
| [Adaptive Music](wiki/sound/mix.md#item-573) | Changes musical layers or sections in response to play, like adding tension when danger approaches. |
| [Additive Animation](wiki/movement/feet.md#item-489) | Layers a small extra motion like breathing or recoil over whatever the character is already doing. |
| [Aerial Perspective](wiki/world/sky.md#item-168) | Makes distant hills fade toward the sky color and lose contrast, helping you judge distance. |
| [AgX](wiki/picture/brightness.md#item-441) | A way to fit light onto a display that eases intense colors toward white as they get brighter. |
| [AI director](wiki/play/challenge.md#item-383) | Adjusts the timing and placement of events to give players breathing room between bursts of action. |
| [AI perception and memory](wiki/logic/decisions.md#item-381) | Let characters notice sights and sounds, remember clues for a while and lose track of a hiding player. |
| [Aim slowdown and magnetism](wiki/play/input.md#item-400) | Gently slow the aim near a target or bend a near miss toward it. Make the strength adjustable. |
| [Albedo / Base Color](wiki/surfaces/finish.md#item-96) | Gives the material its starting color before the scene adds light and shadows. |
| [Alpha blending](wiki/surfaces/alpha.md#item-265) | Mixes see-through pixels with what’s behind them. Drawing overlapping glass in the wrong order can look strange. |
| [Alpha testing / cutout](wiki/surfaces/alpha.md#item-264) | Keeps or discards each spot based on opacity, making holes in a fence without modeling every wire. |
| [Alpha-to-Coverage](wiki/surfaces/alpha.md#item-205) | Turns opacity into partial coverage of a pixel’s samples, helping thin leaves and fences look smoother with MSAA. |
| [Ambient Occlusion (AO)](wiki/lighting/contact.md#item-56) | Darkens sheltered places like corners and seams because less surrounding light reaches them. |
| [Ambient Soundscapes](wiki/sound/life.md#item-577) | Combine background sounds like wind, distant voices and insects to give a place a sense of life. |
| [Ambisonics](wiki/sound/position.md#item-571) | Stores a whole field of sound around the listener so it can turn naturally with the camera. |
| [Anamorphic Flare](wiki/picture/lens.md#item-449) | Stretches a bright light into a sideways streak, like a headlight in a widescreen movie. |
| [Animation Blending](wiki/movement/feet.md#item-483) | Mixes motions so a walk can turn smoothly into a run. |
| [Animation budget allocator](wiki/movement/rig.md#item-365) | Gives nearby or important characters more frequent animation updates when there are too many to update equally. |
| [Animation Canceling](wiki/play/input.md#item-522) | Lets players interrupt one move with another at chosen moments, like dodging out of a swing. |
| [Animation events / notifies](wiki/movement/feet.md#item-364) | Trigger a sound, footprint or hit at a chosen moment in a movement, like the instant a boot lands. |
| [Anime Sakuga & Impact Frames](wiki/art/impact.md#item-471) | Uses bursts of detailed animation or a very brief, bold drawing to sell a powerful hit. |
| [Anisotropic filtering (AF)](wiki/surfaces/coverage.md#item-259) | Keeps textures sharp at shallow angles, especially roads and floors stretching into the distance. |
| [Anisotropy](wiki/surfaces/coatings.md#item-111) | Stretches highlights along a preferred direction, like the shine on brushed metal or hair. |
| [Anticipation](wiki/art/impact.md#item-528) | Shows a preparatory motion, like bending the knees before a jump. |
| [Asset cooking](wiki/speed/storage.md#item-330) | Converts art, sound and models into formats the target device can load quickly before the game ships. |
| [Assist mode](wiki/play/access.md#item-410) | Lets players change specific challenges like timing windows, game speed or damage taken. |
| [Async Compute](wiki/speed/hardware.md#item-229) | Runs calculations alongside drawing when the graphics chip has room and neither job needs the other’s results. |
| [Asynchronous loading](wiki/speed/loading.md#item-327) | Reads assets in the background so opening a door doesn’t have to freeze the game. |
| [Audio buffer size](wiki/sound/playback.md#item-423) | Controls how much sound is prepared ahead of time. Smaller buffers reduce delay but leave less room for a slow update. |
| [Audio buses / submixes](wiki/sound/mix.md#item-415) | Route groups of sounds through shared controls so players can adjust voices, effects and music separately. |
| [Audio event middleware (FMOD Studio, Wwise)](wiki/sound/playback.md#item-422) | Lets sound designers build reactions and mixes that game code can trigger with an event like opening a door. |
| [Audio streaming](wiki/sound/playback.md#item-421) | Reads long sounds in small pieces as they play to save memory. |
| [Auto-Exposure / Eye Adaptation](wiki/picture/brightness.md#item-444) | Adjusts brightness over time, like your eyes getting used to a dark tunnel. |
| [Autotiling / terrain sets](wiki/art/pixel.md#item-303) | Choose the right tile edges and corners automatically as you paint a river or path. |

[↑ A–Z](#letters)

## B

| Name | What it does |
| --- | --- |
| [Back-face culling](wiki/speed/visibility.md#item-246) | Skips the backs of triangles on closed objects, like the inside of a solid box. |
| [Baked AO](wiki/lighting/contact.md#item-62) | Paints crevice shading into an asset ahead of time, so a moving box won’t change it. |
| [Baked GI](wiki/lighting/bounce.md#item-3) | Works out the bounce light ahead of time. Cheap to show, harder to change. |
| [Behavior trees](wiki/logic/decisions.md#item-377) | Organize decisions into branches, like looking for cover if hurt and patrolling when all is quiet. |
| [Bent Normals](wiki/lighting/indirect.md#item-17) | Point toward the most open direction, helping a shaded spot pick up light from the right side. |
| [Bevel / Chamfer Edges](wiki/art/shape.md#item-150) | Soften sharp corners with a narrow slope or curve that catches a line of light. |
| [Bilinear filtering](wiki/surfaces/coverage.md#item-257) | Mixes the four closest texture dots so a close-up looks smoother. |
| [Billboards](wiki/speed/distance.md#item-148) | Turn a flat picture toward the camera, useful for smoke, distant trees or name tags. |
| [Bindless Rendering](wiki/speed/rendering.md#item-235) | Lets the graphics chip pick from a large list of textures without asking the main processor to switch each one. |
| [Biome Rules](wiki/world/plants.md#item-208) | Decide what grows where based on conditions like rainfall, altitude and slope. |
| [Blackboard](wiki/logic/decisions.md#item-378) | Gives decision-making routines a shared notebook, like the last spot where a guard heard footsteps. |
| [Blend Shapes / Morph Targets](wiki/movement/personality.md#item-496) | Mix alternate versions of a shape, like blending a neutral face with a smile. |
| [Blend Spaces](wiki/movement/feet.md#item-484) | Let speed and direction decide how much to mix walking, running and sidestepping. |
| [Blinn–Phong shading](wiki/surfaces/finish.md#item-273) | Adds a simple shiny spot to a surface, useful for inexpensive stylized plastic or metal. |
| [Blob shadows](wiki/lighting/contact.md#item-282) | Put a soft dark patch beneath an object so you can tell where a jump will land. |
| [Bloom](wiki/picture/lens.md#item-447) | Spreads a soft halo around bright spots. A sign can look luminous without lighting the wall beside it. |
| [Blue Noise Sampling](wiki/lighting/noise.md#item-93) | Spaces guesses so leftover noise looks like fine grain instead of distracting clumps. |
| [Bokeh](wiki/picture/lens.md#item-451) | Describes the look of out-of-focus light, like distant streetlights turning into soft circles. |
| [Bounce Card / Fill Light](wiki/lighting/direction.md#item-32) | Brightens the dark side of a subject with a reflector or an extra light. |
| [Box-Projected / Parallax-Corrected Cubemaps](wiki/lighting/mirrors.md#item-70) | Adjust a stored reflection as you move through a room so the reflected walls appear in the right place. |
| [Broad phase and narrow phase](wiki/movement/collision.md#item-347) | First find pairs that might touch, then check those pairs carefully to determine actual contact. |
| [Buoyancy](wiki/world/water.md#item-367) | Pushes submerged objects upward so a boat floats and tips as waves pass. |
| [BVH (Bounding Volume Hierarchy)](wiki/lighting/rays.md#item-81) | Groups objects inside nested boxes so a ray can skip whole groups it misses. |

[↑ A–Z](#letters)

## C

| Name | What it does |
| --- | --- |
| [Camera collision / spring arm](wiki/picture/motion.md#item-357) | Pulls a following camera closer when a wall would come between it and the player. |
| [Camera Lag / Smoothing](wiki/picture/motion.md#item-518) | Lets the camera catch up gently so every little footstep doesn’t jolt the view. |
| [Camera Lock-On & Soft Targeting](wiki/play/combat.md#item-536) | Keep a chosen enemy in view or gently guide an attack toward a likely target. |
| [Camera Look-Ahead](wiki/picture/motion.md#item-519) | Shows more space in front of the player to give them time to react. |
| [Camera Shake](wiki/picture/motion.md#item-462) | Moves the virtual camera to suggest force or footsteps. An intensity slider lets players tone it down. |
| [Capsule Shadows](wiki/lighting/blockers.md#item-52) | Stand in for a character’s limbs with rounded sticks to cast cheap, soft shadows. |
| [Cascade Blending](wiki/lighting/shadows.md#item-45) | Fades between shadow maps so the change in detail doesn’t make a stripe across the ground. |
| [Cascaded Shadow Maps (CSM)](wiki/lighting/shadows.md#item-44) | Give nearby sun shadows a detailed map and distant ones coarser maps. |
| [Cel Shading / Toon Shading](wiki/art/style.md#item-469) | Turns gradual shading into a few crisp strips of light and shade for a cartoon look. |
| [Channel packing](wiki/surfaces/markings.md#item-262) | Stores several grayscale maps in the red, green and blue parts of one image, saving texture lookups. |
| [Checkerboard rendering](wiki/picture/upscaling.md#item-288) | Draws alternating groups of pixels and reconstructs the missing ones from nearby samples or earlier frames. |
| [Checkpointing and autosave](wiki/play/access.md#item-411) | Preserve recent progress so a mistake or interruption doesn’t force a long replay. |
| [Chokepoints & Flanking Routes](wiki/world/layout.md#item-565) | Combine narrow, contested passages with side paths that let players go around. |
| [Chromatic Aberration](wiki/picture/color.md#item-454) | Separates colors slightly near edges to mimic the colored fringes of a real lens. |
| [Cine Camera](wiki/picture/framing.md#item-460) | A virtual movie camera with controls for lenses, framing and focus. |
| [Clear Coat](wiki/surfaces/coatings.md#item-110) | Adds a smooth transparent layer over a material, like lacquer over car paint. |
| [Client-side prediction](wiki/logic/lag.md#item-427) | Moves your character immediately using your own controls while the server’s answer is still traveling. |
| [Cloth Simulation](wiki/movement/personality.md#item-492) | Lets fabric fold, flap and catch on things as the character moves. |
| [Cloud Shadow Projection](wiki/lighting/blockers.md#item-176) | Projects the cloud pattern onto the landscape to make the moving shade called cloud shadows. |
| [Cloud Shadows](wiki/lighting/blockers.md#item-54) | Darken moving patches of the landscape as clouds pass in front of the sun. |
| [Clustered Forward / Deferred Lighting](wiki/lighting/many.md#item-34) | Divides the camera view into 3D blocks so each spot checks only the lights that can reach its block. |
| [Clutter / Props](wiki/world/building.md#item-560) | Add everyday objects that give spaces a purpose. Too many can hide important items. |
| [Collider / collision proxy](wiki/movement/collision.md#item-346) | Gives a complex object a simpler physical shape, like using a capsule for a person. |
| [Collision layers and masks](wiki/movement/collision.md#item-352) | Set which groups can interact, so a pickup can notice a player but ignore loose stones. |
| [Color Bleeding](wiki/lighting/bounce.md#item-14) | Lets a red carpet tint the underside of a white sofa pink. |
| [Color Grading](wiki/picture/color.md#item-442) | Tunes the whole picture’s colors and contrast, like giving a winter level cooler shadows. |
| [Color Scripting](wiki/world/building.md#item-557) | Plans how the palette changes across a level or story to support its mood. |
| [Color-independent cues](wiki/play/access.md#item-405) | Pair color with icons, shapes or patterns so players can tell teams and warnings apart without relying on color alone. |
| [Comic Ink & Crosshatching](wiki/art/style.md#item-475) | Uses outlines and crossing pen strokes to show shapes and shadows like a comic artist. |
| [Composition](wiki/world/layout.md#item-554) | Arranges the view so the important object catches the eye first. |
| [Compute shader](wiki/speed/hardware.md#item-241) | Gives the graphics chip jobs beyond drawing triangles, like moving thousands of particles in parallel. |
| [Contact Shadows](wiki/lighting/contact.md#item-49) | Add tiny shadows where objects almost touch, like the line under a boot. |
| [Context-sensitive prompts](wiki/play/interface.md#item-402) | Show the action available right now and the actual button assigned to it. |
| [Continuous collision detection (CCD)](wiki/movement/collision.md#item-348) | Checks the path between positions so a fast ball is less likely to pass through a thin wall. |
| [Contrast Adaptive Sharpening (CAS)](wiki/picture/upscaling.md#item-297) | Adjusts sharpening to the nearby detail so soft parts gain definition without pushing every edge equally hard. |
| [Control Rig](wiki/movement/rig.md#item-478) | Gives an animator handles for moving a whole hand or spine without adjusting every bone separately. |
| [Convolution Reverb](wiki/sound/position.md#item-570) | Uses a recording of how a space responds to a sound to give new sounds that same echo. |
| [Coyote Time](wiki/play/input.md#item-520) | Lets a jump still count just after you’ve run off a ledge. |
| [CPU profiling](wiki/speed/measure.md#item-323) | Times game logic, physics and other work on the main processor to find out what’s keeping a frame waiting. |
| [Crepuscular Rays](wiki/world/fog.md#item-174) | The name for sunbeams seen through gaps in clouds or trees. A natural example of light shafts. |
| [Curvature Maps](wiki/surfaces/age.md#item-133) | Identify ridges and grooves so a tool can put chipped paint on edges and dirt in recesses. |

[↑ A–Z](#letters)

## D

| Name | What it does |
| --- | --- |
| [Data Layers](wiki/world/building.md#item-547) | Organize objects into switchable sets, like a town before and after a festival. |
| [Data-oriented design](wiki/speed/organizing.md#item-337) | Keeps things that are processed together close in memory so the processor spends less time waiting for data. |
| [DDGI (Dynamic Diffuse Global Illumination)](wiki/lighting/indirect.md#item-7) | Sends rays out from scattered probes to keep soft, bounced light up to date. |
| [Debris](wiki/movement/physics.md#item-513) | Adds loose pieces left by breakage, like chips skittering across a floor. |
| [Decals](wiki/surfaces/markings.md#item-127) | Stamp details like tire tracks, graffiti or scorch marks onto existing surfaces. |
| [Deferred Decals](wiki/surfaces/markings.md#item-128) | Add stamps to stored surface information before lighting, so a mark can change shine as well as color. |
| [Deferred shading and G-buffer](wiki/speed/rendering.md#item-251) | Stores surface facts like color and tilt first, then lights the visible surfaces in a separate step. |
| [Delta compression](wiki/logic/network.md#item-434) | Sends what changed since a known earlier update, like one player’s position instead of the whole match. |
| [Denoising](wiki/lighting/noise.md#item-89) | Cleans up the grain left when there’s only time to trace a few rays. |
| [Depth buffer / Z-buffer](wiki/speed/drawing.md#item-243) | Remembers the nearest solid surface at each pixel so the wall hides the chair behind it. |
| [Depth of Field (DoF)](wiki/picture/lens.md#item-450) | Keeps one distance in focus and blurs objects closer or farther away. |
| [Depth peeling](wiki/surfaces/alpha.md#item-268) | Draws transparent surfaces one layer at a time for better ordering at the cost of extra drawing passes. |
| [Depth prepass / Z-prepass](wiki/speed/visibility.md#item-247) | Draws just the nearest depths first so hidden surfaces can skip expensive coloring work. |
| [Depth-Based Water Color](wiki/world/underwater.md#item-193) | Uses the amount of water you look through to tint deep pools differently from shallow edges. |
| [Destruction](wiki/movement/physics.md#item-508) | Lets an object break or collapse when something hits it. |
| [Detail Normal Maps](wiki/surfaces/depth.md#item-98) | Add a second layer of tiny bumps, like leather grain that becomes visible close up. |
| [Detail Textures](wiki/surfaces/depth.md#item-121) | Overlay fine patterns, like concrete pores, so close-ups stay sharp. |
| [Deterministic lockstep](wiki/logic/network.md#item-433) | Sends player commands and has each machine run the same simulation. Everyone must agree on the result. |
| [Diegetic UI (In-World HUD)](wiki/play/interface.md#item-530) | Puts information on something the character can see too, like a fuel gauge on the dashboard. |
| [Diegetic vs Non-Diegetic Sound](wiki/sound/life.md#item-579) | Distinguishes sounds the character can hear, like a radio, from ones only the player hears, like a menu chime. |
| [Diffuse reflection](wiki/surfaces/finish.md#item-271) | Scatters light in many directions so matte surfaces like chalk look similar from different angles. |
| [Dijkstra’s algorithm](wiki/logic/routes.md#item-372) | Spreads outward along the cheapest routes first, useful for showing every square a unit can reach this turn. |
| [Direct lighting](wiki/lighting/lamps.md#item-270) | Handles light that reaches a surface straight from a source, like sunlight on the roof. |
| [Directional Light](wiki/lighting/lamps.md#item-22) | Sends parallel light across the whole world, like a distant sun. |
| [Directional sound cones](wiki/sound/position.md#item-413) | Make a speaker or horn sound louder in front than behind it. |
| [DirectStorage and GPU decompression](wiki/speed/loading.md#item-329) | On supported systems, the game can request many asset reads efficiently and let the graphics chip unpack compressed data. |
| [Disocclusion detection](wiki/picture/ghosting.md#item-294) | Spots newly revealed areas, like the wall behind a moving car, so old car pixels don’t stick to the wall. |
| [Displacement](wiki/surfaces/depth.md#item-102) | Moves the actual surface, so raised stones can change a wall’s outline. |
| [Distance attenuation](wiki/sound/position.md#item-412) | Makes a sound quieter as you move away from it. |
| [Distance Culling](wiki/speed/visibility.md#item-159) | Stops drawing small objects beyond a chosen distance. |
| [Distance Field AO](wiki/lighting/contact.md#item-61) | Uses distances to nearby objects to estimate how much sky they hide. |
| [Distance Field Shadows](wiki/lighting/blockers.md#item-51) | Use a 3D map of distances to nearby surfaces to estimate where light gets blocked. |
| [Dithered LOD Transition](wiki/speed/distance.md#item-206) | Swaps scattered pixels between two levels of detail so a tree changes shape gradually. |
| [Dithering for color banding](wiki/picture/color.md#item-269) | Adds a tiny pattern or noise to hide visible stripes in smooth skies and dark gradients. |
| [DLAA (Deep Learning Anti-Aliasing)](wiki/picture/jaggies.md#item-291) | Uses NVIDIA’s AI smoothing at the target resolution when picture quality matters more than saving drawing work. |
| [DLSS](wiki/picture/upscaling.md#item-215) | NVIDIA’s Deep Learning Super Sampling family uses AI to rebuild detail. Super Resolution is the upscaling part. |
| [Doppler Effect](wiki/sound/position.md#item-576) | Shifts pitch as a sound source approaches or recedes, like a passing siren. |
| [Double and triple buffering](wiki/speed/display.md#item-320) | Keep two or three image slots so one can be displayed while another is drawn. Queuing more finished frames can add delay. |
| [Draw Call Batching](wiki/speed/rendering.md#item-228) | Groups objects into fewer drawing requests, cutting time spent telling the graphics chip what to do. |
| [Dust / Haze](wiki/world/fog.md#item-183) | Makes air visible by scattering light, softening the view across a dusty road. |
| [Dynamic Difficulty Adjustment (DDA)](wiki/play/challenge.md#item-539) | Changes the challenge based on how the player is doing, like offering more supplies after repeated failures. |
| [Dynamic Mixing](wiki/sound/mix.md#item-574) | Adjusts the balance of sounds as the action changes so important cues stay audible. |
| [Dynamic range compression / night mode](wiki/sound/mix.md#item-416) | Reduces the gap between quiet and loud sounds so dialogue stays audible without explosions getting too loud. |
| [Dynamic Resolution](wiki/picture/upscaling.md#item-224) | Shrinks the picture the game draws when the graphics chip gets busy, then enlarges it for display. |

[↑ A–Z](#letters)

## E

| Name | What it does |
| --- | --- |
| [Early Z](wiki/speed/visibility.md#item-248) | Checks whether another surface already hides a pixel before spending time coloring it, when possible. |
| [Easing Curves](wiki/movement/timing.md#item-526) | Shape how motion starts and stops, like a menu sliding quickly and then gently settling. |
| [Edge detection / Sobel filter](wiki/art/style.md#item-310) | Finds sudden changes in color, surface angle or depth to draw outlines, including some inside the silhouette. |
| [Emergent Gameplay / Systemic Physics](wiki/play/challenge.md#item-538) | Lets simple rules combine into surprises, like wind blowing a burning cart into dry grass. |
| [Emissive Lighting](wiki/lighting/direction.md#item-27) | Lets a glowing surface, like a neon sign, light nearby objects when the renderer supports it. |
| [Entity component system (ECS)](wiki/speed/organizing.md#item-338) | Builds objects from pieces of data like position and health. Shared routines update everything with the relevant pieces. |
| [Environment query system (EQS)](wiki/logic/decisions.md#item-382) | Compares possible places to act, like picking cover that’s nearby and out of the enemy’s sight. |
| [Environmental Hazards & Interactive Props](wiki/play/challenge.md#item-540) | Give players things to use or avoid, like a hanging load they can drop onto a path. |
| [Environmental Storytelling](wiki/world/building.md#item-553) | Lets players infer what happened from clues in the scene, like a broken fence and fresh tracks. |
| [EV100 Exposure](wiki/picture/brightness.md#item-445) | A camera exposure scale referenced to ISO 100. One step represents a factor of two in light. |
| [Exponential Height Fog](wiki/world/fog.md#item-170) | Thins fog rapidly as you climb, then more gradually higher up. |
| [Extrapolation](wiki/logic/lag.md#item-430) | Guesses where another player will be based on recent motion. A sudden turn can make the guess wrong. |
| [Eye Shading](wiki/movement/personality.md#item-497) | Gives eyes a wet highlight and makes the iris appear to sit behind a clear surface. |

[↑ A–Z](#letters)

## F

| Name | What it does |
| --- | --- |
| [Facial Animation](wiki/movement/personality.md#item-495) | Moves features like brows, eyelids and lips to express emotion or match speech. |
| [FFT Ocean](wiki/world/water.md#item-185) | Combines many wave sizes and directions with a fast Fourier transform to animate a broad, choppy sea. |
| [Film Grain](wiki/picture/color.md#item-456) | Adds fine moving speckles for a film texture. It can make small details harder to read. |
| [Filmic Tone Curve](wiki/picture/brightness.md#item-440) | Gradually compresses bright and dark extremes for a softer, film-like picture. |
| [Fixed timestep](wiki/movement/timing.md#item-343) | Moves the simulation forward in equal time steps so a faster monitor doesn’t change how often physics runs per game second. |
| [Flipbook Textures](wiki/art/effects.md#item-504) | Play small pictures from a sheet in sequence, like flipping pages to animate an explosion. |
| [Floating origin / origin rebasing](wiki/speed/loading.md#item-340) | Recenters coordinates near the player so small movements stay accurate far from the starting point. |
| [Flow fields](wiki/logic/routes.md#item-373) | Give each patch of ground a direction toward a shared goal so crowds can follow the same route map. |
| [Flow Maps](wiki/world/water.md#item-192) | Paint arrows into a texture to steer currents around bends and rocks. |
| [Fluid Simulation](wiki/world/water.md#item-506) | Calculates how a liquid or gas flows around obstacles and pushes nearby material. |
| [Foam](wiki/world/water.md#item-190) | Adds pale bubbles where waves break or water churns around obstacles. |
| [Focal Length / Sensor Size](wiki/picture/framing.md#item-461) | Together these decide how much of the scene fits in the picture from one position. |
| [Foley Sound Effects](wiki/sound/life.md#item-578) | Recreate everyday movement sounds like clothes rustling or keys jingling, often by recording real props. |
| [Foliage Translucency](wiki/world/plants.md#item-203) | Lets light filter through thin leaves, tinting the light you see from underneath. |
| [Foliage Wind Animation](wiki/world/weather.md#item-197) | Makes plants sway with the breeze so a forest moves in waves. |
| [Follow-Through](wiki/art/impact.md#item-529) | Keeps parts moving after the main action ends, like a scarf swinging forward when a runner stops. |
| [Foot IK / Foot Placement](wiki/movement/feet.md#item-481) | Adjusts the legs to keep feet planted on steps or uneven ground. |
| [Footstep Surface Detection](wiki/sound/life.md#item-575) | Checks what’s under each foot to choose a crunch, splash or tap. |
| [Forced Perspective](wiki/picture/framing.md#item-464) | Uses carefully chosen sizes and viewing angles to make a nearby object look enormous or distant. |
| [Forward rendering](wiki/speed/rendering.md#item-250) | Lights each object as it’s drawn. A straightforward choice for scenes with few lights. |
| [Forward+](wiki/speed/rendering.md#item-252) | Builds short lists of nearby lights before drawing objects, making forward rendering practical with more lights. |
| [Foveated rendering](wiki/speed/hardware.md#item-299) | Spends more drawing effort near the center of vision and less around the edges, especially in a headset. |
| [Fractal Brownian motion (fBm)](wiki/world/generation.md#item-386) | Layers broad and fine noise patterns so a mountain can have ridges and little bumps at the same time. |
| [Fracture](wiki/movement/physics.md#item-509) | Decides how a solid splits into chunks, like the shapes left when a window shatters. |
| [Fragment shader / pixel shader](wiki/speed/drawing.md#item-240) | A tiny program that works out a surface’s color at a spot on the screen. |
| [Frame Budget](wiki/speed/measure.md#item-226) | The time available for each picture. At 60 frames per second, you get about 16.7 milliseconds. |
| [Frame debugger (RenderDoc)](wiki/speed/measure.md#item-324) | Lets you step through the drawing of one frame to see exactly when a texture, shadow or object went wrong. |
| [Frame Generation](wiki/speed/display.md#item-225) | Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster. |
| [Frame pacing](wiki/speed/measure.md#item-315) | Spaces pictures evenly. A steady 60 frames per second can feel smoother than a higher average with frequent pauses. |
| [Frame rate cap / FPS limiter](wiki/speed/display.md#item-317) | Sets a top speed for drawing frames, which can leave spare processing power and reduce heat. |
| [Frame-time graph and 99th percentile](wiki/speed/measure.md#item-316) | A graph shows individual slow frames. At the 99th percentile, about 1 frame in 100 takes longer. |
| [Fresnel](wiki/lighting/mirrors.md#item-76) | Makes many surfaces more reflective at shallow angles. Look straight down into water, then across it. |
| [Friction and restitution](wiki/movement/physics.md#item-354) | Control how easily objects slide and how much they bounce. |
| [Froxel Fog](wiki/world/fog.md#item-172) | Cuts the space in front of the camera into little 3D cells so the game can light fog in patches. |
| [Frustum Culling](wiki/speed/visibility.md#item-156) | Skips objects outside the camera’s field of view. |
| [FSR](wiki/picture/upscaling.md#item-216) | AMD’s FidelityFX Super Resolution family includes tools to enlarge a smaller picture. How they do it varies by version. |
| [Full-Body IK](wiki/movement/feet.md#item-480) | Moves the spine, hips and limbs together so a character can lean across a table to reach something. |
| [FXAA](wiki/picture/jaggies.md#item-219) | Fast approximate anti-aliasing smooths edges in the finished picture quickly, sometimes softening fine detail too. |

[↑ A–Z](#letters)

## G

| Name | What it does |
| --- | --- |
| [Geometry clipmaps](wiki/world/terrain.md#item-395) | Keep detailed terrain near the camera and use coarser rings farther away as the player moves. |
| [Gerstner Waves](wiki/world/water.md#item-186) | Move points on the water in loops to create rolling waves with sharper crests. |
| [GGX / Microfacet BRDF](wiki/surfaces/finish.md#item-120) | Models a surface as many tiny mirrors. GGX describes their tilts, which control the shape of the shine. |
| [Global Illumination (GI)](wiki/lighting/bounce.md#item-1) | Lets light bounce around a scene, like sunlight hitting the floor and lighting the ceiling. |
| [Glossy Reflections](wiki/lighting/mirrors.md#item-75) | Spread reflected shapes into a blur on slightly rough surfaces, like a face reflected in brushed metal. |
| [glTF / GLB](wiki/speed/storage.md#item-331) | A common way to bring models, materials and animation into a game. GLB packs the data into a binary file. |
| [Goal-oriented action planning (GOAP)](wiki/logic/decisions.md#item-380) | Works out a sequence of actions to reach a goal, like finding a key before unlocking a door. |
| [God Rays / Light Shafts](wiki/world/fog.md#item-173) | Reveal visible beams when light passes through gaps into dusty or misty air. |
| [GPU Particles](wiki/art/effects.md#item-502) | Move the work of updating particles to the graphics chip so large crowds of sparks are possible. |
| [GPU Profiling](wiki/speed/measure.md#item-227) | Measures which drawing jobs take the graphics chip the most time, like shadows or water. |
| [GPU skinning](wiki/movement/rig.md#item-362) | Lets the graphics chip bend animated models so the main processor has more time for gameplay. |
| [GPU-Driven Rendering](wiki/speed/rendering.md#item-142) | Lets the graphics chip choose what to draw, leaving less work for the main processor. |
| [Graphics quality presets and scalability](wiki/speed/measure.md#item-326) | Bundle settings like shadows, view distance and effects so players can trade detail for speed on their hardware. |
| [Grass Instancing](wiki/world/plants.md#item-200) | Draws many copies of a few grass clumps with different sizes and rotations. |
| [Grass Interaction](wiki/world/weather.md#item-201) | Lets blades bend around a passing character or tire and spring back later. |
| [Grayboxing / Whiteboxing](wiki/world/layout.md#item-564) | Builds a playable level from simple blocks first so you can test distances and routes before making art. |
| [Greedy voxel meshing](wiki/world/terrain.md#item-393) | Combines neighboring block faces into larger rectangles so a flat wall needs fewer triangles. |
| [Grime / Dirt Masks](wiki/surfaces/age.md#item-132) | Mark where dirt collects so the artist can vary the amount without repainting the object. |
| [Ground Cover](wiki/world/plants.md#item-209) | Fills bare ground with small details like twigs, weeds and fallen leaves. |
| [GTAO](wiki/lighting/contact.md#item-59) | Ground-truth ambient occlusion estimates how enclosed a spot is by measuring the angles blocked around it. |
| [Gyro aiming](wiki/play/input.md#item-399) | Lets players fine-tune their aim by tilting the controller or device. |

[↑ A–Z](#letters)

## H

| Name | What it does |
| --- | --- |
| [Hair / Groom](wiki/movement/personality.md#item-493) | Describes the shape, direction and clumping of hair or fur so it follows a chosen style. |
| [Haptics / Rumble](wiki/art/impact.md#item-524) | Send a physical cue through the controller, like a gentle buzz when tires touch gravel. |
| [Hardware Ray Tracing](wiki/lighting/rays.md#item-79) | Uses specialized graphics hardware to speed up finding what a ray hits. |
| [HBAO+](wiki/lighting/contact.md#item-58) | NVIDIA’s horizon-based method looks for raised edges in the picture that block surrounding light. |
| [HDR display output (HDR10, scRGB)](wiki/picture/brightness.md#item-298) | Sends a wider brightness range to a compatible screen so a bright sky can really outshine the room beneath it. |
| [HDR Rendering](wiki/picture/brightness.md#item-437) | Keeps a wide range of brightness inside the game, so a lamp can stay much brighter than a white wall. |
| [HDRI Environment Lighting](wiki/surfaces/finish.md#item-20) | Uses a panorama that remembers how much brighter the sun is than the clouds. |
| [Heat Shimmer](wiki/world/fog.md#item-184) | Warps the view slightly above a hot road or engine to imitate moving air. |
| [Height Fog](wiki/world/fog.md#item-169) | Ties fog thickness to altitude so valley floors can fill with mist while hilltops stay clear. |
| [Height Maps](wiki/surfaces/depth.md#item-100) | Store high and low spots as shades of gray, like a tiny terrain map for a brick wall. |
| [Height-Based Blending](wiki/surfaces/age.md#item-109) | Uses surface height when mixing materials so sand settles into cracks before covering rocks. |
| [Heightfield terrain](wiki/world/terrain.md#item-391) | Stores one ground height per map point. Simple for hills, but caves need another method. |
| [Hi-Z Occlusion](wiki/speed/visibility.md#item-158) | Tests a whole object against rough copies of the scene’s depth map to see if anything hides it completely. |
| [Hi-Z SSR](wiki/lighting/mirrors.md#item-67) | Searches rough copies of the depth map first, then checks finer ones where a reflection is likely. |
| [Hierarchical Instanced Meshes](wiki/speed/distance.md#item-145) | Group repeated objects into smaller neighborhoods so a hidden part of a forest can be skipped at once. |
| [History rejection and clamping](wiki/picture/ghosting.md#item-295) | Throws out or limits old pixel colors when they disagree with the new picture, reducing trails. |
| [Hit Stop](wiki/art/impact.md#item-516) | Pauses the action for a split second on contact so a hit feels heavier. |
| [Hitboxes & Hurtboxes](wiki/play/combat.md#item-533) | A hitbox marks where an attack lands. A hurtbox marks the part of a target that can be hurt. |
| [HLOD (Hierarchical LOD)](wiki/speed/distance.md#item-139) | Replaces a distant group of objects with one simplified model, like a whole city block. |
| [Hold / toggle options](wiki/play/input.md#item-401) | Let players choose between holding a button to crouch and tapping once to stay crouched. |
| [Horizon-Based Occlusion](wiki/lighting/contact.md#item-65) | Looks for the highest obstacle in each direction, like checking how much sky a ring of mountains hides. |
| [HRTF](wiki/sound/position.md#item-567) | A head-related transfer function mimics how your head and ears shape sound, helping you locate it over headphones. |
| [Hybrid Reflections (SSR + RT Fallback)](wiki/lighting/mirrors.md#item-73) | Try a cheap screen reflection first and trace rays where the picture runs out of information. |
| [Hydraulic erosion](wiki/world/terrain.md#item-390) | Simulates water washing soil downhill to carve riverbeds and soften slopes. |

[↑ A–Z](#letters)

## I

| Name | What it does |
| --- | --- |
| [I-Frames (Invincibility Frames)](wiki/play/combat.md#item-534) | Give players a brief time when attacks pass harmlessly through them, often during a dodge. |
| [IES Light Profiles](wiki/lighting/direction.md#item-25) | Reproduce a real fixture’s measured light pattern, including the shape it casts on a wall. |
| [IK (Inverse Kinematics)](wiki/movement/feet.md#item-479) | Places a hand on a doorknob and works backward to decide how the elbow should bend. |
| [Image-Based Lighting (IBL)](wiki/surfaces/finish.md#item-19) | Uses a picture of the surroundings to light objects and give them matching reflections. |
| [Impact Effects](wiki/art/impact.md#item-514) | Match a collision to a visible reaction, like sparks on metal and splinters on wood. |
| [Importance Sampling](wiki/lighting/noise.md#item-92) | Spends more guesses on things likely to matter, like a small, bright window in a dark room. |
| [Impostors](wiki/speed/distance.md#item-146) | Replace a distant 3D model with a picture of it. |
| [Indirect Draw](wiki/speed/rendering.md#item-143) | Reads drawing instructions from a memory buffer, so the graphics chip can prepare work for itself. |
| [Inertialization](wiki/movement/feet.md#item-366) | Eases out the speed and pose left by one action as another begins so a sudden switch feels smoother. |
| [Input Buffering](wiki/play/input.md#item-521) | Remembers a button pressed a little early, like a jump tapped just before landing. |
| [Input glyph switching](wiki/play/interface.md#item-403) | Swaps button pictures when a player switches from a keyboard to a controller. |
| [Input latency / input-to-photon latency](wiki/speed/display.md#item-321) | The time from pressing a button to seeing the result. Game updates, drawing and the display all contribute. |
| [Input mapping and rebinding](wiki/play/input.md#item-396) | Connect actions like jump to buttons so players can choose the keyboard, controller or layout that works for them. |
| [Instancing](wiki/speed/distance.md#item-144) | Draws many copies of one model together, giving each tree its own position, size or color. |
| [Integer scaling and pixel snapping](wiki/art/pixel.md#item-305) | Enlarge pixels by whole numbers and align art to the grid to prevent uneven pixel widths and crawling edges. |
| [Interest management](wiki/logic/network.md#item-435) | Sends each player only the updates they need, like events near them in a large world. |
| [Inverse-square falloff](wiki/lighting/lamps.md#item-274) | Makes an ideal point light deliver one quarter as much light when you double the distance. |
| [Irradiance Volumes](wiki/lighting/bounce.md#item-6) | Fill a region with light samples so objects between them can blend nearby readings. |
| [Isometric Perspective](wiki/picture/framing.md#item-465) | Gives all three directions the same scale, like looking down at a model town where parallel streets never converge. |

[↑ A–Z](#letters)

## J

| Name | What it does |
| --- | --- |
| [Jitter](wiki/picture/ghosting.md#item-222) | Shifts the camera’s sampling position by a fraction of a pixel each frame to gather different clues. |
| [Job system / task graph](wiki/speed/organizing.md#item-336) | Breaks work into jobs that can run on different processor cores when they don’t depend on one another. |
| [Joints and constraints](wiki/movement/physics.md#item-355) | Limit how objects move together, like a door hinge or a rope holding up a bridge. |
| [Juice](wiki/art/impact.md#item-523) | Adds small reactions like a bounce, sparkle and click so an action feels satisfying. |

[↑ A–Z](#letters)

## K

| Name | What it does |
| --- | --- |
| [Kelvin Color Temperature](wiki/lighting/lamps.md#item-41) | Describes light color by temperature. Lower values look candle-warm and higher values look cool blue. |
| [Keyframe animation](wiki/movement/rig.md#item-359) | An artist sets the important poses and the computer fills in the movement between them. |
| [Kinematic character controller](wiki/movement/timing.md#item-353) | Moves a player by game rules while handling walls, stairs and slopes without letting every small bump knock them around. |
| [Kitbashing](wiki/world/building.md#item-154) | Builds something new by combining existing parts, like making a spaceship from engine and pipe models. |
| [KTX2 and Basis Universal](wiki/speed/storage.md#item-332) | Package textures so one download can be converted into different graphics chips’ preferred formats. |

[↑ A–Z](#letters)

## L

| Name | What it does |
| --- | --- |
| [Lag compensation / server rewind](wiki/logic/lag.md#item-431) | Lets the server check a past scene when judging a shot so it can account for what the shooter saw. |
| [Lambert shading](wiki/surfaces/finish.md#item-272) | Brightens a matte surface when it faces a light and dims it as it turns away. |
| [Landmarks & Wayfinding](wiki/world/layout.md#item-562) | Use recognizable features like a windmill to help players find their way. |
| [Landscape Layers](wiki/world/plants.md#item-212) | Let artists paint or combine grass, dirt, rock and other surfaces across a landscape. |
| [Landscape Sculpting](wiki/world/terrain.md#item-549) | Raises, lowers and smooths ground to form hills, riverbeds and valleys. |
| [Layered Materials](wiki/surfaces/age.md#item-106) | Stack materials like paint over metal so a scratch can expose what’s underneath. |
| [Leading Lines](wiki/world/layout.md#item-555) | Use shapes like rails or riverbanks to guide the eye toward a destination. |
| [Leaf Backlighting](wiki/world/plants.md#item-204) | Makes leaves glow when you look through them toward the sun. |
| [Lens Distortion](wiki/picture/lens.md#item-457) | Bows straight lines outward or inward, as a wide-angle or other imperfect lens can do. |
| [Lens Flare](wiki/picture/lens.md#item-448) | Adds bright streaks or spots as if a lamp were reflecting inside a camera lens. |
| [Level Instances](wiki/world/building.md#item-548) | Reuse an entire arrangement, like a furnished room, in many locations. |
| [Level of Detail (LOD)](wiki/speed/distance.md#item-138) | Uses simpler models as objects get smaller on screen. |
| [Light Functions / Gobos / Cookies](wiki/lighting/direction.md#item-26) | Put a stencil in front of a light to project patterns like moving leaves or window blinds. |
| [Light Leaking Prevention](wiki/lighting/bounce.md#item-39) | Keeps light from slipping through solid walls, for example by rejecting light samples from the next room. |
| [Light linking / lighting channels](wiki/lighting/direction.md#item-283) | Choose which objects a lamp affects, like lighting a character’s face without brightening the wall. |
| [Light Portals](wiki/lighting/indirect.md#item-33) | Tell a renderer where to look for incoming light, like sampling a window instead of the whole wall. |
| [Light Probes](wiki/lighting/bounce.md#item-5) | Sample the light at points in the air so a moving character picks up the room’s colors. |
| [Light propagation volumes (LPV)](wiki/lighting/indirect.md#item-278) | Spread light between neighboring boxes in a 3D grid to approximate bounce light. Thin walls can leak. |
| [Lightmaps](wiki/lighting/bounce.md#item-4) | Store lighting calculated ahead of time in pictures wrapped around walls, floors and other scenery. |
| [Limiter](wiki/sound/mix.md#item-417) | Keeps sudden peaks from exceeding a chosen level when many loud sounds play together. |
| [Linear lighting and sRGB](wiki/surfaces/finish.md#item-275) | Does light math in values that add correctly, then converts colors for display. Helps avoid muddy blends. |
| [Local avoidance / RVO](wiki/logic/routes.md#item-374) | Helps moving characters steer around each other without planning their whole route again. |
| [Local Exposure](wiki/picture/brightness.md#item-446) | Adjusts brightness in different parts of the picture so you can see both a dark room and a bright window. |
| [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](wiki/speed/display.md#item-322) | Times the main processor’s work so fewer old frames wait for the graphics chip and newer input can appear sooner. |
| [Low-pass filtering](wiki/sound/position.md#item-414) | Softens high sounds so a voice seems muffled behind a door or underwater. |
| [Low-Poly / Retro PS1 Aesthetic](wiki/art/style.md#item-472) | Makes simple angular models and coarse textures part of a deliberate retro style. |
| [LTC Area Lights](wiki/lighting/many.md#item-24) | Quickly estimates how a broad lamp should shine on a surface, even a glossy one. |
| [Lumen-style Hybrid GI](wiki/lighting/indirect.md#item-12) | Checks the current picture first, then traces through a 3D version of the scene to fill gaps. |
| [LUTs](wiki/picture/color.md#item-443) | Look-up tables store a color makeover so the game can apply it quickly to each pixel. |

[↑ A–Z](#letters)

## M

| Name | What it does |
| --- | --- |
| [Many-Light Sampling](wiki/lighting/many.md#item-36) | Picks a few promising lights to estimate the effect of a crowd of them. |
| [Marching cubes](wiki/world/terrain.md#item-392) | Turns a 3D grid of values into a smooth surface, useful for caves and terrain you can dig through. |
| [Matchmaking](wiki/logic/network.md#item-436) | Groups players using factors like skill, connection quality, party size and time spent waiting. |
| [Material Blending](wiki/surfaces/age.md#item-107) | Mixes surfaces so a paved path can gradually turn into dirt. |
| [MegaLights-style Stochastic Lighting](wiki/lighting/many.md#item-38) | Tests a few likely lights at each pixel and cleans up the speckles, so more lights can cast shadows at once. |
| [Memory Streaming](wiki/speed/loading.md#item-234) | Moves assets in and out of limited memory so nearby scenery has room for its high-detail versions. |
| [Menu narration / text-to-speech](wiki/play/access.md#item-409) | Reads the selected option, its value and its purpose aloud as the player moves through menus. |
| [Mesh compression and quantization](wiki/speed/storage.md#item-333) | Store model data in fewer bits to shrink downloads and memory use, sometimes sacrificing tiny amounts of precision. |
| [Mesh Decals](wiki/surfaces/markings.md#item-129) | Put a marking on a thin piece of geometry shaped to hug a surface, like a stripe along a curved hull. |
| [Mesh Simplification](wiki/art/shape.md#item-149) | Removes triangles while trying to keep the shape recognizable. |
| [Mesh, vertices and indices](wiki/speed/drawing.md#item-238) | A mesh is a shape. Vertices are its corners, and indices tell the game which corners form each triangle. |
| [Meshlets / Cluster Culling](wiki/speed/distance.md#item-141) | Split a model into small triangle groups so invisible pieces can be skipped. |
| [MetalFX upscaling](wiki/picture/upscaling.md#item-290) | Apple’s tools for making a smaller rendered picture fill a larger display, with options that can reuse earlier frames. |
| [Metallic / Roughness Workflow](wiki/surfaces/finish.md#item-95) | Describes a surface with two main questions. Is it metal? How smooth is it? |
| [Micro-Displacement](wiki/surfaces/depth.md#item-104) | Moves very small pieces of geometry to give details like gravel real shape. |
| [Micro-Shadowing](wiki/lighting/contact.md#item-64) | Uses tiny surface bumps to reduce direct light in little pits and folds. |
| [Mie Scattering](wiki/world/sky.md#item-167) | Models scattering by larger particles like mist or dust, producing pale haze and a halo near the sun. |
| [Mipmap bias](wiki/surfaces/coverage.md#item-260) | Asks for a sharper or softer texture size. Too much sharpening can make distant details sparkle. |
| [Mipmapping](wiki/surfaces/coverage.md#item-163) | Stores smaller copies of a texture so distant patterns flicker less as you move. |
| [Modular Assets](wiki/world/building.md#item-155) | Fit together like building blocks so a few walls, doors and corners can become many rooms. |
| [Moonlight](wiki/world/sky.md#item-179) | Uses the moon as a dim directional light so terrain and shadows remain readable at night. |
| [Moss / Age Layers](wiki/surfaces/age.md#item-136) | Add growth or discoloration where conditions suit it, like moss on damp shaded stone. |
| [Motion Blur](wiki/picture/motion.md#item-452) | Smears moving details along their path to suggest the time a camera shutter stays open. |
| [Motion capture (mocap)](wiki/movement/rig.md#item-360) | Records an actor’s movements so an animated character can perform them. |
| [Motion Matching](wiki/movement/feet.md#item-482) | Searches a library of recorded poses for the next movement that fits where the player wants to go. |
| [Motion Vectors](wiki/picture/ghosting.md#item-223) | Give pixels little arrows showing how far and which way things moved between frames. |
| [Motion Warping](wiki/movement/feet.md#item-487) | Adjusts a recorded move to fit a particular target, like landing a vault on this wall. |
| [Motivated Lighting](wiki/lighting/direction.md#item-29) | Give added light a believable source, like a blue glow that appears to come from a TV. |
| [MSAA](wiki/picture/jaggies.md#item-218) | Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures. |
| [Multi Frame Generation (MFG)](wiki/speed/display.md#item-293) | Inserts several estimated pictures between game-rendered ones. A low underlying frame rate can still feel sluggish. |
| [Multi-Bounce Indirect Light](wiki/lighting/bounce.md#item-13) | Follows light through several bounces so daylight can reach farther down a hallway. |
| [Multi-Scatter Energy Compensation](wiki/surfaces/finish.md#item-119) | Restores light that simpler calculations lose between tiny bumps, keeping rough metal from looking too dark. |

[↑ A–Z](#letters)

## N

| Name | What it does |
| --- | --- |
| [Navigation mesh (navmesh)](wiki/logic/routes.md#item-370) | Marks walkable surfaces so characters can plan a route around walls and gaps. |
| [Nearest-neighbor filtering](wiki/surfaces/coverage.md#item-256) | Picks one texture dot without mixing. Good for crisp pixel art at whole-number zoom levels. |
| [Niagara-style VFX](wiki/art/effects.md#item-503) | Let artists connect rules for spawning and moving effects, like making sparks become smoke as they cool. |
| [Nine-slice scaling](wiki/art/pixel.md#item-312) | Stretches the middle and sides of a panel while keeping its corners the same shape. |
| [Normal Maps](wiki/surfaces/depth.md#item-97) | Change how light hits each spot to fake bumps without adding triangles or changing the outline. |
| [NRD-style Denoising](wiki/lighting/noise.md#item-91) | Uses NVIDIA Real-Time Denoisers or similar filters to clean up effects like noisy shadows and reflections. |
| [NVIDIA Image Scaling (NIS)](wiki/picture/upscaling.md#item-289) | Enlarges and sharpens a single frame without needing a record of how objects moved. |

[↑ A–Z](#letters)

## O

| Name | What it does |
| --- | --- |
| [Object pooling](wiki/speed/organizing.md#item-335) | Reuses things like bullets and sparks instead of constantly creating them and throwing them away. |
| [Occlusion / Obstruction](wiki/sound/position.md#item-568) | Muffle or quiet a sound when a wall or obstacle blocks its path. |
| [Occlusion Culling](wiki/speed/visibility.md#item-157) | Skips objects hidden behind other objects, like furniture behind a solid wall. |
| [Octahedral Impostors](wiki/speed/distance.md#item-147) | Store pictures from many directions on one sheet and blend between them as you circle the object. |
| [Off-mesh links](wiki/logic/routes.md#item-376) | Tell a character where it can jump a gap, climb a ladder or take a lift between walkable areas. |
| [Open World Streaming](wiki/speed/loading.md#item-545) | Brings nearby areas into memory in time for the player to reach them, hiding loads during travel. |
| [Orthographic Projection](wiki/picture/framing.md#item-466) | Keeps distant objects the same apparent size as nearby ones, useful for maps and building games. |
| [Outline shaders / inverted hull](wiki/art/style.md#item-309) | Draw a slightly expanded back-facing shell around a model to give it an ink border. |
| [Overdraw Reduction](wiki/speed/visibility.md#item-233) | Avoids painting the same pixel repeatedly, especially when most layers will be hidden. |

[↑ A–Z](#letters)

## P

| Name | What it does |
| --- | --- |
| [Palette swapping](wiki/art/pixel.md#item-308) | Changes a small color table to turn the same sprite into different teams, outfits or seasons. |
| [Parallax Occlusion Mapping (POM)](wiki/surfaces/depth.md#item-101) | Shifts the visible texture as you look sideways to fake deep cracks while the outer shape stays flat. |
| [Parallax scrolling](wiki/art/pixel.md#item-304) | Moves distant background layers more slowly than nearby ones to make a flat scene feel deep. |
| [Parry & Stagger Window](wiki/play/combat.md#item-535) | Set the moments when a player can deflect a blow or take advantage of a stunned opponent. |
| [Particle collision](wiki/art/effects.md#item-369) | Checks when sparks, rain or other particles hit surfaces so they can bounce, vanish or make splashes. |
| [Particle Systems](wiki/art/effects.md#item-501) | Spawn and move many small pieces to make effects like sparks, snow and dust. |
| [Path Tracing](wiki/lighting/rays.md#item-88) | Follows many possible light paths through a scene. More paths reduce grain but take more time. |
| [PBR (Physically Based Rendering)](wiki/surfaces/finish.md#item-94) | Uses shared rules for how light behaves so the same wood, plastic or metal looks believable in different rooms. |
| [PCF Soft Shadows](wiki/lighting/shadows.md#item-47) | Check several nearby points on a shadow map and average the answers to soften jagged edges. |
| [PCSS (Percentage-Closer Soft Shadows)](wiki/lighting/shadows.md#item-48) | Measure the gap between an object and its shadow to make the shadow sharper nearby and softer farther away. |
| [Per-Object Motion Blur](wiki/picture/motion.md#item-453) | Blurs a spinning wheel while the camera and background stay still. |
| [Perlin and simplex noise](wiki/world/generation.md#item-385) | Produce smoothly changing random-looking values for hills, clouds or patches of vegetation. |
| [Perspective projection and field of view (FOV)](wiki/picture/framing.md#item-242) | Makes distant things look smaller. A wider field of view shows more to the sides but can stretch the edges. |
| [Photo Mode & Free Cam](wiki/play/interface.md#item-543) | Lets players move the camera away from the character to compose their own shots. |
| [Photogrammetry Realism](wiki/world/terrain.md#item-476) | Reconstructs real objects or terrain from overlapping photos taken from different angles. |
| [Physical Animation](wiki/movement/personality.md#item-491) | Uses simulated forces to follow an animated pose while still reacting to pushes. |
| [Physical Camera (Aperture, Shutter, ISO)](wiki/picture/framing.md#item-459) | Links brightness, focus blur and motion blur to familiar camera controls. |
| [Physical Sky Atmosphere](wiki/world/sky.md#item-165) | Calculates how air scatters sunlight so the sky changes as the sun sets or the camera climbs. |
| [Physical Sun & Sky](wiki/lighting/lamps.md#item-21) | Links the sky’s color and brightness to the sun’s position and the air around it. |
| [Physically Based Light Units (Lux, Lumens, Candela)](wiki/lighting/lamps.md#item-40) | Lumens measure total output. Candelas measure strength in one direction. Lux measures how much light arrives per square meter. |
| [Physics interpolation](wiki/movement/timing.md#item-344) | Draws between two known simulation positions to smooth motion when physics and the screen update at different rates. |
| [Pivot Painter](wiki/world/weather.md#item-199) | Saves hinge positions in pictures so the graphics chip knows where each branch should bend. |
| [Pixel Art & HD-2D](wiki/art/style.md#item-473) | Uses visible pixel patterns, sometimes mixing 2D characters with 3D scenery and lighting. |
| [Planar Reflections](wiki/lighting/mirrors.md#item-71) | Draw the scene again from a mirrored camera for a convincing flat mirror or still lake. |
| [Point / Spot / Rect / Area Lights](wiki/lighting/lamps.md#item-23) | A point light shines all around. A spotlight makes a cone. An area light shines from a shape like a rectangular window. |
| [Poisson disk sampling](wiki/world/generation.md#item-388) | Scatters points with a minimum gap, keeping trees from piling up or lining up in a grid. |
| [Portal and room culling](wiki/speed/visibility.md#item-341) | Uses doorways and room connections to skip whole areas the camera cannot see. |
| [Practical Lights](wiki/lighting/direction.md#item-28) | Put visible light sources in the scene, like a desk lamp beside a book. |
| [Prefetching](wiki/speed/loading.md#item-328) | Guesses what you’ll need soon, like the track beyond the next turn, and starts loading it early. |
| [Premultiplied alpha](wiki/surfaces/alpha.md#item-266) | Stores colors already scaled by opacity, which helps prevent dark borders around filtered sprites when blended correctly. |
| [Procedural Animation](wiki/movement/feet.md#item-488) | Calculates motion as you play, like a creature choosing where to plant each leg. |
| [Procedural Audio](wiki/sound/life.md#item-572) | Makes or changes sounds using rules, like an engine note that follows the motor’s speed. |
| [Procedural Content Generation (PCG)](wiki/world/generation.md#item-546) | Uses rules to create content like hills, towns or loot instead of placing each piece by hand. |
| [Procedural Dungeon Generation](wiki/world/generation.md#item-537) | Arranges rooms, passages and encounters by rules so each run can give you a different map. |
| [Procedural Materials](wiki/surfaces/coverage.md#item-137) | Build surface patterns from rules, so changing a number can make marble veins wider. |
| [Procedural Scattering](wiki/world/plants.md#item-207) | Places many objects using rules and a little randomness, saving artists from planting every tree. |
| [PSO Precaching](wiki/speed/hardware.md#item-231) | Prepares combinations of graphics programs and drawing settings, called pipeline state objects, to reduce first-use hiccups. |

[↑ A–Z](#letters)

## R

| Name | What it does |
| --- | --- |
| [Rack Focus / Focus Pull](wiki/picture/lens.md#item-467) | Moves focus from one distance to another, like shifting attention from a key to a guard behind it. |
| [Radiance Cache](wiki/lighting/indirect.md#item-8) | Saves recent light calculations so nearby pixels or later frames can reuse them. |
| [Ragdoll](wiki/movement/personality.md#item-490) | Lets physics take over a jointed body so it tumbles down stairs. |
| [Rain / Snow Particles](wiki/world/weather.md#item-181) | Animate lots of little streaks or flakes around the camera to show precipitation. |
| [Rasterization](wiki/speed/drawing.md#item-237) | Turns triangles into the little patches of screen they cover. This is how most games draw solid objects. |
| [Ray Queries / Inline Ray Tracing](wiki/lighting/rays.md#item-80) | Let an ordinary graphics program ask a question like “Is anything between this point and the lamp?” |
| [Ray Reconstruction (DLSS RR)](wiki/lighting/noise.md#item-292) | Uses AI to turn sparse ray samples into steadier reflections and lighting, replacing several separate cleanup filters. |
| [Ray-Traced AO (RTAO)](wiki/lighting/contact.md#item-60) | Sends short rays in many directions to check how enclosed a spot is, even outside the picture. |
| [Ray-Traced Reflections](wiki/lighting/mirrors.md#item-72) | Follow a reflected ray into the 3D world so a puddle can show a building behind you. |
| [Ray-Traced Shadows](wiki/lighting/blockers.md#item-53) | Follow lines from a surface toward a light to see what gets in the way. |
| [Raycast](wiki/movement/collision.md#item-349) | Sends out an invisible line to ask what it hits first, useful for aiming and finding the floor. |
| [Rayleigh Scattering](wiki/world/sky.md#item-166) | Describes how tiny air molecules scatter blue light more strongly, giving us blue skies and reddish sunsets. |
| [Reactive masks](wiki/picture/ghosting.md#item-296) | Flag pixels like sparks or glass where an upscaler should trust the current picture more than older ones. |
| [Real-time GI](wiki/lighting/bounce.md#item-2) | Updates bounced light as you play, so opening a door can brighten the room. |
| [Reduced motion and flash controls](wiki/picture/motion.md#item-408) | Let players tone down camera bob, shake, blur and rapid flashes separately. |
| [Reflection Captures](wiki/lighting/mirrors.md#item-69) | Record the surrounding view used by a reflection probe, often as six pictures facing different ways. |
| [Reflection Probes](wiki/lighting/mirrors.md#item-68) | Supply nearby objects with a stored view of their surroundings, useful for shiny metal. |
| [Refraction](wiki/world/underwater.md#item-189) | Bends the view through a clear material, like a straw appearing crooked in a drink. |
| [Render Graph](wiki/speed/rendering.md#item-236) | Maps which drawing jobs need results from other jobs so the engine can order work and reuse memory. |
| [Render to texture / framebuffer object (FBO)](wiki/speed/drawing.md#item-249) | Draws into an image the game can use later, like the live picture on a security monitor. |
| [Resolution scaling](wiki/picture/upscaling.md#item-325) | Changes how many pixels the world is drawn with. Drawing fewer saves graphics work, while menus can stay sharp. |
| [Responsive Controls](wiki/play/input.md#item-525) | Make the character react promptly and predictably to what the player does. |
| [ReSTIR](wiki/lighting/many.md#item-37) | Keeps a few good lighting samples and shares them with nearby pixels and later frames to save work. |
| [Retargeting](wiki/movement/rig.md#item-500) | Adapts a movement recorded for one skeleton so a differently built character can use it. |
| [Reverb Zones](wiki/sound/position.md#item-569) | Change how sounds linger depending on the space, like a tiled tunnel versus a bedroom. |
| [Reversed Z](wiki/speed/drawing.md#item-244) | Flips the depth scale. With the right floating-point setup, distant surfaces are less likely to flicker through each other. |
| [Ribbon and trail renderers](wiki/art/effects.md#item-314) | Join recent positions into a strip, useful for a sword arc, skid mark or comet tail. |
| [Rigid Body Physics](wiki/movement/physics.md#item-510) | Moves solid shapes according to weight, speed, spin and collisions without bending them. |
| [Rim Light](wiki/lighting/direction.md#item-31) | Draws a bright edge along a character so they stand out against the background. |
| [Ripples](wiki/world/water.md#item-196) | Send little waves outward from a splash, a footstep or a raindrop. |
| [Road Generation](wiki/world/building.md#item-551) | Turns paths and road rules into surfaces, bends, verges and intersections. |
| [Rocks & Debris Scattering](wiki/world/plants.md#item-210) | Places stones and loose pieces in believable groups, like rubble beneath a cliff. |
| [Rollback netcode (GGPO)](wiki/logic/lag.md#item-432) | Predicts missing inputs, then rewinds and quickly replays the game if the real inputs differ. |
| [Room Tone & Walla](wiki/sound/life.md#item-583) | Fill quiet gaps with the natural sound of a room or the indistinct murmur of a crowd. |
| [Root Motion](wiki/movement/feet.md#item-486) | Lets the animation itself move the character through the world, helping feet stay in sync with the ground. |
| [Roughness Maps](wiki/surfaces/finish.md#item-99) | Mark which patches give a sharp reflection and which spread it out, like greasy fingerprints on glass. |
| [RT Caustics](wiki/lighting/rays.md#item-87) | Tracks light focused by glass or water to make bright shapes, like sunlight through a bottle. |
| [RT Global Illumination (RTGI)](wiki/lighting/rays.md#item-83) | Tracks rays that bounce off surfaces to find where indirect light should go. |
| [RT Reflections](wiki/lighting/rays.md#item-84) | Another name for ray-traced reflections. A shiny helmet can show what’s behind the camera. |
| [RT Shadows](wiki/lighting/rays.md#item-85) | Another name for ray-traced shadows. A fence can block sunlight even when the fence is off screen. |
| [RT Translucency](wiki/lighting/rays.md#item-86) | Traces light through see-through materials so thick glass can bend the view behind it. |
| [Runtime Virtual Texturing](wiki/speed/storage.md#item-162) | Saves details drawn by the game into reusable texture pages, helping roads and rocks blend into terrain. |

[↑ A–Z](#letters)

## S

| Name | What it does |
| --- | --- |
| [Scale Reference](wiki/world/layout.md#item-559) | Puts a familiar object like a doorway beside something huge to show its size. |
| [Screen Shake](wiki/picture/motion.md#item-517) | Nudges the picture when something happens, like a heavy landing. Give players a way to reduce it. |
| [Screen-space directional occlusion (SSDO)](wiki/lighting/contact.md#item-284) | Estimates which directions are blocked and where nearby color may bounce, instead of just darkening a corner. |
| [Screen-Space Effects](wiki/art/effects.md#item-515) | Work on the camera’s picture, like putting raindrops on the player’s visor. |
| [Screen-Space GI (SSGI)](wiki/lighting/indirect.md#item-11) | Estimates bounce light from what the camera sees. A bright wall can stop helping when you turn away. |
| [Screen-Space Reflections (SSR)](wiki/lighting/mirrors.md#item-66) | Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen. |
| [Screen-Space Shadows](wiki/lighting/blockers.md#item-50) | Look along the visible picture toward a light for blockers. Anything off camera can be missed. |
| [Screen-Space Subsurface Scattering](wiki/surfaces/coatings.md#item-115) | Blends light across nearby visible pixels to mimic the soft look of skin. |
| [Secondary Motion](wiki/movement/personality.md#item-499) | Adds movement caused by another motion, like a backpack bouncing as someone runs. |
| [Seeded generation](wiki/world/generation.md#item-384) | Starts a repeatable sequence of choices from a number, letting players share a world made with the same rules. |
| [Sensitivity and response curves](wiki/play/input.md#item-398) | Decide how much the camera moves for a given input, allowing both careful aiming and fast turns. |
| [Server authority](wiki/logic/network.md#item-424) | Makes one machine responsible for deciding what happened so players can agree on scores, hits and positions. |
| [Server reconciliation](wiki/logic/lag.md#item-428) | Corrects a prediction using the server’s answer, then reapplies any newer inputs. |
| [Set Dressing](wiki/world/building.md#item-552) | Adds objects that make a place feel used, like muddy boots beside a door. |
| [Shader Caching](wiki/speed/hardware.md#item-230) | Saves prepared graphics programs so the game can reuse them without rebuilding them every time. |
| [Shadow Bias / Slope Bias](wiki/lighting/shadows.md#item-55) | Nudges the shadow comparison to stop speckles. Too much makes shadows detach from feet. |
| [Shadow map caching](wiki/lighting/shadows.md#item-280) | Reuses a shadow until the light or something casting that shadow moves. |
| [Shadow Maps](wiki/lighting/shadows.md#item-43) | Draw the scene from a light’s viewpoint to find what blocks the light. |
| [Shallow-water simulation](wiki/world/water.md#item-368) | Updates water height and flow across a grid so splashes can spread and waves can bend around obstacles. |
| [Shape cast / sweep](wiki/movement/collision.md#item-350) | Moves a whole test shape along a path to check clearance, like asking whether a character can fit through a doorway. |
| [Sharpening](wiki/picture/color.md#item-458) | Increases contrast around edges to make a soft image look crisper. Too much adds halos. |
| [Sheen](wiki/surfaces/coatings.md#item-112) | Adds a soft, fuzzy glow near the edges of fabrics like velvet. |
| [Shoreline Waves](wiki/world/water.md#item-191) | Roll in and break as the water gets shallow, helping the ocean meet the beach naturally. |
| [Sidechain Ducking](wiki/sound/mix.md#item-581) | Automatically turns one sound down when another starts, like lowering music during speech. |
| [Sightlines & Framing Corridors](wiki/world/layout.md#item-561) | Control what players can see from a route, like revealing a tower between two buildings. |
| [Signed distance field (SDF)](wiki/speed/drawing.md#item-276) | Stores how far a point is from a surface and which side it’s on. Useful for smooth shapes and soft shadows. |
| [Signed distance field GI (SDFGI)](wiki/lighting/indirect.md#item-279) | Uses a distance map of the scenery to estimate how changing lights bounce around buildings and landscapes. |
| [Signed distance field text (SDF / MSDF)](wiki/art/pixel.md#item-311) | Stores distances from letter edges so words stay sharp at many sizes. Multiple channels help preserve corners. |
| [Silhouette Detail](wiki/art/shape.md#item-153) | Puts detail on the outer edge of a shape, where even a shadow would show it. |
| [Silhouette Readability](wiki/world/layout.md#item-558) | Makes a shape recognizable by its outline alone, even at a distance. |
| [Simulation LOD / update throttling](wiki/speed/loading.md#item-342) | Updates distant people or machines less often, leaving more time for nearby action. |
| [Skeletal Animation](wiki/movement/rig.md#item-477) | Moves an invisible skeleton that bends the character’s outer shape. |
| [Skin Shading](wiki/movement/personality.md#item-498) | Combines skin color, fine texture, surface shine and light spreading beneath the surface. |
| [Skinning and bone weights](wiki/movement/rig.md#item-361) | Decide how strongly each bone pulls on nearby points of the model, so an elbow bends instead of splitting. |
| [Sky Dome](wiki/world/sky.md#item-177) | Wraps a painted or generated sky around the scene like the inside of a giant bowl. |
| [Sky Light](wiki/lighting/lamps.md#item-15) | Lights the scene from the surrounding sky, including places the sun misses. |
| [Skylight Occlusion](wiki/lighting/bounce.md#item-16) | Checks how much sky a spot can see so a cave stays darker than a field. |
| [Sleeping bodies](wiki/movement/physics.md#item-356) | Pause physics work on objects that have settled until something disturbs them. |
| [SMAA](wiki/picture/jaggies.md#item-220) | Subpixel morphological anti-aliasing recognizes patterns like stair steps and blends the edges they form. |
| [Smoke / Fire Simulation](wiki/art/effects.md#item-507) | Moves heat, smoke and swirling air together so a plume curls as it rises. |
| [Smoothing Groups](wiki/art/shape.md#item-152) | Tell the renderer which neighboring faces should look smoothly joined and which should meet at a crease. |
| [Snapshot interpolation](wiki/logic/lag.md#item-429) | Smooths other players’ movement by showing a point between two received updates, at the cost of a little delay. |
| [Snow Accumulation](wiki/surfaces/age.md#item-135) | Builds up snow where it can rest, like rooftops and branch tops. |
| [Soft Body](wiki/movement/physics.md#item-512) | Allows objects to dent, stretch or wobble when pushed, like a ball of jelly. |
| [Soft Particles](wiki/art/effects.md#item-505) | Fade smoke and other flat effects near solid objects so they don’t form a hard line through the floor. |
| [Sound Bridge (Audio Pre-Lap)](wiki/sound/mix.md#item-580) | Starts a sound from the next scene early so the transition feels connected. |
| [Sound variations / round robin](wiki/sound/life.md#item-418) | Picks different recordings of the same action so ten footsteps don’t sound like the same tap repeated. |
| [Spatial Audio](wiki/sound/position.md#item-566) | Makes a sound seem to come from a place, like footsteps above and behind you. |
| [Spatial partitioning (grid, quadtree, octree)](wiki/speed/organizing.md#item-339) | Divides space into neighborhoods so a nearby-object search can skip most of the world. |
| [Spatial UI / World-Space Markers](wiki/play/interface.md#item-531) | Pin information to places in the world, like a floating arrow above a destination. |
| [Spatial upscaling](wiki/picture/upscaling.md#item-286) | Enlarges just the current frame. It can’t leave trails from older frames but has fewer clues for tiny details. |
| [Specular Anti-Aliasing](wiki/lighting/mirrors.md#item-78) | Calms sparkles on distant shiny objects by smoothing tiny changes in the direction their surfaces face. |
| [Specular Highlights](wiki/lighting/mirrors.md#item-77) | Create bright glints where a light reflects toward your eye. |
| [Specular Occlusion](wiki/lighting/contact.md#item-63) | Dials down shiny reflections in sheltered spots, so the underside of a car doesn’t gleam like open sky. |
| [Sphere tracing / distance-field ray marching](wiki/speed/drawing.md#item-277) | Moves along a ray in safe steps based on the distance to the nearest surface, slowing near a hit. |
| [Spherical Harmonics (SH) Lighting](wiki/lighting/indirect.md#item-18) | Packs a smooth pattern of light from many directions into a handful of numbers. |
| [Spline Tools](wiki/world/building.md#item-550) | Let artists draw smooth paths through a few control points to guide roads, rails or camera moves. |
| [Sprite trails / afterimages](wiki/art/effects.md#item-313) | Leave fading copies of a character behind a dash so the direction and speed are easy to read. |
| [Sprites](wiki/art/pixel.md#item-301) | Use flat pictures for characters, scenery or effects. Swapping pictures creates animation. |
| [Squash & Stretch](wiki/art/impact.md#item-527) | Changes a shape briefly to show force, like a bouncing ball flattening as it lands. |
| [SSAO](wiki/lighting/contact.md#item-57) | Uses distances in the current picture to guess which corners need darkening. Short for screen-space ambient occlusion. |
| [Star Field / Night Sky](wiki/world/sky.md#item-178) | Adds stars, sky glow and other distant details so the night sky has depth and direction. |
| [State Machines](wiki/movement/feet.md#item-485) | Choose which action plays and when it can change, like switching from jumping to landing on contact. |
| [State replication](wiki/logic/network.md#item-426) | Sends important changes like a door opening from one machine to the others. |
| [Stealth Vision Cones & Light Gems](wiki/play/combat.md#item-541) | Show where a guard can see and how exposed the player is. |
| [Steering and flocking](wiki/logic/routes.md#item-375) | Combine simple rules like staying together, matching direction and keeping personal space so a flock moves naturally. |
| [Stencil buffer](wiki/speed/drawing.md#item-245) | Gives pixels little labels so the game can draw only inside a portal or around a selected object. |
| [Stepped Animation (On 2s & Halftone)](wiki/art/impact.md#item-470) | Holds poses for multiple frames to make motion look deliberately hand-animated. |
| [Stereo rendering and multiview](wiki/speed/hardware.md#item-300) | Draw slightly different views for each eye. Multiview lets them share some drawing work. |
| [Stick dead zones](wiki/play/input.md#item-397) | Ignore tiny stick movements near the center to prevent drift. Too large a zone makes aiming feel unresponsive. |
| [Stochastic SSR](wiki/lighting/mirrors.md#item-74) | Vary reflection directions across pixels or frames, then blend the results to imitate rough surfaces. |
| [Stochastic Texturing](wiki/surfaces/coverage.md#item-126) | Randomly choose and blend texture samples to hide repeating patterns across large surfaces. |
| [Strand Hair](wiki/movement/personality.md#item-494) | Draws many individual hairs so light can catch fine wisps around the head. |
| [Streaming](wiki/speed/loading.md#item-160) | Loads and unloads world data as you travel so the entire game needn’t fit in memory at once. |
| [Stylized PBR (Painterly Realism)](wiki/art/style.md#item-468) | Combines hand-painted colors and shapes with materials that respond believably to changing light. |
| [Sub-Bass / LFE Impact](wiki/sound/life.md#item-582) | Adds a low thump you can feel. LFE is a separate channel for low-frequency effects. |
| [Substepping](wiki/movement/timing.md#item-345) | Divides a physics update into smaller steps to help fast objects, joints and stacks behave better. |
| [Subsurface Scattering (SSS)](wiki/surfaces/coatings.md#item-114) | Lets light enter a material and come out nearby, giving skin or wax a soft glow. |
| [Subtitles and closed captions](wiki/play/access.md#item-406) | Subtitles show speech. Captions can also identify speakers, directions and sounds like an approaching engine. |
| [Supersampling (SSAA)](wiki/picture/jaggies.md#item-285) | Draws the whole picture larger and shrinks it down. Cleans up fine details but costs a lot of drawing time. |
| [Surfel GI](wiki/lighting/indirect.md#item-9) | Puts tiny light collectors on surfaces to track how light bounces between them. |
| [SVGF / Temporal Denoiser](wiki/lighting/noise.md#item-90) | Uses past frames and nearby pixels to smooth grainy areas while keeping clear edges sharp. |

[↑ A–Z](#letters)

## T

| Name | What it does |
| --- | --- |
| [TAA (Temporal Anti-Aliasing)](wiki/picture/jaggies.md#item-213) | Combines information from several frames to calm flickering edges. Moving objects can leave faint trails. |
| [Telegraphing & Anticipation Cues](wiki/play/combat.md#item-532) | Warn players about what’s coming, like a glowing circle before a blast. |
| [Temporal Reprojection](wiki/picture/ghosting.md#item-221) | Works out where a visible point was in the last picture so its old color or lighting can help now. |
| [Temporal upscaling](wiki/picture/upscaling.md#item-287) | Combines smaller pictures taken over time to reconstruct detail. Wrong motion information can leave trails. |
| [Terrain Blending](wiki/world/plants.md#item-211) | Softens the seam where a rock or building meets the ground by mixing their surface details. |
| [Tessellation](wiki/surfaces/depth.md#item-103) | Divides big triangles into smaller ones so a surface can bend or take on extra detail. |
| [Texel density](wiki/surfaces/coverage.md#item-255) | Controls how many texture dots cover a meter of surface so one wall doesn’t look blurrier than its neighbor. |
| [Texture arrays](wiki/surfaces/markings.md#item-261) | Store equally sized images in separate layers so a tile can repeat without picking up its neighbor’s border. |
| [Texture Atlases](wiki/surfaces/markings.md#item-122) | Pack several small pictures into one larger picture so objects can share a texture. |
| [Texture Bombing / Anti-Tiling](wiki/surfaces/coverage.md#item-125) | Scatter little patches or rotate repeated pieces so the same stain doesn’t appear every few steps. |
| [Texture compression (BCn, ASTC, ETC2)](wiki/speed/storage.md#item-263) | Stores picture blocks in compact formats the graphics chip can read directly, trading some detail for memory. |
| [Texture Streaming](wiki/speed/storage.md#item-164) | Brings in sharper or softer versions of textures as needed to stay within graphics memory limits. |
| [Thin-Film Iridescence](wiki/surfaces/coatings.md#item-113) | Makes a thin coating change color with the viewing angle, like a soap bubble. |
| [Three-Point Lighting](wiki/lighting/direction.md#item-30) | Uses a main light for shape, a softer fill for shadows and a backlight for separation. |
| [Tick rate](wiki/logic/network.md#item-425) | How often the game or server advances its simulation. The screen can draw more or fewer times than this. |
| [Tileable Textures](wiki/surfaces/coverage.md#item-124) | Match at opposite edges so one small image can cover an entire floor without seams. |
| [Tiled Lighting](wiki/lighting/many.md#item-35) | Splits the screen into small tiles and gives each tile a shorter list of lights to check. |
| [Tilemaps](wiki/art/pixel.md#item-302) | Build a level from repeated picture tiles, like making a town from squares of road, grass and roof. |
| [Time-of-Day Lighting](wiki/lighting/lamps.md#item-42) | Moves the sun and changes the sky, light colors and shadows as the game clock advances. |
| [TLAS / BLAS](wiki/lighting/rays.md#item-82) | A bottom-level structure groups one model’s triangles. A top-level one organizes the copies placed around the world. |
| [Tone Mapping](wiki/picture/brightness.md#item-438) | Fits the scene’s bright and dark areas into what your display can show without losing all the cloud detail. |
| [Translucency](wiki/surfaces/coatings.md#item-116) | Lets some light pass through while scattering it, like frosted glass. |
| [Transmission](wiki/surfaces/coatings.md#item-118) | Describes light passing through a surface, whether the result looks clear or cloudy. |
| [Traversal & Parkour Flow](wiki/play/challenge.md#item-542) | Connects moves like sprinting, vaulting and climbing so obstacles don’t constantly break momentum. |
| [Tree Impostors](wiki/world/plants.md#item-202) | Swap distant trees for pictures to keep a forest affordable to draw. |
| [Triggers / sensors](wiki/movement/collision.md#item-351) | Detect entry and exit without physically blocking movement, useful for checkpoints and pickups. |
| [Trilinear filtering](wiki/surfaces/coverage.md#item-258) | Blends between two mipmap sizes so the floor doesn’t show a sudden line where detail changes. |
| [Trim Sheets](wiki/surfaces/markings.md#item-123) | Put reusable strips of detail on one texture, like molding and metal edging for many buildings. |
| [Triplanar Mapping](wiki/surfaces/coverage.md#item-105) | Projects a texture from three directions and blends them, keeping grass from stretching down a cliff. |
| [TSR (Temporal Super Resolution)](wiki/picture/upscaling.md#item-214) | Builds a larger, sharper picture from several smaller frames. Unreal Engine’s version is called TSR. |
| [Two-Sided Foliage Shading](wiki/world/plants.md#item-117) | Lights both sides of thin leaf shapes so their undersides can glow in sunlight. |

[↑ A–Z](#letters)

## U

| Name | What it does |
| --- | --- |
| [UI scaling and text reflow](wiki/play/access.md#item-404) | Enlarge words and controls while rearranging the layout to fit the screen. |
| [Underwater Fog](wiki/world/underwater.md#item-188) | Fades distant objects and filters their colors to make the camera feel submerged. |
| [Utility AI](wiki/logic/decisions.md#item-379) | Scores possible actions by how useful each one is right now, so hunger can outweigh curiosity. |
| [UV mapping](wiki/surfaces/coverage.md#item-254) | Tells the game how to wrap a flat picture around a 3D shape, like a label on a bottle. |

[↑ A–Z](#letters)

## V

| Name | What it does |
| --- | --- |
| [Value Hierarchy](wiki/world/layout.md#item-556) | Uses light and dark areas to make important things stand out even without color. |
| [Variable Rate Shading](wiki/speed/hardware.md#item-232) | Shares a shading calculation across several pixels where the eye is less likely to notice. |
| [Variable refresh rate (VRR, FreeSync, G-SYNC)](wiki/speed/display.md#item-319) | Lets a compatible screen follow the game’s changing frame rate within a supported range, reducing tearing and judder. |
| [Variance shadow maps](wiki/lighting/shadows.md#item-281) | Store depth statistics that can be blurred for soft shadows, sometimes letting light through where it shouldn’t. |
| [Vehicle Physics](wiki/movement/physics.md#item-511) | Models things like tire grip and suspension so a vehicle turns, slides and bounces. |
| [Vertex animation textures (VAT)](wiki/movement/rig.md#item-363) | Store the positions of a model’s points over time in pictures so the graphics chip can replay complex movement. |
| [Vertex cache optimization](wiki/speed/storage.md#item-334) | Orders triangles so the graphics chip can reuse corner calculations it just did. |
| [Vertex Color Blending](wiki/surfaces/age.md#item-108) | Uses colors painted on a model’s corners to control where materials like moss appear. |
| [Vertex shader](wiki/speed/drawing.md#item-239) | A tiny program that moves each corner of a model into place for the camera. |
| [Vertex Wind](wiki/world/weather.md#item-198) | Moves points on a plant model as it’s drawn, bending the tips while keeping roots still. |
| [Vertical synchronization (VSync)](wiki/speed/display.md#item-318) | Waits for a screen refresh before swapping pictures to prevent a visible tear. It can add delay. |
| [Verticality & Multi-Level Design](wiki/world/layout.md#item-563) | Add meaningful paths above or below one another, like a roof route over an alley. |
| [Vignette](wiki/picture/color.md#item-455) | Darkens the picture near the corners to draw attention inward. |
| [Virtual Geometry (Nanite-style)](wiki/speed/distance.md#item-140) | Breaks detailed models into chunks and streams just enough triangles for the current view. |
| [Virtual Shadow Maps](wiki/lighting/shadows.md#item-46) | Split large shadow maps into tiny pages and draw the pieces the camera needs. |
| [Virtual Texturing](wiki/speed/storage.md#item-161) | Cuts huge textures into pages and keeps the visible pieces at the detail they need. |
| [Visibility buffer](wiki/speed/rendering.md#item-253) | Stores which triangle won each pixel and looks up surface details later, saving space compared with storing many properties. |
| [Visual sound indicators](wiki/play/access.md#item-407) | Show where important noises come from, useful when a player can’t hear them. |
| [Voice limiting and prioritization](wiki/sound/playback.md#item-419) | Cap how many sounds play at once and keep important ones like warning cues audible. |
| [Voice virtualization](wiki/sound/playback.md#item-420) | Stops spending work on an inaudible sound while tracking where it should resume if you move closer. |
| [Volumetric Clouds](wiki/world/sky.md#item-175) | Build clouds with depth so light can pass through thin edges and you can fly inside. |
| [Volumetric Fog](wiki/world/fog.md#item-171) | Treats fog as something lights can shine through, letting headlights carve bright cones in the mist. |
| [Voronoi / cellular noise](wiki/world/generation.md#item-387) | Splits space into regions around scattered points, useful for cracked mud, stones and territories. |
| [Voxel Art](wiki/art/style.md#item-474) | Builds shapes from small blocks of volume, like constructing a world out of cubes. |
| [Voxel GI (VXGI)](wiki/lighting/indirect.md#item-10) | Divides the world into little cubes and uses their light to estimate the bounce. |

[↑ A–Z](#letters)

## W

| Name | What it does |
| --- | --- |
| [Water Caustics](wiki/world/underwater.md#item-187) | Make moving webs of light on a pool floor where ripples concentrate sunlight. |
| [Water Reflections](wiki/world/underwater.md#item-194) | Show the sky and surroundings on water, with waves breaking the reflected picture into moving pieces. |
| [Wave Function Collapse (WFC)](wiki/world/generation.md#item-389) | Builds a pattern by picking tiles that fit neighboring tiles, like connecting road pieces in a puzzle. |
| [Wear & Tear / Edge Wear](wiki/surfaces/age.md#item-130) | Expose worn corners and scratches where an object gets handled or bumped. |
| [Weather System](wiki/world/weather.md#item-180) | Coordinates clouds, rain, wind, sound and lighting so a storm arrives as one event. |
| [Weathering](wiki/surfaces/age.md#item-131) | Adds changes from time and exposure, like rust below a bolt or fading on a sunny wall. |
| [Weighted blended order-independent transparency (OIT)](wiki/surfaces/alpha.md#item-267) | Combines layers like smoke without sorting every piece. The overlap is approximate. |
| [Weighted Normals](wiki/art/shape.md#item-151) | Give larger or more prominent faces more say in shading so broad panels look flat beside rounded edges. |
| [Wet Surfaces](wiki/world/weather.md#item-195) | Make soaked objects look darker or shinier, like rocks just above the waterline. |
| [Wetness / Rain Puddles](wiki/surfaces/age.md#item-134) | Darken soaked areas and add shiny pools in low spots when it rains. |
| [White Balance](wiki/picture/color.md#item-463) | Adjusts colors so a white object can still look white under a yellow lamp. |
| [Wind System](wiki/world/weather.md#item-182) | Shares wind direction and strength across grass, smoke and other moving things. |
| [World Partition / Streaming](wiki/speed/loading.md#item-544) | Splits a world into cells that can load separately as the player travels. |

[↑ A–Z](#letters)

## X

| Name | What it does |
| --- | --- |
| [XeSS](wiki/picture/upscaling.md#item-217) | Intel’s Xe Super Sampling uses AI and earlier frames to reconstruct a higher-resolution image. |

[↑ A–Z](#letters)
