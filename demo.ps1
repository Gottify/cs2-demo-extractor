$src    = "$env:USERPROFILE\Downloads"
$dest   = "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\replays"
$winrar = "C:\Program Files\WinRAR\WinRAR.exe"
$tmp    = "$env:TEMP\demo_tmp"

# visi .dem.zst, nuo seniausio iki naujausio
$files = Get-ChildItem $src -Filter *.dem.zst | Sort-Object LastWriteTime
if (-not $files) { Write-Host "Nerasta .dem.zst Downloads aplanke"; pause; exit }

New-Item -ItemType Directory -Force $dest | Out-Null

# istrina senus demo is CS2 aplanko
Get-ChildItem $dest -Filter "demo*.dem" | Remove-Item -Force

$i = 1
foreach ($f in $files) {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null

    Start-Process $winrar -ArgumentList "x","-y","`"$($f.FullName)`"","`"$tmp\`"" -Wait

    $dem = Get-ChildItem $tmp -Filter *.dem | Select-Object -First 1
    if ($dem) {
        Move-Item $dem.FullName "$dest\demo$i.dem" -Force
        Remove-Item $f.FullName -Force   # istrina is Downloads
        Write-Host "demo$i paruostas"
        $i++
    } else {
        Write-Host "Klaida su: $($f.Name)"
    }
}

Write-Host ""
Write-Host "CS2 konsoleje: playdemo replays/demo1  (arba demo2, demo3...)"