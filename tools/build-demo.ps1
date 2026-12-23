# index.html -> demo.html : бодит нэр, гэрээний дугаар, дүнг зохиомлоор солино.
# Ажиллуулах: pwsh -File tools/build-demo.ps1
# index.html-д огт хүрэхгүй. Үр дүнд бодит нэр үлдвэл алдаа өгч зогсоно.
param([string]$In = "$PSScriptRoot/../index.html", [string]$Out = "$PSScriptRoot/../demo.html")
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$src = [IO.File]::ReadAllText((Resolve-Path $In).Path)
$ln = $src.Split("`n")

$given = 'Номин','Тэмүүлэн','Анужин','Билгүүн','Сарнай','Мичид','Хулан','Дөл','Марал','Содон','Ундрал','Ариун','Есүй','Төгөлдөр','Энэрэл','Гэрэлт','Намуун','Батмөнх','Цэлмэг','Уянгаа','Мөнгөн','Солонго','Хонгор','Тэнгис','Зулаа','Баясал','Инжин','Чингүүн','Золбоо','Нарлаг'
$ini = 'А','Б','Г','Д','Ж','З','Л','М','Н','О','С','Т'
$map = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
$real = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
function Get-Fake([string]$n) {
  $n = $n.Trim(); if (-not $n) { return $n }
  if (-not $map.ContainsKey($n)) { $i = $map.Count; $map[$n] = $ini[[int][Math]::Floor($i / $given.Count) % $ini.Count] + '.' + $given[$i % $given.Count]; [void]$real.Add($n) }
  $map[$n]
}
# байшин бүрд тогтмол коэффициент (0.70-0.97) — ингэснээр төлсөн, үлдэгдлийн нийлбэр хоорондоо таарна
function Get-Factor([string]$k) { $h = 17; foreach ($c in $k.ToCharArray()) { $h = ($h * 31 + [int]$c) % 9973 }; 0.70 + ($h % 28) / 100 }
function Get-Amount([string]$v, [double]$f) {
  if ($v -notmatch '^-?\d+(\.\d+)?$') { return $v }
  $x = [double]::Parse($v, $inv); if ($x -eq 0) { return $v }
  ([Math]::Round($x * $f, 1)).ToString($inv)
}
function Find-Line([string]$p) { for ($i = 0; $i -lt $ln.Count; $i++) { if ($ln[$i].StartsWith($p)) { return $i } }; throw "Мөр олдсонгүй: $p" }
function Edit-Quoted([string]$line, [scriptblock]$fn) { [regex]::Replace($line, '"([^"]*)"', { param($m) '"' + (& $fn $m.Groups[1].Value) + '"' }) }

# --- Хаус ---
$i = Find-Line 'const ROWS=['
$ln[$i] = Edit-Quoted $ln[$i] { param($r)
  $f = $r.Split('|'); $k = Get-Factor $f[0]; $f[1] = Get-Fake $f[1]
  if ($f[4]) { $f[4] = 'ДЕМО-' + $f[0].Substring(1) }
  foreach ($j in 6, 7, 8, 9) { $f[$j] = Get-Amount $f[$j] $k }
  if ($f[10]) { $f[10] = ($f[10].Split(',') | ForEach-Object { $y = $_.Split(':'); $y[0] + ':' + (Get-Amount $y[1] $k) }) -join ',' }
  if ($f[13]) { $y = $f[13].Split('~'); $y[1] = Get-Fake $y[1]; $f[13] = $y -join '~' }
  $f -join '|' }
$i = Find-Line 'const FULL_RAW="'
$ln[$i] = Edit-Quoted $ln[$i] { param($r)
  ($r -split '\\n' | ForEach-Object {
    $p = $_.IndexOf('='); if ($p -lt 0) { return $_ }
    $id = $_.Substring(0, $p); $k = Get-Factor $id; $f = $_.Substring($p + 1).Split('|')
    foreach ($j in 3, 5) { if ($f.Count -gt $j -and $f[$j]) { $f[$j] = ($f[$j].Split(',') | ForEach-Object { $y = $_.Split(':'); $y[1] = Get-Amount $y[1] $k; $y -join ':' }) -join ',' } }
    if ($f.Count -gt 4 -and $f[4]) { $f[4] = ($f[4].Split('^') | ForEach-Object { $y = $_.Split('~'); $y[1] = Get-Amount $y[1] $k; $y -join '~' }) -join '^' }
    $id + '=' + ($f -join '|') }) -join '\n' }
$i = Find-Line 'const PROV_A="'
$ln[$i] = Edit-Quoted $ln[$i] { param($r)
  ($r -split '\\n' | ForEach-Object {
    if ($_.StartsWith('NM:')) { 'NM:' + (($_.Substring(3).Split([char]0xA6) | ForEach-Object { Get-Fake $_ }) -join [string][char]0xA6) }
    elseif ($_.StartsWith('C:')) { 'C:' + (($_.Substring(2).Split('^') | ForEach-Object { $y = $_.Split('~'); if ($y[1]) { $y[1] = 'ДЕМО-' + ($y[0] -replace '^[a-z]0*', '') }; $y -join '~' }) -join '^') }
    else { $_ } }) -join '\n' }
$i = Find-Line 'const PROV_B="'
$ln[$i] = Edit-Quoted $ln[$i] { param($r)
  ($r -split '\\n' | ForEach-Object {
    $f = $_.Split('|'); $k = Get-Factor $f[0]
    foreach ($j in 3, 4) { if ($f.Count -gt $j -and $f[$j]) { $f[$j] = ($f[$j].Split('^') | ForEach-Object { $y = $_.Split('~'); $y[1] = Get-Amount $y[1] $k; $y -join '~' }) -join '^' } }
    $f -join '|' }) -join '\n' }
# --- Зах ---
$i = Find-Line 'const ZROWS=['
$z = 0
$ln[$i] = Edit-Quoted $ln[$i] { param($r)
  $f = $r.Split('|'); $script:z++; $k = Get-Factor $f[0]; $f[1] = Get-Fake $f[1]; if ($f[4]) { $f[4] = "ДЕМО-З$($script:z)" }
  foreach ($j in 9, 10, 11) { $f[$j] = Get-Amount $f[$j] $k }
  $f -join '|' }
# --- Борлуулагч, ресорт, цэцэрлэг ---
foreach ($p in "const MG=['", "const ZSP=['") { $i = Find-Line $p; $ln[$i] = [regex]::Replace($ln[$i], "'([^']+)'", { param($m) "'" + (Get-Fake $m.Groups[1].Value) + "'" }) }
$i = (Find-Line 'const RES=[') + 1; $q = 0
while ($ln[$i] -match "^\['\d+','") {
  $q++; $f = [regex]::Matches($ln[$i], "'[^']*'|\[|\]|[^,\[\]]+") | ForEach-Object Value
  $str = [regex]::Matches($ln[$i], "'([^']*)'")
  $buyer = $str[4].Groups[1].Value; $sell = $str[5].Groups[1].Value; $k = Get-Factor $str[0].Groups[1].Value
  $t = $ln[$i].Replace("'$buyer'", "'" + (Get-Fake $buyer) + "'").Replace("'$sell'", "'" + (Get-Fake $sell) + "'").Replace($str[1].Value, "'ДЕМО-Р$q'")
  $ln[$i] = [regex]::Replace($t, "^((?:[^,]*,){9})([\d.]+)", { param($m) $m.Groups[1].Value + (Get-Amount $m.Groups[2].Value $k) }); $i++ }
if ($q -lt 5) { throw 'Ресортын мөр танигдсангүй' }
$i = Find-Line 'const KG_STAFF=['; $ln[$i] = [regex]::Replace($ln[$i], "\['([^']+)'", { param($m) "['" + (Get-Fake $m.Groups[1].Value) + "'" })
$i = Find-Line 'const KG_KIDS=['; $ln[$i] = [regex]::Replace($ln[$i], "\['([^']+)','([^']+)'", { param($m) "['" + (Get-Fake $m.Groups[1].Value) + "','" + (Get-Fake $m.Groups[2].Value) + "'" })

# --- Бичвэр дотор үлдсэн нэр ---
$extra = @{ 'Ж.Болорчимэг' = 'Удирдлага 1'; 'Т.Үнэнбат' = 'Удирдлага 2'; "'👔 Үнэн'" = "'👔 У2'"; "'👔 Болор'" = "'👔 У1'"; 'Дулам захирлын' = 'захирлын'; 'Дулам захирал' = 'захирал'; 'Шижирийн' = 'Менежерийн'; 'Шижирээс' = 'Менежерээс'; '(Нямбаярын' = '(Багийн'; '(Нямбаяр)' = '(баг)' }
$long = @($map.Keys | Where-Object { $_.Length -ge 6 -and ($_ -match '[\s.]' -or $_.Length -ge 8) } | Sort-Object Length -Descending)
for ($i = 0; $i -lt $ln.Count; $i++) {
  if ($ln[$i].Length -gt 100000) { continue }
  foreach ($n in $long) { if ($ln[$i].Contains($n)) { $ln[$i] = $ln[$i].Replace($n, $map[$n]) } }
  foreach ($n in $extra.Keys) { if ($ln[$i].Contains($n)) { $ln[$i] = $ln[$i].Replace($n, $extra[$n]) } } }

for ($i = 0; $i -lt $ln.Count; $i++) { if ($ln[$i].Length -le 100000 -and $ln[$i].Contains('Шижир') -or $ln[$i].Contains('Нямбаярт')) { $ln[$i] = $ln[$i].Replace('Шижир 12-', '12-').Replace('Шижир →', 'Менежер →').Replace('Нямбаярт илгээсэн', 'Илгээсэн') } }
$t = $ln -join "`n"
$t = [regex]::Replace($t, '<title>[^<]*</title>', '<title>Цонжин апп — demo (зохиомол мэдээлэл)</title>')
# demo гэдгийг дэлгэц дээр үргэлж харуулна
$t = $t.Replace('</body>', '<div style="position:fixed;left:50%;top:2px;transform:translateX(-50%);z-index:9999;padding:1px 8px;border-radius:999px;background:#e8b34c;color:#2a1c04;font:600 10px system-ui;pointer-events:none">DEMO · зохиомол</div></body>')

# --- Шалгалт: бодит нэр, гэрээний дугаар үлдсэн эсэх ---
$text = ($ln | Where-Object { $_.Length -le 100000 }) -join "`n"
$fake = [Collections.Generic.HashSet[string]]::new([string[]]($given), [StringComparer]::Ordinal)
$left = @($long | Where-Object { $text.Contains($_) })
$no = [regex]::Matches($text, '(СХ|CX|ХЗГ|ТХ|ЦЗ|ЦРГ)[-/ ]?\d{2,}').Count
if ($left.Count) { throw "Бодит нэр үлдсэн: $($left.Count)" }
$tok = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
foreach ($n in $real) { foreach ($w in ($n -split '[\s,.()/]+')) { if ($w.Length -ge 5 -and -not $fake.Contains($w)) { [void]$tok.Add($w) } } }
$warn = foreach ($w in $tok) { $m = [regex]::Matches($text, '(?<!\p{L})' + [regex]::Escape($w)); if ($m.Count) { "$w x$($m.Count)" } }
[IO.File]::WriteAllText([IO.Path]::GetFullPath($Out), $t, [Text.UTF8Encoding]::new($false))
"demo.html бэлэн. Солигдсон нэр: $($map.Count). Гэрээний дугаар үлдсэн: $no"
"Нэг үгээр таарсан (газрын нэр байж болно): $($warn -join ', ')"
