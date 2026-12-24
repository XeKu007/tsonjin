# tsonjin-v5.html -> tsonjin-app-v5.html : утас + тайлбартай үзүүлэх ганц файл (v4.html-ийн загвараар, сервергүй нээгдэнэ).
# Ажиллуулах: pwsh -File tools/build-uzuuleh.ps1      Засварыг үргэлж tsonjin-v5.html дээр хийнэ.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$json = (ConvertTo-Json ([IO.File]::ReadAllText("$root/tsonjin-v5.html")) -Compress).Replace('<', '\u003c')
$icon = [Convert]::ToBase64String([IO.File]::ReadAllBytes("$root/docs/icon-180.png"))
$page = @'
<!DOCTYPE html>
<html lang="mn">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="robots" content="noindex">
<meta name="theme-color" content="#0b1210">
<title>Цонжин апп v5 · үзүүлэх хувилбар</title>
<link rel="icon" href="data:image/png;base64,@@ICON@@">
<style>
*{box-sizing:border-box}
html,body{margin:0;height:100%;background:#0b1210;color:#e8efeb;font:400 15px/1.55 Onest,system-ui,"Segoe UI",Roboto,sans-serif}
body{display:flex;align-items:center;justify-content:center;gap:56px;padding:20px}
#phone{position:relative;flex:none;width:390px;height:min(844px,calc(100vh - 40px));height:min(844px,calc(100dvh - 40px));border-radius:20px;overflow:hidden;box-shadow:0 0 0 8px #1c2622,0 24px 60px #0009;background:#0d1512}
#app{position:absolute;inset:0;width:100%;height:100%;border:0}
#wait{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;text-align:center;padding:28px;color:#9fb3a9}
aside{width:340px}
h1{font-size:23px;font-weight:600;line-height:1.3;margin:0 0 4px}
.sub{color:#8fd9b0;margin:0 0 22px}
h2{font-size:14px;font-weight:600;margin:20px 0 6px}
ul{margin:0;padding-left:18px;color:#b9c7c0}
li{margin:4px 0}
button{font:inherit;min-height:44px;padding:9px 18px;border-radius:12px;border:1px solid #2f6b4c;background:#14221b;color:#8fd9b0;cursor:pointer}
button:hover{background:#1a2d23}
button:focus-visible{outline:2px solid #8fd9b0;outline-offset:2px}
button[aria-pressed=true]{background:#3a2f16;border-color:#a87a1e;color:#f0cf86}
@media (max-width:820px){
  body{flex-direction:column;gap:0;padding:0;align-items:stretch}
  aside{order:-1;width:auto;display:flex;align-items:center;justify-content:space-between;gap:10px;padding:6px 12px}
  aside h1{font-size:13px;font-weight:400;margin:0}
  aside .more{display:none}
  button{min-height:40px;padding:6px 12px;font-size:13px;white-space:nowrap}
  #phone{width:auto;height:auto;flex:1;border-radius:0;box-shadow:none}
}
</style>
</head>
<body>
<!-- tools/build-uzuuleh.ps1-ээр үүссэн. Гараар засахгүй. -->
<div id="phone"><div id="wait">Апп нээгдэж байна…</div><iframe id="app" title="Цонжин апп" allow="microphone"></iframe></div>
<aside>
  <h1>Цонжин апп v5 · үзүүлэх хувилбар</h1>
  <p class="sub more">Утасны аппын дэлгэц, урсгал</p>
  <button id="net" type="button" aria-pressed="false">Интернэт салгах</button>
  <div class="more">
    <h2>Үзэх дараалал</h2>
    <ul>
      <li>«Google-ээр нэвтрэх» дарвал айлаар орж, чат нээгдэнэ.</li>
      <li>«Зочноор үзэх» дарвал байр авах, үзлэг товлох хэсэг гарна.</li>
      <li>Доод цэсээр Чат, Нүүр, Чеклист, Хот, Би хэсгийг үзнэ.</li>
      <li>Чатын мөрийг удаан дарж бэхлэх, архивлах, устгах цэсийг нээнэ.</li>
      <li>«Интернэт салгах» дарж, интернэтгүй үед юу харагдахыг шалгана.</li>
    </ul>
    <h2>Жинхэнэ аппаас ялгаатай нь</h2>
    <ul>
      <li>Google-ийн цонх гарахгүй, жишээ хэрэглэгчээр орно.</li>
      <li>Мессеж, хүсэлт хаашаа ч очихгүй, хуудас хаахад арилна. Чеклист энэ хөтөч дээр хадгалагдана.</li>
      <li>Хаус, талбай, чат, хүсэлт нь жишээ. Мэдээ нь tsonjin.com-ын нийтийн мэдээлэл (2026.12.23-ны байдлаар).</li>
    </ul>
  </div>
</aside>
<script>
const APP=@@APP@@;
const app=document.getElementById('app'),net=document.getElementById('net');let off=false;
app.onload=()=>{document.getElementById('wait').remove();app.onload=null;};
/* аппын navigator.onLine-ийг товчоор удирдана: салгахад апп жинхэнэ интернэтгүй үеийн адил харагдана */
app.srcdoc=APP.replace('<head>','<head>\u003cscript>{let off=false;const real=Object.getOwnPropertyDescriptor(Navigator.prototype,"onLine").get;Object.defineProperty(navigator,"onLine",{get:()=>!off&&real.call(navigator)});addEventListener("message",e=>{if(e.source!==parent||typeof e.data?.off!=="boolean")return;off=e.data.off;dispatchEvent(new Event(off?"offline":"online"));});}\u003c/script>');
net.onclick=()=>{off=!off;net.setAttribute('aria-pressed',off);net.textContent=off?'Интернэт холбох':'Интернэт салгах';app.contentWindow.postMessage({off},'*');net.blur();};
</script>
</body>
</html>
'@
$out = "$root/tsonjin-app-v5.html"
[IO.File]::WriteAllText($out, $page.Replace('@@ICON@@', $icon).Replace('@@APP@@', $json), [Text.UTF8Encoding]::new($false))
"tsonjin-app-v5.html бэлэн: $([Math]::Round((Get-Item $out).Length / 1MB, 1)) MB"
