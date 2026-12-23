# v4/ хавтас -> tsonjin-v4.html : зураг, фонт, өгөгдлийг дотор нь багтаасан нэг файл.
# Ажиллуулах: pwsh -File tools/build-v4.ps1      Засварыг үргэлж v4/index.html дээр хийнэ.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../v4").Path
$t = [IO.File]::ReadAllText("$root/index.html")
$data = [IO.File]::ReadAllText("$root/data.js").Replace('</', '<\/')
$t = $t.Replace('<script src="data.js"></script>', "<script>$data</script>")
$mime = @{ '.webp' = 'image/webp'; '.jpg' = 'image/jpeg'; '.ttf' = 'font/ttf' }
function Get-Uri64($p) { 'data:' + $mime[[IO.Path]::GetExtension($p)] + ';base64,' + [Convert]::ToBase64String([IO.File]::ReadAllBytes("$root/$p")) }
# фонт: шууд CSS дотор
$t = [regex]::Replace($t, 'url\((fonts/[\w.-]+)\)', { param($m) 'url(' + (Get-Uri64 $m.Groups[1].Value) + ')' })
# зураг: нэг удаа хадгалаад, дэлгэц зурагдах бүрд замыг нь солино
$items = Get-ChildItem "$root/img", "$root/logo", "$root/home" -File | ForEach-Object { $r = $_.Directory.Name + '/' + $_.Name; '"' + $r + '":"' + (Get-Uri64 $r) + '"' }
$t = $t.Replace('<link rel="icon" href="logo/tsonjin.jpg">', '')
$t = $t.Replace('<script>' + "`n/* Цонжин апп v4", "<script>const FILES={$($items -join ',')};`n/* Цонжин апп v4").Replace('<script>' + "`r`n/* Цонжин апп v4", "<script>const FILES={$($items -join ',')};`n/* Цонжин апп v4")
if (-not $t.Contains('const FILES=')) { throw 'Код эхлэх мөр олдсонгүй' }
$out = [IO.Path]::GetFullPath("$PSScriptRoot/../tsonjin-v4.html")
[IO.File]::WriteAllText($out, $t, [Text.UTF8Encoding]::new($false))
"tsonjin-v4.html бэлэн: $([Math]::Round((Get-Item $out).Length / 1MB, 1)) MB, зураг $($items.Count)"
