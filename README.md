# cs2-demo-extractor

Turns downloaded CS2 demos into ready-to-play replays with one double-click. No manual extracting, moving or renaming.

![demo](demo.gif)

## What it does

Each run:

- Finds demo files and archives in your Downloads folder (.dem, .dem.zst, .bz2, .gz, .zip, .rar)
- Extracts them and moves them into the CS2 replays folder
- Names them demo1, demo2, ... and adds the map name when it can be found (for example demo1_de_inferno)
- Asks whether to delete old demo*.dem files in the replays folder (see Settings to change the default or turn the question off)
- Sends old demos and processed archives to the Recycle Bin, not deleted forever
- Lets you pick a demo by number and starts CS2 with it
- Prints handy console commands

Works with demos from any source (FACEIT, Premier, Competitive, Wingman and so on).

## Requirements

- Windows
- Counter-Strike 2 installed through Steam
- WinRAR is optional. Without it, .zip and .gz files open with built-in Windows tools, and .zst files (FACEIT) use the small official zstd tool, which the script offers to download once (about 2 MB).

Steam, CS2, WinRAR and your Downloads folder are found automatically, including CS2 installed on another drive.

## How to use

1. Click Code > Download ZIP on this page and extract it.
2. Download your demo as usual (it goes to your Downloads folder).
3. Double-click demo.bat.
4. Type the number of the demo you want to play.

Important: demo.bat and demo.ps1 must stay in the same folder.

Windows may show an "Unknown Publisher" warning the first time. This is normal for any script you download. The code is short and open, so you can read it before running.

## Auto-launch and -insecure

When CS2 is not running, the script starts it with the demo using the -insecure launch option. Without it, CS2 ignores the demo command on startup.

-insecure starts the game without a VAC connection. Before playing on VAC-secured servers (FACEIT, matchmaking), close CS2 and start it normally.

If CS2 is already running, the script just prints the command to type in the console: playdemo replays/<name>

## Settings

Open demo.ps1 in Notepad. The settings are at the top:

- $steam and $winrar: optional. Leave them empty for auto-detect, or set a path (for example "D:\Steam").
- $DeleteOld: default answer for deleting old demos ($true or $false)
- $AskAboutOld: $true asks every run, $false never asks and just uses $DeleteOld
- $AddMapName: adds the map name to the file name
- $UseRecycleBin: $true sends deleted files to the Recycle Bin, $false deletes them permanently. Very large files may not fit in the Recycle Bin and can be deleted permanently by Windows.
- $UseWinRar: $true uses WinRAR when it is installed. Set $false to never use it.

## Handy console commands

Type these in the CS2 console while watching a demo:

- demoui: open the playback controls
- demo_pause / demo_resume
- demo_timescale 0.5: slow motion (1 = normal speed)
- demo_gototick <number>: jump to a specific tick
- spec_next / spec_prev: switch to the next / previous player

## Voice in demos (experimental)

If the demo has voice recorded, the script creates a helper config. In the console type:

- exec demo_voice
- vall: hear everyone
- voff: voice off
- v1 ... v10: hear one player (v1 = player on key 1 ... v9 = key 9, v10 = key 0 while spectating)

Tested on one player so far, so the slot mapping may be different for other players.

## License

MIT
