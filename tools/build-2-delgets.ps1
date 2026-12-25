# tsonjin-v5.html -> tsonjin-v5-2-delgets.html : Айл, Зочин хоёр дэлгэцийг зэрэг харуулах нэг файл (сервергүй нээгдэнэ).
# Ажиллуулах: pwsh -File tools/build-2-delgets.ps1      Засварыг үргэлж tsonjin-v5.html дээр хийнэ.
param([string]$Tab = 'home', [string]$Src = 'tsonjin-v5')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$app = [IO.File]::ReadAllText("$root/$Src.html")
$json = (ConvertTo-Json $app -Compress).Replace('<', '\u003c')
$page = @'
<!DOCTYPE html>
<html lang="mn">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Цонжин v5 · 2 дэлгэц</title>
<style>
body{margin:0;min-height:100vh;display:flex;gap:20px 36px;align-items:center;justify-content:center;padding:16px;box-sizing:border-box;background:#0b110e;color:#e3ece6;font:15px system-ui,"Segoe UI",sans-serif}
figure{margin:0;text-align:center}figcaption{margin-bottom:12px}
iframe{display:block;width:390px;height:844px;zoom:var(--z,1);border:0;border-radius:22px;box-shadow:0 0 0 8px #1a2420}
#net{position:fixed;top:14px;left:50%;transform:translateX(-50%);min-height:40px;padding:6px 14px;border:1px solid #2f6b4c;border-radius:12px;background:#14221b;color:#8fd9b0;font:inherit;font-size:13px;cursor:pointer}#net[aria-pressed=true]{background:#3a2f16;border-color:#a87a1e;color:#f0cf86}
</style>
</head>
<body>
<!-- tools/build-2-delgets.ps1-ээр үүссэн. Гараар засахгүй. -->
<figure><figcaption>🏠 Айл</figcaption><iframe title="Айл" data-r="login"></iframe></figure>
<figure><figcaption>🙂 Зочин</figcaption><iframe title="Зочин" data-r="guest"></iframe></figure>
<button id="net" type="button" aria-pressed="false">Интернэт салгах</button>
<script>
/* цонхонд хоёулаа зэрэгцэж багтахаар утсыг хэлбэрээр нь (390×844) жижгэрүүлнэ */
const fit=()=>document.body.style.setProperty('--z',Math.max(.4,Math.min(1,(innerHeight-76)/860,(innerWidth-84)/2/390)));addEventListener('resize',fit);fit();
const APP=@@APP@@;
document.querySelectorAll('iframe').forEach(f=>{f.srcdoc=APP+`\u003cscript>hist=false;A.${f.dataset.r}();A.tab({k:'@@TAB@@'})\u003c/script>`;});
/* v4-ийн адил: интернэтгүй үед юу болохыг хоёр дэлгэцэд зэрэг үзүүлнэ */
let off=false;const net=document.getElementById('net'),tell=f=>f.contentWindow.postMessage({demoOffline:off},'*');
net.onclick=()=>{off=!off;net.setAttribute('aria-pressed',off);net.textContent=off?'Интернэт холбох':'Интернэт салгах';document.querySelectorAll('iframe').forEach(tell);};
document.querySelectorAll('iframe').forEach(f=>f.addEventListener('load',()=>tell(f)));
</script>
</body>
</html>
'@
$out = "$root/$Src-2-delgets.html"
[IO.File]::WriteAllText($out, $page.Replace('@@TAB@@', $Tab).Replace('@@APP@@', $json), [Text.UTF8Encoding]::new($false))
"$Src-2-delgets.html бэлэн: $([Math]::Round((Get-Item $out).Length / 1MB, 1)) MB"
