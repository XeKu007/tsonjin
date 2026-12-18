param([int]$Port=8036)
$root = Split-Path -Parent $PSScriptRoot
$l = [System.Net.HttpListener]::new()
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "Serving $root on http://localhost:$Port/"
$types = @{'.html'='text/html; charset=utf-8';'.js'='text/javascript';'.css'='text/css';'.png'='image/png';'.jpg'='image/jpeg';'.webp'='image/webp';'.svg'='image/svg+xml';'.json'='application/json'}
while ($l.IsListening) {
  $c = $l.GetContext()
  $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
  if ($p -eq '') { $p = 'index.html' }
  $f = Join-Path $root $p
  $full = [IO.Path]::GetFullPath($f)
  if ($full.StartsWith($root) -and (Test-Path $full -PathType Leaf)) {
    $b = [IO.File]::ReadAllBytes($full)
    $ct = $types[[IO.Path]::GetExtension($full).ToLower()]
    if ($ct) { $c.Response.ContentType = $ct }
    $c.Response.Headers.Add('Cache-Control','no-store')
    $c.Response.OutputStream.Write($b,0,$b.Length)
  } else { $c.Response.StatusCode = 404 }
  $c.Response.Close()
}
