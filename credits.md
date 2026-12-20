# Credits

Hack Club Tycoon is built almost entirely out of pixel art other people made. Here's who made what, and what you're allowed to do with it if you want to reuse any of this.

Almost everything under `main/assets/` came from an itch.io pack. The licence files are still sitting next to the art in each folder, so if something here is vague, go read those.

## Art

### Modern Interiors (free version 2.2) — LimeZu

`main/assets/environment/modern_interiors/`, `main/assets/characters/modern_interiors/`, and the cropped sprites in `main/assets/environment/interiors_props/`.

This is where the rooms come from. Walls, floors, rugs, the sofa, the table. The free version is roughly 1% of the full pack, so if you like it, the full one is about a dollar.

Non-commercial only. You can edit it for non-commercial projects, you can't resell it. Licence: [LICENSE.txt](main/assets/environment/modern_interiors/LICENSE.txt)

### Tiny Home Office 1.1.0 — Junnolu

`main/assets/environment/tiny_home_office/`

The small props and the desk shadows come from here. Eight palettes, day and night versions, plus the lamp glow sprites the rooms don't use yet.

Free for games, videos, streams, commercial or not. Don't resell it as an asset pack, don't claim it, don't feed it to a model. Junnolu doesn't require credit, but "Art by Junnolu" is a nice thing to leave in. Licence: [LICENSE.txt](main/assets/environment/tiny_home_office/LICENSE.txt)

### Office Furniture Pixel Art

`main/assets/environment/office_furniture/`

Desks, chairs, printers, plants, filing cabinets, the vending machine, the whiteboard, all the wall bits. This one arrived as `Office-Furniture-Pixel-Art.zip` with no readme and no licence file in it, so check with the original source before you sell anything with it in.

### Villagers & Portraits 1.0

`main/assets/characters/villagers/` and `main/assets/ui/villagers_ui/`

The gappies. Walk cycles, sitting frames, the 34 character portraits with eight expressions each, the emotes, the dialogue bubbles. Right now only the walk sheets and portraits are wired up; the expressions are sitting there waiting.

Free for personal and commercial projects, jams included. Edit it, recolour it, don't resell it on its own. Licence: [LICENSE.txt](main/assets/characters/villagers/LICENSE.txt)

## UI and fonts

### Generic Dark Pixel GUI (GuiAssets)

`main/assets/ui/generic_dark/`

Every panel, button and stylebox in the game. It also bundles the Nb Pixel Font Bundle — 20 public domain pixel fonts, free for anything, no credit needed ([itch.io](https://nimblebeastscollective.itch.io/nb-pixel-font-bundle)). The modals use TinyPixie2 from that bundle. Font notes: [_README.md](main/assets/ui/generic_dark/fonts/_README.md)

### BoldPixels — Yūki

`main/assets/fonts/bold_pixels/`

 CC BY-SA 4.0, so credit is required: "BoldPixels by YukiPixels", link to the licence, and say if you changed it. [yukipixels.itch.io/boldpixels](https://yukipixels.itch.io/boldpixels) · [license.txt](main/assets/fonts/bold_pixels/license.txt)

### Transition shader

`main/assets/shaders/transition.gdshader`

Came out of `trnsitions.zip` with no licence or readme attached, same situation as the furniture pack.

## Everything else

The game itself is Godot 4 (MIT). It was built in the Godot editor with the [godot_super-wakatime](main/addons/) addon running, which is also MIT.

Sound is generated at runtime by `scripts/autoload/sfx_manager.gd` — sine waves pushed through an `AudioStreamGenerator`. No audio files are bundled, so there's nothing to credit there. If you add music later, this file needs a new section.

`icon.svg` was made for this project.

Thanks to everyone above for putting good pixel art out where a teenager with a laptop can find it.
