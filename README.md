# GTA VI Flashlight Mod — Trail Light v2

Trail Light adds a camera-aimed flashlight to **Grand Theft Auto VI (GTA 6) story mode**. Point the camera at a doorway, wall or trail and the light follows the surface at the center of the screen. Switch between two brightness levels and a head or right-hand glow.

**[Download Trail Light v2 (.zip)](https://github.com/nilanshpratapanand/gta-vi-flashlight/releases/latest/download/TrailLight-v2.zip)** · [Installation](#installation) · [Controls](#controls) · [Report an issue](https://github.com/nilanshpratapanand/gta-vi-flashlight/issues)

## Before and after

| Before · Flashlight off | After · Flashlight on |
| --- | --- |
| [![Dark porch and ivy-covered house at dusk in GTA VI with the flashlight off](screenshots/gta-vi-flashlight-off.png)](screenshots/gta-vi-flashlight-off.png) | [![Trail Light illuminates the porch railing, ivy and siding with a warm central beam](screenshots/gta-vi-flashlight-on.png)](screenshots/gta-vi-flashlight-on.png) |
| [![Roadside tree at night with only ambient farm lighting](screenshots/gta-vi-tree-off.png)](screenshots/gta-vi-tree-off.png) | [![Flashlight aimed upward revealing leaves and branches above the player](screenshots/gta-vi-tree-on.png)](screenshots/gta-vi-tree-on.png) |

Select any screenshot to see it at full size.

## Installation

Tested on Windows with GTA VI build 1.0.2.1, VODKA Continued and [VISE 1.1.0](https://github.com/letilav0/VISE/releases/tag/v1.1.0). Requires the VISE Luau plugin. Intended for offline single-player use.

1. Download the release ZIP above and extract it.
2. Close the game and find the runner folder containing `vise.ini`.
3. Copy `scripts/TrailLight.luau` into that folder’s `scripts` directory.
4. Start story mode, go on foot and press **T**.

## Controls

| Key | Action |
| --- | --- |
| **T** | Toggle the flashlight |
| **B** | Switch between normal and high power while lit |
| **Y** | Move the nearby glow between the head and right hand while lit |

The light starts off each session and pauses in vehicles. Moving the camera aims the main beam in either mount mode. The script adds lighting only, with no visible equipment or new animations.

## How the beam works

A camera ray finds the surface you are looking at. The script places a bright spot and a wider glow just in front of it. When the ray misses, the light falls back to fixed distances. Light can spill through thin walls. Try normal power if nearby surfaces look washed out.

## Troubleshooting and removal

If **T** does nothing, check `vise.log` for `Trail Light 2 ready` and confirm the script is directly inside `scripts`. To uninstall, close the game and remove only `scripts/TrailLight.luau`.

Unofficial fan project. The release contains the Luau script and installation guide. Game files and the VISE runtime are distributed separately by their respective owners.
