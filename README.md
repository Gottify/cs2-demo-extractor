# cs2-demo-extractor

Auto-extracts CS2 demos (.dem, .dem.zst, .dem.bz2, .zip, .rar...) into the CS2 replays folder. Works with demos from FACEIT and other sources, any game mode.

## What it does
When you run it, it scans your Downloads folder for demo files and archives, extracts them with WinRAR, puts them in the CS2 replays folder and names them demo1, demo2, etc.

Each run:
- deletes old demo*.dem files from the CS2 replays folder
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
5. In the CS2 console type: playdemo replays/demo1

Important: demo.bat and demo.ps1 must always stay in the same folder, otherwise it will not work.

Note: Windows may show an "Unknown Publisher" warning because the file is not digitally signed. This is normal for any .bat file downloaded from the internet. You can open demo.bat and demo.ps1 in Notepad to check the code before running.

## Settings
If your Steam or WinRAR is installed somewhere else, edit the paths at the top of demo.ps1 ($dest and $winrar).
