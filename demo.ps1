$src    = "$env:USERPROFILE\Downloads"
$dest   = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\replays"
$winrar = "C:\Program Files\WinRAR\WinRAR.exe"
$tmp    = "$env:TEMP\demo_tmp"

# all .dem.zst files, from oldest to newest
$files = Get-ChildItem $src -Filter *.dem.zst | Sort-Object LastWriteTime
if (-not $files) { Write-Host "No .dem.zst files found in Downloads folder"; pause; exit }

New-Item -ItemType Directory -Force $dest | Out-Null

# deletes old demos from the CS2 replays folder
Get-ChildItem $dest -Filter "demo*.dem" | Remove-Item -Force

$i = 1
foreach ($f in $files) {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null

    Start-Process $winrar -ArgumentList "x","-y","`"$($f.FullName)`"","`"$tmp\`"" -Wait

    $dem = Get-ChildItem $tmp -Filter *.dem | Select-Object -First 1
    if ($dem) {
        Move-Item $dem.FullName "$dest\demo$i.dem" -Force
        Remove-Item $f.FullName -Force   # deletes the .dem.zst from Downloads
        Write-Host "demo$i is ready"
        $i++
    } else {
        Write-Host "Error with: $($f.Name)"
    }
}

Write-Host ""
Write-Host "In the CS2 console type: playdemo replays/demo1  (or demo2, demo3...)"
