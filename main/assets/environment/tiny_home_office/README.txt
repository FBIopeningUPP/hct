TINY HOME OFFICE
by Junnolu - version 1.1.0

Pixel art asset pack in top-down 3/4 view: 190 sprites, 23 animations,
26 tilesets and 21 light overlays, in 3 color palettes, each one for day and night
(6 complete versions of everything).

SPECS
- Grid: 16x16 px. Walls, floors and room layout follow this grid; objects keep their real size (no padding).
- PNG with transparency. Scale only by whole numbers (x2, x3, x4) with nearest-neighbor filtering to keep pixels sharp.
- Light comes from the top-left. Front views are symmetric.

FOLDERS
  palette-1/ palette-2/ palette-3/   the three color palettes (.hex and .gpl palette files included)
    day/  night/                     same file names in both: switching folders switches the time of day
      sprites/                       one PNG per object
      tiles/                         single tiles (floors, walls, shadows)
      tilesets/                      tile sheets + Tiled tileset files (.json)
      animations/                    <id>/<id>_01.png ... (frames) and <id>.png (horizontal strip, same order)
      atlas/                         objects.png + objects.json: every sprite in one image
      aseprite/                      Aseprite source files: one per object (views and animations as tagged frames),
                                     tilesets/ with the tile grid set; the pack palette is loaded in each file
  lights/                            light glows and their animations (shared by all palettes)
  manifest.json                      machine-readable list of every file, size, frame count and timing

NAMING
  <name>              front view
  <name>-side         side view, facing right (for the left wall or a sideways placement)
  <name>-side-flip    side view mirrored, facing left (for the right wall)
  <name>-flip         mirrored version (corner pieces)
  <name>-back         back view (for furniture standing in the middle of a room)
  <name>-empty        same furniture with free shelves and top, to place small items on
  <name>-open         doors or drawers open
  <name>-closed       closed state
  <name>-on           light or screen turned on
  <name>-night        window at night (dark sky); -night-stars and -night-moon add stars or the moon
  door-side / door-open-side: closed / open door for a cut in a straight side wall.
  door-swing: one 32 x 64 door leaf animation, 5 frames at 90 ms.
  Wall                       Open    Close   Placement
  Front                      1 -> 5  5 -> 1  Overlay door-frame at the same position.
  Right (door-side-flip)     5 -> 1  1 -> 5  Use the position of door-side-flip.
  Left (door-side, mirrored) 5 -> 1  1 -> 5  Mirror the frames at the position of door-side.
  <name>-glow         light glow for day scenes; <name>-glow-night for night scenes

LIGHTS
- Draw each glow immediately below its own light source, above everything drawn earlier.
  Use normal alpha blending. Night examples already show the lit sprites and halos.
- In Tiled, lights/lights.tsx holds the light tiles. Moonlight lies behind Furniture.
  Halos are movable light objects directly before their source on Furniture.
- In the night palette, lit parts (lamp shades, screens, fire) keep their day colors so they look bright.

OPTIONAL SHADOWS
- Use floor-shadow-angled-right to shade the right edge of the floor.
  The corner tile connects it to the back wall shadow on Floor shadows.
- Place a shadow-<width>x<height>.png below the base of a freestanding item.
  The PNGs are in sprites/ and the object atlas, in both day and night.
- In Tiled, add a tile object from tilesets/shadows.tsx to the Shadows layer,
  below Furniture. Move individual shadows or hide either shadow layer.

ANIMATIONS
- Timing is in manifest.json: "delay" is in milliseconds (one number for every frame, or a list with one value
  per frame) and "loop" says whether it repeats.
- Frame 1 is identical to the static sprite, so you can swap the static sprite and the animation at any time.

EDITING ROOMS IN TILED
- Open a .tmx file from examples/ in Tiled. This folder contains
  saved rooms in day and night, in all three palettes.
- Paint floors and walls on their tile layers. Select the Furniture object layer
  to move existing furniture or insert a new tile object from furniture.tsx.
- Each palette and mode includes external .tsx tilesets. Keep the folder structure
  intact so the maps and tilesets can find their PNG images.

AUTOMAPPING L-SHAPED AND IRREGULAR ROOMS
- Open the L-shaped room TMX for your palette and time of day. Show the Plan layer and paint with the Plan tileset.
- Erase for empty space. Leave three consecutive floor cells below a wall to draw its face and place side doors on Furniture.
- Press Ctrl+M (Map > AutoMap) to rebuild Floor, Floor shadows, Walls and Wall caps. Hide Plan to see the room.
- Save copies in examples/ and add a prefix to the original filename so rules.txt still selects the right style.

USING IT IN AN ENGINE
- tilesets/*.json are Tiled tileset files (Tiled 1.10 JSON). Open them in Tiled or load them with a Tiled importer.
- atlas/objects.json uses the TexturePacker JSON (Hash) format, read by Phaser, PixiJS and most engines.
  The coordinates are the same in every palette and mode: only the colors change.
- Individual sprites and frames are also included if you prefer to import files one by one.

LICENSE
- See LICENSE.txt. In short: use it in personal and commercial projects; do not resell or redistribute the assets.

CHANGELOG
- 1.1.0: first release.
