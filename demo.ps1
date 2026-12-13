# ---- settings ----
$steam      = "C:\Program Files (x86)\Steam"
$winrar     = "C:\Program Files\WinRAR\WinRAR.exe"
$DeleteOld   = $true    # default answer: $true = delete old demos, $false = keep them
$AskAboutOld = $true    # $true = ask every run, $false = never ask and just use $DeleteOld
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
        $known = '(de_(mirage|inferno|dust2|nuke|overpass|ancient|anubis|vertigo|train|cache|grail|jura|brewery|lake|palais|edin|stronghold|sanctum|basalt|whistle|mills|thera)|cs_(office|italy|agency))'
        $m = [regex]::Match($text, $known)
        if (-not $m.Success) { $m = [regex]::Match($text, '(de|cs|ar)_[a-z0-9_]+') }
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

# asks whether to delete old demos (only if there are any)
$old = @(Get-ChildItem $dest -Filter "demo*.dem" -ErrorAction SilentlyContinue)
if ($AskAboutOld -and $old.Count -gt 0) {
    $def = if ($DeleteOld) { "Y" } else { "N" }
    $ans = Read-Host "Delete $($old.Count) old demo(s) from the replays folder? (Y/N, Enter = $def)"
    if ($ans -match '^[yY]') { $DeleteOld = $true }
    elseif ($ans -match '^[nN]') { $DeleteOld = $false }
}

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
        # -insecure starts CS2 without a VAC connection so +playdemo is accepted
        Start-Process "$steam\steam.exe" -ArgumentList "-applaunch 730 -insecure +playdemo replays/$name"
    }
} else {
    Write-Host "In the CS2 console type: playdemo replays/<name from the list>"
}

# creates helper aliases for listening to voice per player slot
$voiceCfg = "$steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg\demo_voice.cfg"
$lines = @(
    'alias vall "tv_listen_voice_indices -1; echo Listening to everyone"',
    'alias voff "tv_listen_voice_indices 0; echo Voice off"'
)
for ($s = 0; $s -lt 10; $s++) {
    $n = $s + 1
    $val = [math]::Pow(2, $s)
        $key = $n % 10
    $lines += "alias v$n `"tv_listen_voice_indices $val; echo Listening to the player on key $key (v$n)`""
}
Set-Content $voiceCfg $lines

Write-Host ""
Write-Host "Useful demo commands (type in the CS2 console):"
Write-Host "  demoui                  - open the playback controls"
Write-Host "  demo_pause / demo_resume"
Write-Host "  demo_timescale 0.5      - slow motion (1 = normal speed)"
Write-Host "  demo_gototick <number>  - jump to a specific tick"
Write-Host "  spec_next / spec_prev   - switch to the next / previous player"
Write-Host ""
Write-Host "Voice (only works if the demo has voice recorded):"
Write-Host "  exec demo_voice         - load the voice helper commands, then:"
Write-Host "  vall = hear everyone, voff = voice off, v1..v10 = hear one player"
Write-Host "  (v1 = player on key 1 ... v9 = key 9, v10 = key 0 when spectating)"
pause
