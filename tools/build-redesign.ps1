# tsonjin-v5.html + redesign/ -> tsonjin-v5-redesign.html (жишээ загвар) ба түүний 2 дэлгэцийн файл.
# Ажиллуулах: pwsh -File tools/build-redesign.ps1      tsonjin-v5.html-ийг зөвхөн уншина, хэзээ ч өөрчлөхгүй.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$t = [IO.File]::ReadAllText("$root/tsonjin-v5.html")
# v5-д нэмсэн [V5+] хэсгийг жишээ загвар өөрөө агуулдаг тул давхардуулахгүй
$t = [regex]::Replace($t, '(?s)/\* \[V5\+\].*?/\* \[/V5\+\] \*/\n', '')
$css = [IO.File]::ReadAllText("$root/redesign/redesign.css")
$js = [IO.File]::ReadAllText("$root/redesign/redesign.js")

# v5-ын кодонд шууд бичсэн өнгөнүүд (base64 дотор # байдаггүй тул аюулгүй)
$map = [ordered]@{
  '#22b36c' = '#2dd47a'; '#5fe0a0' = '#2dd47a'; '#1f6b4a' = '#1a7a4c'; '#e8b34c' = '#f0b429'
  '#ff7b6e' = '#ff6b5c'; '#0e1411' = '#0b1210'; '#0b110e' = '#0b1210'; '#141c18' = '#151e1a'
  '#e3ece6' = '#f0f7f3'; '#8a998f' = '#a8b8b0'; '#7c8b82' = '#a8b8b0'; '#0d4a34' = '#0b1210'
}
foreach ($k in $map.Keys) { $t = $t.Replace($k, $map[$k]) }

function Set-Once([string]$old, [string]$new) {
  $i = $script:t.LastIndexOf($old)
  if ($i -lt 0) { throw "tsonjin-v5.html дотор олдсонгүй: $old" }
  $script:t = $script:t.Substring(0, $i) + $new + $script:t.Substring($i + $old.Length)
}
Set-Once "'tsonjin-v5-list'" "'tsonjin-v5-redesign-list'"   # чеклистийн түүх v5-ынхтэй холилдохгүй
Set-Once '</head>' "<style>`n$css</style>`n</head>"
Set-Once '</body>' "<script>`n$js</script>`n</body>"

[IO.File]::WriteAllText("$root/tsonjin-v5-redesign.html", $t, [Text.UTF8Encoding]::new($false))
"tsonjin-v5-redesign.html бэлэн: $([Math]::Round((Get-Item "$root/tsonjin-v5-redesign.html").Length / 1MB, 1)) MB"
& "$PSScriptRoot/build-2-delgets.ps1" -Src 'tsonjin-v5-redesign'
