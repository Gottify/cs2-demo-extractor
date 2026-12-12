# cs2-faceit-demo-extractor

Auto-extracts FACEIT .dem.zst demos into the CS2 replays folder.

## What it does
When you run it, it scans your Downloads folder for .dem.zst files, extracts them with WinRAR, puts them in the CS2 replays folder and names them demo1, demo2, etc.

Each run:
- deletes old demo*.dem files from the CS2 replays folder
- deletes the processed .dem.zst files from your Downloads folder

It does not touch anything else.

## Requirements
- Windows
- WinRAR
- CS2 installed through Steam

## How to use
1. Download demo.bat and demo.ps1 and put them in the same folder
2. Download your FACEIT demos (.dem.zst)
3. Double-click demo.bat
4. In the CS2 console type: playdemo replays/demo1

## Settings
If your Steam or WinRAR is installed somewhere else, edit the paths at the top of demo.ps1 ($dest and $winrar).

demo.bat only runs demo.ps1, you can open both files in Notepad and check the code.
