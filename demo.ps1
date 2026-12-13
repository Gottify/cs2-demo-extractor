$src    = "$env:USERPROFILE\Downloads"
$dest   = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\replays"
$winrar = "C:\Program Files\WinRAR\WinRAR.exe"
$tmp    = "$env:TEMP\demo_tmp"

# demo files and archives in Downloads, from oldest to newest
$files = Get-ChildItem $src -File | Where-Object {
    $_.Name -match '\.dem(\.(zst|bz2|gz|zip|rar))?$' -or
    ($_.Extension -in '.zip','.rar' -and $_.Name -match 'dem|replay')
} | Sort-Object LastWriteTime

if (-not $files) { Write-Host "No demo files found in Downloads folder"; pause; exit }

New-Item -ItemType Directory -Force $dest | Out-Null

# deletes old demos from the CS2 replays folder
Get-ChildItem $dest -Filter "demo*.dem" | Remove-Item -Force

$i = 1
foreach ($f in $files) {

    # plain .dem file: just move it
    if ($f.Extension -eq ".dem") {
        Move-Item $f.FullName "$dest\demo$i.dem" -Force
        Write-Host "demo$i is ready"
        $i++
        continue
    }

    # archive: extract to a temp folder first
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null

    Start-Process $winrar -ArgumentList "x","-y","`"$($f.FullName)`"","`"$tmp\`"" -Wait

    $dems = Get-ChildItem $tmp -Filter *.dem -Recurse
    if ($dems) {
        foreach ($d in $dems) {
            Move-Item $d.FullName "$dest\demo$i.dem" -Force
            Write-Host "demo$i is ready"
            $i++
        }
        Remove-Item $f.FullName -Force   # deletes the archive from Downloads
    } else {
        Write-Host "No demo found inside: $($f.Name) (left untouched)"
    }
}

Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "In the CS2 console type: playdemo replays/demo1  (or demo2, demo3...)"
