# tsonjin-v5.html -> deed-dood-jishee.html : толгой, доод цэсний өнгийг нийлүүлсэн 3 хувилбар зэрэгцэнэ.
# Ажиллуулах: pwsh -File tools/build-deed-dood.ps1      tsonjin-v5.html-ийг зөвхөн уншина.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$app = [IO.File]::ReadAllText("$root/tsonjin-v5.html").Replace("'tsonjin-v5-list'", "'tsonjin-v5-deed-dood-list'")
# 2-р хувилбар v5-д орсон тул жишээнд хуучин өнгөнөөс нь эхэлнэ
$app = [regex]::Replace($app, '/\* доод хэсэг толгойтой ижил ногоон \*/\n.*\n', '')
$json = (ConvertTo-Json $app -Compress).Replace('<', '\u003c')
$page = @'
<!DOCTYPE html>
<html lang="mn">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Цонжин v5 · дээд, доод хэсгийн өнгө</title>
<style>
body{margin:0;min-height:100vh;box-sizing:border-box;padding:14px 16px 24px;background:#050807;color:#e3ece6;font:15px/1.4 system-ui,"Segoe UI",sans-serif}
#tb{display:flex;flex-wrap:wrap;gap:8px;justify-content:center;margin-bottom:14px}
#tb button{min-height:40px;padding:0 16px;border:1px solid #33443b;border-radius:20px;background:none;color:inherit;font:inherit;cursor:pointer}
#tb [aria-pressed=true]{border-color:#22b36c;background:#17402c}
main{display:flex;flex-wrap:wrap;gap:24px 32px;justify-content:center}
figure{margin:0;text-align:center}figcaption{margin-bottom:14px}figcaption small{display:block;color:#a8b8b0;font-size:13px}
iframe{display:block;width:390px;height:844px;zoom:var(--z,1);border:0;border-radius:22px;box-shadow:0 0 0 8px #1a2420}
</style>
</head>
<body>
<!-- tools/build-deed-dood.ps1-ээр үүссэн. Гараар засахгүй. -->
<div id="tb" role="group" aria-label="Таб солих"><button data-k="chat">Чат</button><button data-k="home">Нүүр</button><button data-k="list">Чеклист</button><button data-k="city">Хот</button><button data-k="me">Би</button></div>
<main>
<figure><figcaption>1. Хоёулаа бараан<small>ногоон нь зөвхөн идэвхтэй зүйлд</small></figcaption><iframe title="Хувилбар 1" data-v="0"></iframe></figure>
<figure><figcaption>2. Хоёулаа ногоон<small>доод цэс толгойтой ижил</small></figcaption><iframe title="Хувилбар 2" data-v="1"></iframe></figure>
<figure><figcaption>3. Хоёулаа гүн ногоон<small>хар, ногоон хоёрын дунд</small></figcaption><iframe title="Хувилбар 3" data-v="2"></iframe></figure>
</main>
<script>
const CSS=[
/* 1 */`:root{--hd:#101714}#hd,#ph.wx #hd,.sr{background:var(--nav)}#hd:not(.wx *),.sr{border-bottom:1px solid var(--line)}.wx #hd{border-bottom:0}.sr input{background:rgba(255,255,255,.07)}.sr span{color:#a8b8b0}.gst{background:rgba(232,179,76,.13)}`,
/* 2 */`nav{background:linear-gradient(100deg,#0d4a34,#126b45)}nav button{color:#cfe6da}nav .on{color:#fff;font-weight:600}nav .on:before{content:"";position:absolute;top:0;left:50%;width:28px;height:3px;margin-left:-14px;border-radius:0 0 3px 3px;background:#9ff0c4}nav .bdg.y{background:#e8b34c;color:#1d1202}`,
/* 3 */`:root{--hd:#10291e}#hd,#ph.wx #hd,.sr,nav{background:#10291e}#hd,.sr{border-bottom:1px solid rgba(159,240,196,.1)}.wx #hd{border-bottom:0}nav{border-top:1px solid rgba(159,240,196,.1)}nav button{color:#a9bfb3}nav .on{color:#5fe0a0}.sr input{background:rgba(0,0,0,.28)}`];
const fit=()=>{const w=innerWidth,one=w<760;document.body.style.setProperty('--z',one?Math.min(1,(w-52)/390):Math.max(.45,Math.min(1,(innerHeight-150)/860,(w-150)/3/390)));};
addEventListener('resize',fit);fit();
const APP=@@APP@@,fr=[...document.querySelectorAll('iframe')],bt=[...document.querySelectorAll('#tb button')];
fr.forEach(f=>{f.srcdoc=APP+`\u003cstyle>${CSS[f.dataset.v]}\u003c/style>\u003cscript>hist=false;A.login();A.tab({k:'chat'})\u003c/script>`;});
const mark=k=>bt.forEach(b=>b.setAttribute('aria-pressed',b.dataset.k===k));mark('chat');
bt.forEach(b=>b.onclick=()=>{mark(b.dataset.k);fr.forEach(f=>f.contentWindow.eval(`stack=[];shut();A.tab({k:'${b.dataset.k}'})`));});
</script>
</body>
</html>
'@
$out = "$root/deed-dood-jishee.html"
[IO.File]::WriteAllText($out, $page.Replace('@@APP@@', $json), [Text.UTF8Encoding]::new($false))
"deed-dood-jishee.html бэлэн: $([Math]::Round((Get-Item $out).Length / 1MB, 1)) MB"
