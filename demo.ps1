# ---- settings ----
$steam      = "C:\Program Files (x86)\Steam"
$winrar     = "C:\Program Files\WinRAR\WinRAR.exe"
$DeleteOld  = $true    # $false = keep old demos and continue numbering
$AddMapName = $true    # adds map name to the file name if it can be found
# ------------------

$src  = "$env:USERPROFILE\Downloads"
$dest = "$steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\replays"
$tmp  = "$env:TEMP\demo_tmp"

# reads the first 4 KB of a demo and looks for a map name like de_mirage
function Get-MapName($file) {
    try {
        $fs = [System.IO.File]::OpenRead($file)
        $buf = New-Object byte[] 4096
        $read = $fs.Read($buf, 0, $buf.Length)
        $fs.Close()
        $text = [System.Text.Encoding]::ASCII.GetString($buf, 0, $read)
        $m = [regex]::Match($text, '(de|cs|ar)_[a-z0-9_]+')
        if ($m.Success) { return $m.Value }
    } catch {}
    return ""
}

# moves one .dem file into the replays folder with the next number
function Save-Demo($path) {
    $name = "demo$script:i"
    if ($AddMapName) {
        $map = Get-MapName $path
        if ($map) { $name = "${name}_$map" }
    }
    Move-Item $path "$dest\$name.dem" -Force
    Write-Host "$name is ready"
    $script:ready += $name
    $script:i++
}

# demo files and archives in Downloads, from oldest to newest
$files = Get-ChildItem $src -File | Where-Object {
    $_.Name -match '\.dem(\.(zst|bz2|gz|zip|rar))?$' -or
    ($_.Extension -in '.zip','.rar' -and $_.Name -match 'dem|replay')
} | Sort-Object LastWriteTime

if (-not $files) { Write-Host "No demo files found in Downloads folder"; pause; exit }

New-Item -ItemType Directory -Force $dest | Out-Null

$i = 1
$ready = @()
if ($DeleteOld) {
    Get-ChildItem $dest -Filter "demo*.dem" | Remove-Item -Force
} else {
    # continue numbering after the highest existing demo number
    foreach ($e in Get-ChildItem $dest -Filter "demo*.dem") {
        if ($e.BaseName -match '^demo(\d+)') {
            $n = [int]$Matches[1]
            if ($n -ge $i) { $i = $n + 1 }
        }
    }
}

foreach ($f in $files) {
    if ($f.Extension -eq ".dem") {
        Save-Demo $f.FullName
        continue
    }

    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null
    Start-Process $winrar -ArgumentList "x","-y","`"$($f.FullName)`"","`"$tmp\`"" -Wait

    $dems = Get-ChildItem $tmp -Filter *.dem -Recurse
    if ($dems) {
        foreach ($d in $dems) { Save-Demo $d.FullName }
        Remove-Item $f.FullName -Force
    } else {
        Write-Host "No demo found inside: $($f.Name) (left untouched)"
    }
}

Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

if ($ready.Count -eq 0) { pause; exit }

Write-Host ""
for ($k = 0; $k -lt $ready.Count; $k++) {
    Write-Host "$($k + 1) - $($ready[$k])"
}
Write-Host ""
$pick = Read-Host "Play which demo? (number, or just Enter to skip)"

if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $ready.Count) {
    $name = $ready[[int]$pick - 1]
    if (Get-Process cs2 -ErrorAction SilentlyContinue) {
        Write-Host "CS2 is already running. In the console type: playdemo replays/$name"
    } else {
        Start-Process "$steam\steam.exe" -ArgumentList "-applaunch 730 +playdemo replays/$name"
    }
} else {
    Write-Host "In the CS2 console type: playdemo replays/<name from the list>"
}
pause
