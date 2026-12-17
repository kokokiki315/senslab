# Roach Rush

**Play:** https://kokokiki315.github.io/senslab/

A free 3D horror aim game in the browser. You're alone in a dark basement with a flickering bulb and a flashlight, and cockroaches pour out of the walls from every side. Turn, aim, smash.

- Raw mouse input and real FPS sensitivity (CS2, Valorant, Apex and more), with the game's field of view matched
- Crawlers, runners, nest swarms, giant hissers and flyers that go for your face
- Directional skittering audio, jump scares and a swarm finisher
- A Queen boss every 5 waves: she births nymphs and lays egg sacs you have to smash before they hatch
- 13 achievements ("Kill a flyer mid-air", "50-hit combo", "Clear a wave with 1 life left"...)
- Shareable result card: the game-over screen makes an image of your run with a link back to the game
- Progress backup codes: save achievements, best runs and sensitivity to a short code and restore them on any device, no account needed
- Online leaderboard (all time and this week) showing each player's game, sensitivity, DPI and cm/360 through a free Supabase database: see [supabase/README.md](supabase/README.md). Without it, the board shows your own best runs.

## Also included: SensLab aim tools
- **Sensitivity finder**: plays short drills at several sensitivities, fits a curve to your scores and narrows in on your best cm/360
- **Aim trainer**: Gridshot, Wide flick, Micro flick, Strafe tracking
- **Converter**: cm/360 conversion between games
- **360° test**: check and correct that the browser matches your game

Single `index.html`, no build step (Three.js from cdnjs). Best in Chrome or Edge on a desktop with a mouse.
