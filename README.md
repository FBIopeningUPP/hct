# hct 🖥️

a pixel art tycoon about running Hack Club. u start as one kid with a laptop and $150 in a bedroom, take small client contracts to pay rent, hire gappies (AI staff), launch YSWS programs, run offline events, keep HCB receipts tagged, and somehow end up running a global teen org. made in godot 4.

play it at [fbiopeningup.itch.io/hct](https://fbiopeningup.itch.io/hct)

![game](image.png)

## how to play it
- use `WASD` or arrow keys to walk Banana around
- press `E` near the desk to open the monday contract board, or near furniture to interact
- click any gappy in the room to check their stats, mood and quirk
- press `Space` to pause / resume, `1` `2` `3` for 1x, 2x, 4x speed
- press `M` to mute the sound, `Esc` to close whatever modal is open
- contracts are 3 beats: pick an approach, reply to the client, squash the bugs before the timer runs out
- use **HCB** to move money between funds (and tag receipts before the auditor gets annoyed)
- launch **YSWS** programs, review teen submissions, and flag the sketchy ones to the fraud squad
- host **offline events** for clout, hire and level up your gappies, upgrade the room as you grow
- the game ends when clout hits 1000 or you miss rent three times

## how to use the code
1. Clone the repository:
```bash
git clone https://github.com/FBIopeningUPP/hct.git
```
2. Navigate into the project folder:
```bash
cd hct/main
```
3. Open Godot Engine 4.
4. Click "Import" and select the `project.godot` file inside the `main` folder.
5. Press the "Play" button in the top right to run the game!

## Credits & Third-Party Assets
- **Modern Interiors (free version):** [LimeZu](https://limezu.itch.io/moderninteriors) - non-commercial licence
- **Tiny Home Office:** [Junnolu](https://junnolu.itch.io/tiny-home-office)
- **Villagers & Portraits:** [Villagers asset pack](https://limezu.itch.io/villagers)
- **Office Furniture Pixel Art:** office furniture pixel art pack
- **UI:** Generic Dark Pixel GUI + Nb Pixel Font Bundle ([NimbleBeast](https://nimblebeastscollective.itch.io/nb-pixel-font-bundle))
- **Font:** BoldPixels by YukiPixels (CC BY-SA 4.0)
  
full licence details are in [credits.md](credits.md) - including the non-commercial terms of the Modern Interiors free pack.

## AI Usage Declaration
I used AI to help me with:
- fixing bugs and broken Godot scenes
- building the room scenes and UI layouts
- wiring up systems (save/load, HCB ledger, YSWS queue, fraud squad)
- balancing numbers and writing some of the flavour text
