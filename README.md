# hct 🖥️

hct is a little pixel art tycoon where u run Hack Club. i made it in godot 4.

u start out as one kid in a bedroom with a laptop and $150. u take small client jobs so u can make rent, and if things go well (big if) u end up running a global teen org.

**[go play it here](https://fbiopeningup.itch.io/hct)**

![game](image.png)

## controls

- `WASD` or arrows to walk Banana around
- `E` at the desk to see monday's contracts (works on furniture too)
- click a gappy to see how they're doing
- `Space` to pause
- `1` `2` `3` to go 1x, 2x or 4x
- `M` to shut the sound up
- `Esc` to close stuff

## so what do u actually do?

first, contracts. u pick how to do the job, reply to the client, then squash bugs before the timer runs out.

once that's going, u can hire gappies (ur AI staff) and level them up, launch YSWS programs, run irl events for clout and make ur room less sad.

u also have to deal with HCB. move money around and tag ur receipts, or the auditor gets annoyed. and check what teens submit, bc some of it is sketchy. send those to the fraud squad.

hit 1000 clout and the game ends. miss rent three times and it also ends, just less nicely.

## want to run the code?

```bash
git clone https://github.com/FBIopeningUPP/hct.git
cd hct/main
```

open godot 4, hit "Import", pick `project.godot` and press play. that's it.

## stuff i didn't make

- [LimeZu](https://limezu.itch.io/moderninteriors): Modern Interiors, free version (non-commercial only)
- [Junnolu](https://junnolu.itch.io/tiny-home-office): Tiny Home Office
- [Villagers asset pack](https://limezu.itch.io/villagers): villagers and portraits
- an office furniture pixel art pack
- Generic Dark Pixel GUI and the [Nb Pixel Font Bundle](https://nimblebeastscollective.itch.io/nb-pixel-font-bundle) by NimbleBeast
- BoldPixels font by YukiPixels (CC BY-SA 4.0)

the full licence stuff is in [credits.md](credits.md).

## about AI

yep, i used some. it helped me fix bugs and broken godot scenes, hook up systems (save/load, HCB ledger, YSWS queue, fraud squad), balance numbers and write some of the in-game text.
