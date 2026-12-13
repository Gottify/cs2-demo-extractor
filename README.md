# cs2-demo-extractor

Auto-extracts CS2 demos (.dem, .dem.zst, .dem.bz2, .zip, .rar...) into the CS2 replays folder and can launch them for you. Works with demos from FACEIT and other sources, any game mode.

## What it does
When you run it, it scans your Downloads folder for demo files and archives, extracts them with WinRAR, puts them in the CS2 replays folder and names them demo1, demo2, etc. If the map name can be found inside the demo, it is added to the name (for example demo1_de_mirage).

At the end it shows a numbered list. Type a number and it launches CS2 with that demo, or press Enter to skip.

Each run:
- deletes old demo*.dem files from the CS2 replays folder (can be turned off, see Settings)
- moves plain .dem files out of your Downloads folder
- deletes archives (.zst, .bz2, .zip, .rar...) from Downloads after a demo was successfully extracted from them

Archives that do not contain a demo are left untouched. It does not touch anything else.

## Requirements
- Windows
- WinRAR
- CS2 installed through Steam
- Demos must be downloaded to your Downloads folder

## How to use
1. Click the green "Code" button, then "Download ZIP"
2. Extract the ZIP (don't run files from inside the ZIP) to any folder
3. Download your demos (for example FACEIT .dem.zst files)
4. Double-click demo.bat
5. Type the number of the demo you want to watch, or press Enter to skip and type playdemo replays/<name> in the CS2 console yourself

Important: demo.bat and demo.ps1 must always stay in the same folder, otherwise it will not work.

Note: Windows may show an "Unknown Publisher" warning because the file is not digitally signed. This is normal for any .bat file downloaded from the internet. You can open demo.bat and demo.ps1 in Notepad to check the code before running.

## Auto-launch and -insecure
When CS2 is closed, the script starts it for you with the demo already loaded. It uses -insecure mode (no VAC connection) so the demo can start right away. Close CS2 and start it normally from Steam when you want to play on official servers or FACEIT.

If CS2 is already running, the script shows the command to type in the console instead.

## Settings
Open demo.ps1 in Notepad. The settings are at the top:
- $steam: your Steam folder, if it is installed somewhere else
- $winrar: path to WinRAR.exe, if it is installed somewhere else
- $DeleteOld: $true deletes old demos on every run, $false keeps them and continues numbering (demo4, demo5...)
- $AddMapName: $true adds the map name to the file name when it can be found

## Handy console commands
The script prints these after every run:
- demoui: open the playback controls
- demo_pause / demo_resume
- demo_timescale 0.5: slow motion (1 = normal speed)
- demo_gototick <number>: jump to a specific tick
- spec_next / spec_prev: switch to the next / previous player

## Voice in demos (experimental)
If your demo has voice recorded, the script creates a small helper file. In the CS2 console type exec demo_voice, then:
- vall: hear everyone
- voff: turn voice off
- v1 ... v10: hear only one player

The numbers follow the keys you use to spectate players: v1 = key 1, v2 = key 2, ... v9 = key 9, v10 = key 0. This was tested on one player (v10 = key 0), so other slots may not match exactly in every demo. Many demos (for example server demos) may not contain voice at all.

Slot numbers do not always match the scoreboard order, so you may need to try a few to find who is talking. Many demos (for example server demos) may not contain voice at all.

## License
MIT
