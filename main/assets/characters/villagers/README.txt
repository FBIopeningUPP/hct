================================================================
 VILLAGERS & PORTRAITS - 16x16 top-down asset pack (v1.0)
 Pack 7 of a free pixel-art series
================================================================

32 new townsfolk for cozy games and RPGs - each with a 16x32 walk
sheet, daily-life actions AND 48x48 dialogue portraits with 8
expressions, blink and talk frames - plus dialogue boxes, emotes,
friendship hearts, gifts, birthdays, quest board and mail UI.

3,200+ unique sprites & animation frames (3,230 counted - see
HONEST COUNT at the bottom).

Same grid, style and palette as packs 1-6 (16x16 tiles, 16x32
characters, 1px dark outline, light from the top-left).
Only the dialogue portraits are bigger: 48x48.

----------------------------------------------------------------
FOLDERS
----------------------------------------------------------------
01_Villagers/<name>/        walk + idle sheet (16x32), _strips/ per direction,
                            outfit_variants/ (casual + sleepwear for 6 villagers)
02_Villager_Actions/<name>/ talk, wave, laugh + 2 job actions per villager
03_Portraits/<name>/        48x48 portraits: 8 expressions, blink, talk,
                            single/ = one PNG per expression,
                            outfit_variants/ for the 6 variant villagers
                            ALL_portraits_sheet_... = every character on one sheet
04_Portrait_Frames/         4 frame styles (56x56, with and without background),
                            4 name plates (64x14), 8 portrait backgrounds (48x48)
05_Emotes/                  24 new emote bubbles (16x16) + animated/ (4f)
06_Dialogue_UI/             3 styles (wood, parchment, night): dialogue boxes,
                            portrait slot, name tab, 9-slice text box, choice
                            buttons (4 states), choice window, next arrow;
                            typing indicator, choice cursor, speech bubbles
07_Relationship_UI/         hearts, 10-heart meter, friendship bar, level badges,
                            gifts + gift reaction popups, birthday & calendar icons,
                            profile card, quest board + notes + request window,
                            mail (envelopes + letter window), town directory page
08_Props/                   31 props the scenes need (easel, ice cream cart,
                            barber chair, bus shelter, post counter, cafe table...)
Example_Scenes/             10 scenes (320x176) + 4x PNGs + 2x GIFs,
                            5 dialogue mockups (scene + dialogue box + portrait)
Previews/                   content overview pages (1280x720) + animated GIFs
Palette/                    58 colours (.png / .gpl / .hex)

----------------------------------------------------------------
THE CAST (32 new villagers)
----------------------------------------------------------------
doctor, nurse, teacher, librarian kid, postman, bakers apprentice, florist, barber, painter, guitar teen, retired sailor, gardener granny, jogger, bookish teen, twin girl, twin boy, toddler, mayors assistant, inventor, barista, mechanic, ranger, town elder, ice cream vendor, street sweeper, photographer, potter, cat lady, wheelchair user, grandpa, grandma, street magician

Portraits also included for the 2 player characters of pack 1
("player" and "player_girl") = 34 portrait sets in total.

Diversity: 4 skin tones, kids (shorter sprites), a toddler (small
sprite), teens, adults, seniors, twins, an older couple, and a
wheelchair user with her own rolling animation.

----------------------------------------------------------------
LAYOUTS
----------------------------------------------------------------
WALK / IDLE SHEET  (<name>_walk_idle_sheet.png, 96x128, cells 16x32)
  rows:    down, up, right, left
  columns: walk 1-4, idle 1-2
  (walk frames 1 and 3 are the same contact pose - standard 4-frame
  cycle, as in packs 1-6)
WHEELCHAIR USER    wheelchair_user_roll_idle_sheet_32x32.png (192x128,
  cells 32x32): rows down, up, right, left; columns roll 1-4, idle 1-2.
  wheelchair_user_wave_in_chair_4dir_4f.png = waving while seated.
TOWN ELDER         walks with a cane (cane drawn into the walk sheet).

ACTION SHEETS      <name>_<action>_4dir_<N>f.png
  rows: down, up, right, left ; columns: frames (loop left to right)
  frame size = sheet width / N (16x32, or 32x32 for tool actions).
  3dir = down, right, left only (counter idle).
  Sit/read/write/drink frames are drawn for a 16x16 chair tile: place
  the frame so its lower 16px sit on the chair.
  Per villager: talk, wave, laugh +
  - doctor             write, carry medkit
  - nurse              carry medkit, drink
  - teacher            read, write
  - librarian kid      read, carry books
  - postman            deliver letter, carry parcel
  - bakers apprentice  carry bread, sweep
  - florist            carry flowers, water
  - barber             snip, sweep
  - painter            paint, sit
  - guitar teen        play guitar, sit
  - retired sailor     sit, fish cast
  - gardener granny    plant seeds, water
  - jogger             jog, drink
  - bookish teen       read, sit
  - twin girl          cheer, dance
  - twin boy           cheer, clap
  - toddler            clap, dance
  - mayors assistant   write, carry papers
  - inventor           hammer, carry toolbox
  - barista            pour coffee, drink
  - mechanic           hammer, carry toolbox
  - ranger             binoculars, sit
  - town elder         sit, read
  - ice cream vendor   serve ice cream, counter idle
  - street sweeper     sweep, drink
  - photographer       take photo, sit
  - potter             knead clay, sit
  - cat lady           pet, carry cat
  - grandpa            sit, read
  - grandma            sit, drink
  - street magician    magic trick, cheer

PORTRAITS (48x48, transparent background, 3/4 view facing right)
  <name>_portrait_8expr_48x48.png  (384x48) columns:
     0 neutral   1 happy   2 laughing   3 sad
     4 angry     5 surprised   6 shy/blushing   7 thinking
  <name>_portrait_blink_2f.png  neutral, eyes closed
  <name>_portrait_talk_3f.png   neutral (mouth closed), mouth open,
                                mouth wide  -> loop 0,1,2,1 while text types
  ALL_portraits_sheet_rows_characters_cols_8expr_blink_talk1_talk2.png
     one row per character in this order:
     player, player_girl, doctor, nurse, teacher, librarian_kid, postman, bakers_apprentice, florist, barber, painter, guitar_teen, retired_sailor, gardener_granny, jogger, bookish_teen, toddler, twin_girl, twin_boy, mayors_assistant, inventor, barista, mechanic, ranger, town_elder, ice_cream_vendor, street_sweeper, photographer, potter, cat_lady, wheelchair_user, grandpa, grandma, street_magician
     columns: 8 expressions, blink, talk 1, talk 2

  Face the text: portraits look to the RIGHT. For a portrait on the right
  side of the box, flip it horizontally (everything is symmetric
  except the 3/4 view).

PORTRAIT FRAMES  56x56 = 4px border around a 48x48 portrait.
  Place the portrait at (4,4). "with_bg" has a coloured backdrop,
  "transparent" lets you put your own backdrop (backgrounds/) behind.

DIALOGUE BOX     256x64. Portrait slot (52x52) at (6,6); draw the 48x48
  portrait at (8,8). "portrait_right": slot at (198,6), portrait at
  (200,8). Text area starts at x=66 (left) / x=12 (right / none).
  Name tab (60x13) sits on the top edge, x=56 for the left layout.
  textbox_9slice_*: 24x24, 8px corners, stretch the middle.
CHOICE BUTTONS   112x16: normal, hover (with red pointer), pressed, disabled.
NEXT ARROW / CHOICE CURSOR: 3 frames, play ping-pong (0,1,2,1).
HEART METER      heart_meter_10_hearts_levels_0-20_half_steps.png:
  21 rows of 115x14 - row n = n half-hearts (row 20 = maxed, gold).
FRIENDSHIP BAR   5 rows: 0%, 25%, 50%, 75%, 100%.
LEVEL BADGES     0 stranger, 1 acquaintance, 2 friend, 3 good friend,
                 4 best friend, 5 sweetheart.
GIFT POPUPS      loved / liked / neutral / disliked / hated (128x48),
                 gift icon slot 24x24 at (8,12).
EMOTES           16x16, anchor = bubble tail bottom-left. animated/ 4f:
                 pop-in, icon appears, icon moves, icon moves.

----------------------------------------------------------------
USING PORTRAITS IN A DIALOGUE SYSTEM
----------------------------------------------------------------
- Give every line of dialogue a speaker + an expression index
  (0-7 as listed above). Show column [expression] of the speaker's
  8expr sheet in the portrait slot.
- While the text types, swap the neutral frame with the talk strip
  (0,1,2,1 at ~8 fps). When the text is finished, go back to the
  expression frame.
- Blink every 3-5 seconds (blink frame for ~120 ms) on neutral.
- Emotes over the 16x32 sprites (y = sprite top - 14) are a nice
  match for the same moment in the portrait (e.g. "laugh" emote +
  laughing portrait).

UNITY
- Import PNGs: Texture Type Sprite (2D and UI), Filter Mode Point,
  Compression None, Pixels Per Unit 16. Sprite Mode Multiple ->
  Slice > Grid By Cell Size (16x32, 32x32 or 48x48).
- Portraits: use an Image in a Canvas with "Preserve Aspect" and an
  integer canvas scale (Pixel Perfect Camera) so 48x48 stays sharp.
- Store the 8 expression sprites in an array per character
  (ScriptableObject) and index it by the expression enum.
GODOT 4
- Project Settings > Rendering > Textures > Default Texture Filter =
  Nearest. Use AtlasTexture regions (48x48) or a SpriteFrames
  resource per character ("talk" animation from the talk strip).
TILED
- Props and scenes use a 16x16 grid; characters are 16x32 objects.
GAMEMAKER
- Import strips with "Import Strip Image" (frame count from the
  file name, e.g. _4f). Disable texture interpolation.

----------------------------------------------------------------
HONEST COUNT
----------------------------------------------------------------
3,230 unique sprites & frames ("3,200+"), counted with an md5 check
across the WHOLE pack: a frame that appears twice is counted once,
empty cells are not counted, the walk sheet's repeated contact pose
is counted once, and the combined overview sheets are not counted.

  villagers (walk/idle)        517
  villager actions             1715
  portraits                    374
  outfit variants              324   (6 villagers x casual/sleepwear: sprites + portraits)
  portrait frames/bgs/plates   20
  emotes                       84
  dialogue UI                  52
  relationship UI              105
  props                        39

Included in the total, listed honestly:
- 650 frames are horizontal mirrors (the left-facing rows are
  the right-facing rows flipped).
- 28 frames are recolors (gift box colours, choice buttons /
  arrows / name plates / frames in other colour styles, pink/blue/gold
  hearts): choice_button_night_disabled_112x16.png, choice_button_night_hover_112x16.png, choice_button_night_normal_112x16.png, choice_button_night_pressed_112x16.png, choice_button_parchment_disabled_112x16.png, choice_button_parchment_hover_112x16.png, choice_button_parchment_normal_112x16.png, choice_button_parchment_pressed_112x16.png, frame_dark_56x56_transparent.png, frame_dark_56x56_with_bg.png, frame_parchment_56x56_transparent.png, frame_parchment_56x56_with_bg.png ...
- The 12 outfit variants keep each villager's face and hair and
  change clothes (several are mostly colour changes + stripes / nightcap).
NOT counted (but included in the files):
- 530 "breathing dip" frames: where an action loop returned to
  an earlier pose (often in the back view, where the hands are hidden),
  that frame got a 1px breathing dip so no loop frame is a duplicate.
  They help the animation but are near-duplicates, so they are not
  part of the headline number.
- directory head icons (16x16 crops of the sprites), overview sheets,
  example scenes, mockups and GIFs.

Scenes use backgrounds and furniture from packs 1-6 (rooms, ground,
houses, trees) to show how the packs pair together - those are not
part of this pack's count.

Made with AI assistance - programmatically generated pixel art,
reviewed and curated.
