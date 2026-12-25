# tsonjin-v5.html -> zochin-tolgoi-jishee.html : зочны толгойн одоогийн ба шинэ хувилбар зэрэгцэнэ.
# Ажиллуулах: pwsh -File tools/build-zochin.ps1      tsonjin-v5.html-ийг зөвхөн уншина, өөрчлөхгүй.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$app = [IO.File]::ReadAllText("$root/tsonjin-v5.html").Replace("'tsonjin-v5-list'", "'tsonjin-v5-zochin@V@-list'").Replace("'tsonjin-v5-data-'", "'tsonjin-v5-zochin@V@-data-'")
$json = (ConvertTo-Json $app -Compress).Replace('<', '\u003c')
# шинэ хувилбарын нэмэлт: v5-ын кодын дараа ажиллана
$new = @'
<style>
#hd .r.gin{right:4px;width:auto;padding:0 12px;color:#f0cf86;font-size:15px;font-weight:400}
.zt{display:flex;align-items:center;margin:-8px -11px 0;padding-left:16px;background:#17402c;color:#dcede4;font-size:13px;line-height:18px}.zt p{flex:1;padding:9px 0}.zt button{display:grid;place-items:center;flex:none;width:48px;height:48px;color:#b9d3c6}.zt+.hb{margin-top:0}
</style>
<script>
(() => {
let zt = 1; /* жишээнд хуудсаа сэргээхэд зурвас дахин гарна; жинхэнэ аппад утсан дээр хадгална */
A.gin = () => { if (!online()) return toast(NETMSG); shut(); stack = []; pos = {}; A.login(); };
A.ztx = () => { zt = 0; draw(1); };
const home0 = GT.home;
GT.home = () => (zt ? `<div class="zt"><p>Байр харж, үнэ бодож, үзлэг товлож болно. Гэрээтэй бол нэвтэр.</p><button data-a="ztx" aria-label="Зурвасыг хаах">✕</button></div>` : '') + home0();
const me0 = GT.me;
GT.me = () => me0().replace(/^<section.*?<\/section>/s, `<button class="btn gb" data-a="gin">${GG}Google-ээр нэвтрэх</button>`);
const draw0 = draw;
draw = function (kp) {
  draw0(kp);
  if (!S.guest) return;
  $('#hd').classList.remove('gm');
  $('#hd .gst')?.remove();
  if (!S.in || cur()) return;
  $('#hd h1').textContent = T[S.tab][0];
  document.querySelectorAll('#hd .r').forEach(b => b.remove());
  /* «Би» хуудас өөрөө нэвтрэх товчоор эхэлдэг тул толгойд давтахгүй */
  if (S.tab !== 'me') $('#hd').insertAdjacentHTML('beforeend', '<button class="r gin" data-a="gin">Нэвтрэх</button>');
};
})();
</script>
'@
$newJson = (ConvertTo-Json $new -Compress).Replace('<', '\u003c')
$page = @'
<!DOCTYPE html>
<html lang="mn">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Цонжин v5 · зочны толгой</title>
<style>
body{margin:0;min-height:100vh;box-sizing:border-box;padding:14px 16px 24px;background:#050807;color:#e3ece6;font:15px/1.4 system-ui,"Segoe UI",sans-serif}
#tb{display:flex;flex-wrap:wrap;gap:8px;justify-content:center;margin-bottom:14px}
#tb button{min-height:40px;padding:0 16px;border:1px solid #33443b;border-radius:20px;background:none;color:inherit;font:inherit;cursor:pointer}
#tb [aria-pressed=true]{border-color:#22b36c;background:#17402c}
main{display:flex;flex-wrap:wrap;gap:24px 40px;justify-content:center}
figure{margin:0;text-align:center}figcaption{margin-bottom:14px}figcaption small{display:block;color:#a8b8b0;font-size:13px}
iframe{display:block;width:390px;height:844px;zoom:var(--z,1);border:0;border-radius:22px;box-shadow:0 0 0 8px #1a2420}
</style>
</head>
<body>
<!-- tools/build-zochin.ps1-ээр үүссэн. Гараар засахгүй. -->
<div id="tb" role="group" aria-label="Таб солих"><button data-k="home">Нүүр</button><button data-k="city">Хот</button><button data-k="chat">Чат</button><button data-k="me">Би</button></div>
<main>
<figure><figcaption>Одоо<small>«Зочин горим», хонх</small></figcaption><iframe title="Одоо" data-v="0"></iframe></figure>
<figure><figcaption>Шинэ<small>лого · табын нэр · Нэвтрэх</small></figcaption><iframe title="Шинэ" data-v="1"></iframe></figure>
</main>
<script>
const fit=()=>{const w=innerWidth,one=w<560;document.body.style.setProperty('--z',one?Math.min(1,(w-52)/390):Math.max(.4,Math.min(1,(innerHeight-150)/860,(w-110)/2/390)));};
addEventListener('resize',fit);fit();
const APP=@@APP@@,NEW=@@NEW@@,fr=[...document.querySelectorAll('iframe')],bt=[...document.querySelectorAll('#tb button')];
fr.forEach(f=>{const v=f.dataset.v;f.srcdoc=APP.replaceAll('@V@',v)+(v==='1'?NEW:'')+`\u003cscript>hist=false;A.guest()\u003c/script>`;});
const mark=k=>bt.forEach(b=>b.setAttribute('aria-pressed',b.dataset.k===k));mark('home');
/* таб дарахад нэвтэрсэн байсан ч зочин руу буцна */
bt.forEach(b=>b.onclick=()=>{mark(b.dataset.k);fr.forEach(f=>f.contentWindow.eval(`shut();stack=[];pos={};A.guest();A.tab({k:'${b.dataset.k}'})`));});
</script>
</body>
</html>
'@
$out = "$root/zochin-tolgoi-jishee.html"
[IO.File]::WriteAllText($out, $page.Replace('@@APP@@', $json).Replace('@@NEW@@', $newJson), [Text.UTF8Encoding]::new($false))
"zochin-tolgoi-jishee.html бэлэн: $([Math]::Round((Get-Item $out).Length / 1MB, 1)) MB"
