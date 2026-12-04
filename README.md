# Tetris GB — Version 2

An unofficial native Z80 recreation of Game Boy Tetris for the **ZX Spectrum 128K**, featuring coloured pieces, AY music and sound effects, redefinable keyboard controls, eleven selectable appearances and Kempston joystick support.

**Developed with assistance from OpenAI's ChatGPT**, including code generation, graphics conversion, AY audio adaptation, debugging, testing and documentation. Project direction and feedback were provided by MmmPT.

![Tetris GB loading screen](media/loading.png)

## Game page

### [Play Tetris GB in your browser ↗](https://mmmpt.github.io/tetris-gb-zx-spectrum/)

Play online with keyboard or touch controls, watch the gameplay video, or download the game from the dedicated page.

## What is new in Version 2

The default **Classic Colour** appearance remains available. The game now includes eleven looks: Classic Colour; Green, Pocket, Yellow, Cyan, Magenta, Bright White and Red; and Manic Miner, Jet Set Willy and Sabre Wulf themes. Every look uses native Spectrum bitmaps and 8x8 colour attributes. The themed margins use original game graphic patterns, rearranged around the Tetris board. The HUD has aligned score, level, lines and next-piece panels, with a centred preview of every tetromino.

The supplied native `assets/loading_custom.scr` is embedded byte for byte as the tape loading screen. It remains visible, silently, until a fresh key or Kempston fire press is released. That confirmation opens the menu without starting a game. The menu shows each value and its shortcut together, and has no development-credit footer. Original third-party graphics remain attributable to their rights holders: Bug-Byte (Manic Miner), Software Projects (Jet Set Willy), and Ultimate Play The Game (Sabre Wulf). Source references and the loading-screen checksum are recorded in `assets/appearance_manifest.json`.

**Version 1 is preserved:** its [original release and download counters](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/tag/downloads-2026-10-31) remain available, with byte-identical copies in [`versions/v1/`](versions/v1/). Version 2 is a separate release; the browser game runs Version 2.

## Download and play

- [Tetris_GB_v2.tap](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/download/v2.0.0/Tetris_GB_v2.tap): tape image with a dedicated loading screen.
- [Tetris_GB_v2.z80](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/download/v2.0.0/Tetris_GB_v2.z80): snapshot for immediate play.
- [Gameplay video with AY sound](media/Tetris_GB_gameplay.mp4).

Select a **Spectrum 128K** machine in your emulator. Select Kempston if using a joystick. On a 128K Spectrum, the tape can be loaded from 48 BASIC using `LOAD ""`; AY audio remains available. This game requires 128K hardware.

[Download Version 2](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/tag/v2.0.0) · [Download Version 1](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/tag/downloads-2026-10-31)

## Controls

| Key | Action |
| --- | --- |
| Q (default) | Rotate |
| A (default) | Soft drop |
| O / P (default) | Move left / right |
| Enter | Start, pause/resume, confirm results |
| H | Pause/resume during gameplay |
| Y | Return to the menu during gameplay or pause |
| M | Toggle music; sound effects remain active |
| N | Show/hide the next piece |
| 1 | Return to the menu, retaining session records |

Release the drop key between pieces to re-enable manual dropping for the next piece.

Kempston is enabled by default alongside the keyboard. Left/right move, down drops and fire rotates. Fire also starts from the menu and confirms results. During name entry, up/down select a letter and left/right move the cursor. Press K in the menu to toggle Kempston; J indicates that it is enabled.

## Menu and game modes

| Key | Setting |
| --- | --- |
| O / P | Starting level 0–9 |
| B | A-Type / B-Type |
| H | B-Type starting height 0–5 |
| T | Music A, B or C |
| L | Toggle heart difficulty |
| R | Show records for the selected difficulty |
| D | Redefine left, right, drop and rotate keys |
| V | Open the appearance selector (Q/A or Kempston up/down, Enter/fire to confirm) |

Redefinition accepts four different keys, in the order shown. Enter cancels without changing the existing mapping. Caps Shift, Symbol Shift, Enter, M, N, H, Y and 1 retain their system functions and cannot be assigned. Space is supported. Gameplay and name entry use the selected bindings; menu navigation retains QAOP. Appearance and key choices persist between games for the current session, and reset when the snapshot or machine is restarted.

**A-Type** is continuous play: score points and clear lines as the level increases.

**B-Type** is a single challenge to clear **25 lines**, at the selected starting speed and pile height. Completing it leads to the results screen; it does not automatically advance to another level.

**Heart difficulty** increases falling speed by ten levels, capped at level 20. The heart is a difficulty modifier, not an extra life. It is indicated by H next to the level in this adaptation.

After approximately 15 seconds in the menu, a built-in automatic demonstration starts. QAOP or Enter cancels it.

## Scores and endings

B-Type results show singles, doubles, triples, tetrises, soft-drop points, subtotals and the total. Enter advances through results, endings and records. For a new record, Q/A select letters, O/P move the cursor and Enter confirms.

There are three six-letter entries per difficulty group, with separate normal and heart tables: 140 groups across A-Type levels and B-Type level/height combinations. Records are held in RAM for the current session. Reloading the initial snapshot or restarting the machine clears them.

Adapted endings include A-Type rockets by score, B-Type dancers at level 9 and the Buran sequence at level 9/height 5.

## What this project is based on

The reference is [kaspermeerts/tetris](https://github.com/kaspermeerts/tetris), a disassembly of **Tetris (JUE) v1.1** for Game Boy. Reference ROM SHA-1: `74591cc9501af93873f9a5d3eb12da12c0723bbc`.

This project implements a native Spectrum engine informed by that disassembly and adapts original graphical and musical data to Spectrum hardware. The engine, rendering, input and AY playback are specific to the Spectrum. The reference source used by the asset tools is retained under `reference/tetris-master/`.

Original graphics, musical compositions and other third-party material remain attributable to their respective rights holders. This is an unofficial fan project, unaffiliated with the original developers, publishers or rights holders. No blanket licence for third-party assets is asserted by this repository.

## Adaptations and limitations

- Coloured 8×8 pieces and monochrome patterned scenery adapt the original four-shade graphics.
- Four Game Boy audio channels are adapted to the AY's three channels and noise generator. Timbres, envelopes, sweeps and mixing differ.
- Menus, random generation, name entry, result presentation, attract play and ending choreography are adaptations.
- The original top-row duplication bug during line compaction is not reproduced.
- Frame-by-frame equivalence with an executing Game Boy ROM has not been certified.
- One player only. Tested in emulation; physical Spectrum hardware has not yet been tested.

## Build

Python 3 is required. Install the dependencies in `requirements.txt`:

```sh
python -m pip install -r requirements.txt
python src/assets.py
python src/build.py
```

The project includes a two-pass assembler wrapper using SkoolKit. No separate Z80 assembler is needed. The build generates the `.bin`, `.tap` and `.z80` files in `dist/` and embeds the supplied native 6912-byte loading screen unchanged. The reviewed menu/HUD SCR assets are reapplied by `src/custom_assets.py` after reference-asset regeneration.

## Validation

```sh
python src/validate.py
python src/validate_v3.py
python src/validate_kempston.py
python src/validate_colours.py
python src/validate_preview.py
python src/validate_loading.py
python src/validate_clear_animation.py
python src/validate_settings.py
python src/validate_shortcuts.py
```

Checks cover collision fixtures, one-to-four-line clears, scoring, compaction, levels, controls, AY playback, records, endings and a complete B-Type game. Dedicated rendering checks cover all 28 piece orientations, all seven next-piece previews in A/B modes, colour restoration, shadow-screen compaction and tape loading. Included JSON files retain results from the validated build. Settings checks cover atomic key redefinition, duplicate-key rejection, all eleven appearances in both game types, all seven preview shapes, and monochrome line clearing.

To record 40 seconds of emulator gameplay with audio derived from actual AY register writes, install FFmpeg and run:

```sh
python src/record_demo.py
```

The included 43-second video presents the loading image for three seconds, then shows the menu and 40 seconds of actual emulation. Between gameplay seconds 24 and 30, music is muted to make sound effects easier to hear. The opening is a still presentation of the loading screen, not a recording of the complete tape-loading process.

## Development notes

Version 2 release assets are named `Tetris_GB_v2.*`; `dist/Tetris_GB.*` contains the current build used by browser play. Development included corrections to line clearing, next-piece positioning, coloured piece attributes and loading-screen lettering.

## Download statistics

[Download statistics](https://github.com/MmmPT/tetris-gb-zx-spectrum/releases/tag/downloads-2026-10-31) are recorded by GitHub for the release assets from **31 October 2026**. The game page shows the total across both versions and the separate totals for Version 1 and Version 2. This counts file downloads, not unique players; earlier direct downloads, repository clones and browser play are not included.

Release assets are retained to preserve their counters. For a future game update, publish a new release or use new asset filenames rather than replacing an existing asset, then update the download links.
