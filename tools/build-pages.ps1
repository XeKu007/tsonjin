# tsonjin-v5.html -> docs/ : GitHub Pages-ийн хувилбар (утасны нүүр дэлгэцэд апп болж суудаг).
# Ажиллуулах: pwsh -File tools/build-pages.ps1      Засварыг үргэлж tsonjin-v5.html дээр хийнэ.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path "$PSScriptRoot/..").Path
$out = "$root/docs"
$utf8 = [Text.UTF8Encoding]::new($false)
New-Item -ItemType Directory -Force $out | Out-Null
[IO.File]::WriteAllText("$out/.nojekyll", '')

# icon: v4/logo/tsonjin.jpg-ийн дотор дугуйг цайвар, бусдыг хар ногоон болгоно
$src = [Drawing.Bitmap]::new("$root/v4/logo/tsonjin.jpg")
$cx = 421.5; $cy = 405.5; $rad = 298; $n = 2 * $rad
$disc = [Drawing.Bitmap]::new($n, $n, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
for ($y = 0; $y -lt $n; $y++) {
  for ($x = 0; $x -lt $n; $x++) {
    $dx = $x + .5 - $rad; $dy = $y + .5 - $rad
    if ($dx * $dx + $dy * $dy -gt $rad * $rad) { continue }
    $r = $src.GetPixel([int]($cx - $rad + $x), [int]($cy - $rad + $y)).R
    $a = [int](255 * [Math]::Max(0, [Math]::Min(1, ($r - 25) / 70)))
    $disc.SetPixel($x, $y, [Drawing.Color]::FromArgb($a, 234, 247, 240))
  }
}
foreach ($s in 180, 192, 512) {
  $b = [Drawing.Bitmap]::new($s, $s, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
  $g = [Drawing.Graphics]::FromImage($b)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.SmoothingMode = 'AntiAlias'
  $g.Clear([Drawing.Color]::FromArgb(10, 62, 43))
  $w = $s * .74
  $g.DrawImage($disc, [single](($s - $w) / 2), [single](($s - $w) / 2), [single]$w, [single]$w)
  $g.Dispose(); $b.Save("$out/icon-$s.png", [Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
}
$src.Dispose(); $disc.Dispose()

[IO.File]::WriteAllText("$out/manifest.webmanifest", @'
{
  "name": "Цонжин",
  "short_name": "Цонжин",
  "lang": "mn",
  "start_url": "./",
  "scope": "./",
  "display": "standalone",
  "orientation": "portrait",
  "background_color": "#0e1411",
  "theme_color": "#0d4a34",
  "icons": [
    { "src": "icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "icon-512.png", "sizes": "512x512", "type": "image/png" },
    { "src": "icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ]
}
'@, $utf8)

$app = [IO.File]::ReadAllText("$root/tsonjin-v5.html")
$title = [regex]'<title>[^<]*</title>'
if ($title.Matches($app).Count -ne 1) { throw 'title олдсонгүй' }
$head = @'
<title>Цонжин</title>
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" type="image/png" href="icon-192.png">
<link rel="apple-touch-icon" href="icon-180.png">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Цонжин">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
'@
[IO.File]::WriteAllText("$out/index.html", $title.Replace($app, $head), $utf8)
"docs/ бэлэн: $([Math]::Round((Get-Item "$out/index.html").Length / 1MB, 1)) MB"
