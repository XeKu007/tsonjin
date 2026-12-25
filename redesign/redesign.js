/* Цонжин v5 · жишээ redesign. v5-ын скриптийн ДАРАА ачаална: T, P, A, F-ийг гаднаас нь ороож (wrap) өөрчилнө. */
(() => {
/* үнэ: v5-ын «Байр авах» хуудастай ижил (сая ₮) */
const PRICE = { zakh: [42, '42 сая ₮-өөс'], resort: [252, '252 сая ₮-өөс'], town: [500, '500 сая ₮'], haus: [650, '650 сая ₮'] };
const di = (i, n = 0) => `<span class="di${n ? ' new' : ''}">${lu(i)}${n > 0 ? `<span class="bdg">${n}</span>` : ''}</span>`;
const banner = (t, s) => `<section class="hb"><img src="home/hero.webp" alt=""><h2>${t}</h2><p>${s}</p></section>`;
const news = () => `${lbl('Мэдээ')}${carousel(DATA.news)}<button class="btn o" data-go="news">Бүх мэдээ</button>`;
const STEPS = [['Байр харах', 'Сул нэгжээ хотын зургаас сонгоно', 'data-a="tab" data-k="city"'], ['Үнэ бодох', 'Төлбөрийн нөхцөлөө харьцуулна', 'data-go="calc:haus"'], ['Үзлэг товлох', 'Өдөр, цагаа сонгоно', 'data-go="visit:haus"']];
const steps = tag => `<div class="card steps">${STEPS.map(([t, s, a], i) => `<${tag} class="row" ${tag === 'button' ? a : ''}><span class="n">${i + 1}</span><span class="t"><b>${t}</b>${tag === 'button' ? `<small>${s}</small>` : ''}</span>${tag === 'button' ? ic('chr', 18) : ''}</${tag}>`).join('')}</div>`;

/* ===== Нүүр: айлд самбар, зочинд гурван алхам ===== */
T.home[3] = () => {
  const n = GK.filter(k => S.own[k]).length;
  const un = clist(0).filter(k => S.un[k]), k = un[0], m = k && S.chat[k].at(-1);
  const v = S.vis.filter(x => x.d >= dstr()).sort(byT)[0];
  const q4 = [['house', 'Байр харах', 'data-a="tab" data-k="city"'], ['key', 'Байр авах', 'data-go="buys"'], ['date', 'Үзлэг товлох', 'data-go="visit:haus"'], ['calc', 'Үнэ бодох', 'data-go="calc:haus"']];
  return banner(`Сайн байна уу, ${esc(S.me.n)}`, `Миний Цонжин ${n}/5 · Амьдрах, бизнес, цэцэрлэг`) +
    `<div class="q4">${q4.map(([i, t, a]) => `<button ${a}><i>${lu(i)}</i>${t}</button>`).join('')}</div>` +
    lbl('Өнөөдөр') + `<div class="card dash">` +
    (k ? row(`data-go="talk:${k}"`, di('mail', S.un[k]), esc(cname(k)), m ? esc(prev(m)) : '') : row('data-a="tab" data-k="chat"', di('mail'), 'Чат', 'Шинэ мессеж алга')) +
    (v ? row(`data-go="goal:${v.k}"`, di('date', -1), 'Үзлэг · ' + G[v.k].n, `${dayN(v.d)}, ${v.h}`) : row('data-go="visit:haus"', di('date'), 'Ойрын үзлэг', 'Товлоогүй')) +
    `</div>${lbl('Миний хөрөнгө')}${assets()}${five()}${lbl('Миний айл · хүсэлт')}` +
    quick([['wrench', 'Засвар', 'data-go="newreq:0"'], ['bulb', 'Санал', 'data-go="newreq:2"'], ['mega', 'Гомдол', 'data-go="newreq:3"']]) +
    S.req.filter(r => r.st < 3).slice(0, 1).map(reqRow).join('') + news();
};
GT.home = () => banner('Цонжин Кибер Сити', 'Монголын анхны хувийн хот') + steps('button') +
  `<button class="btn" data-go="buys">Байр авах</button>${lbl('Хотын газрууд')}${five()}${news()}`;

/* ===== Чеклист: гол элемент нь явцын цагираг ===== */
const _list = T.list[3];
T.list[3] = () => {
  const L = dayT(dstr()), n = L.length, on = L.filter(x => x.on).length, C = 2 * Math.PI * 46;
  return _list().replace(/<div class="hi">(.*?)<\/div>/s, (_, h) =>
    `<div class="rg"><span role="img" aria-label="${n}-аас ${on} дууссан"><svg viewBox="0 0 104 104" aria-hidden="true"><circle cx="52" cy="52" r="46"/><circle cx="52" cy="52" r="46" stroke-dasharray="${C}" stroke-dashoffset="${n ? C * (1 - on / n) : C}"${on ? '' : ' style="stroke:none"'}/></svg><em>${on}/${n}<small>дууссан</small></em></span><div>${h}<span class="sg" aria-hidden="true">${L.map((x, i) => `<i${i < on ? ' class="on"' : ''}></i>`).join('')}</span></div></div>`);
};
/* тэмдэглэхэд: check үсэрч, жижиг цаас цацарна */
const _tdone = A.tdone;
A.tdone = d => {
  const was = tkOf(d.k)?.on;
  _tdone(d);
  if (was || !tkOf(d.k)?.on || calm()) return;
  const b = document.querySelector(`.tk .c[data-k="${CSS.escape(d.k)}"]`);
  if (!b) return;
  b.classList.add('pop');
  b.closest('.tk').style.overflow = 'visible';
  for (let i = 0; i < 10; i++) {
    const e = document.createElement('span'), a = i / 10 * 6.283, r = 24 + i % 3 * 7;
    e.className = 'cf';
    e.style.background = ['#2DD47A', '#F0B429', '#9FF0C4'][i % 3];
    b.append(e);
    e.animate([{ transform: 'none', opacity: 1 }, { transform: `translate(${Math.cos(a) * r}px,${Math.sin(a) * r}px) rotate(160deg)`, opacity: 0 }], { duration: 620, easing: 'cubic-bezier(.1,.7,.3,1)' }).onfinish = () => e.remove();
  }
};

/* ===== Хотын зураг ===== */
let CF = 'all';
const FL = [['all', 'Бүгд'], ['free', 'Сул'], ['mine', 'Миний'], ['price', 'Үнээр']];
const units = (k, s) => M[k].rows.flat(2).filter(u => U[k](u) === s);
const cells = k => M[k].rows.map(r => k === 'haus'
  ? `<div>${r.map(g => g.map(u => `<button class="${U.haus(u)}" data-a="unit" data-k="haus" data-u="${u}" aria-label="${M.haus.nm(u)}, ${STN[U.haus(u)][0]}">${u}</button>`).join('')).join('<i class="gp"></i>')}</div>`
  : `<span>${r.map(g => g.map(u => `<i class="${U[k](u)}"></i>`).join('')).join('<i class="gp"></i>')}</span>`).join('');
const sect = k => {
  const f = free(k), s = CF === 'mine' ? 'mine' : 'free', L = CF === 'all' ? [] : units(k, s);
  const p = CF === 'mine' ? ['Таных', 'y'] : f ? [f + ' сул', 'g'] : ['бүгд зарагдсан', 'm'];
  return `<section class="cs"><button class="ch" data-go="plan:${k}"><span><b>${M[k].n}</b><small>${PRICE[k][1]}</small></span><span class="pill ${p[1]}" style="flex:none">${p[0]}</span>${ic('chr', 18)}</button><div class="cg ${k}">${cells(k)}</div>${L.length ? `<div class="st0">${L.map(u => `<button data-a="unit" data-k="${k}" data-u="${u}">${u}<span class="pill ${STN[s][1]}">${STN[s][0]}</span></button>`).join('')}</div>` : ''}</section>`;
};
T.city[3] = () => {
  if (S.guest && CF === 'mine') CF = 'all';
  let K = ['haus', 'zakh', 'town', 'resort'];
  if (CF === 'free') K = K.filter(k => free(k));
  if (CF === 'mine') K = K.filter(k => units(k, 'mine').length);
  if (CF === 'price') K.sort((a, b) => PRICE[a][0] - PRICE[b][0]);
  return `<div class="cm ${CF}"><div class="fl" role="group" aria-label="Шүүх">${FL.filter(([v]) => !(S.guest && v === 'mine')).map(([v, t]) => `<button class="${v === CF ? 'on' : ''}" aria-pressed="${v === CF}" data-a="cf" data-v="${v}">${t}</button>`).join('')}</div>${K.map(sect).join('')}` +
    `<div class="cpl">${lbl('Хотын газрууд')}<div class="card goal">${['school', 'kg'].map(k => row(`data-go="goal:${k}"`, logo(k), G[k].n)).join('')}${lnk(gi('pin'), 'Газрын зураг · хэрхэн очих', 'https://www.google.com/maps/search/?api=1&query=47.805883%2C107.551020" target="_blank" rel="noopener')}</div></div>` +
    `<div class="lgb0">${[['#2DD47A', 'сул'], ['#6B5320', 'захиалсан'], ['#3A4841', 'зарагдсан'], ...(S.guest ? [] : [['#F0B429', 'миний']])].map(([c, t]) => `<span style="--c:${c}">${t}</span>`).join('')}</div></div>`;
};
A.cf = d => { CF = d.v; draw(1); $('#bd').scrollTop = 0; $(`.fl [data-v=${CF}]`).focus({ preventScroll: true }); };
/* хотын зургаас орсон план дээр сул нэгж шууд харагдана («Миний» шүүлтүүрээс бусад үед) */
const _go = go;
go = function (s) { if (s.startsWith('plan:') && !S.guest && !(S.tab === 'city' && CF === 'mine')) S.sale = 1; _go(s); };

/* ===== Нэгжийн цонх: үнэ, нөхцөл, «Авах / Үзлэг / Чат» нэг дор ===== */
const _unit = A.unit;
A.unit = d => {
  const k = d.k, u = /^\d+$/.test(d.u) ? +d.u : d.u;
  if (U[k](u) !== 'free') return _unit(d);
  const q = cq(k), g = tk(k);
  if (k === 'zakh') q.m = u[0] === 'Б' ? 40 : 20;
  if (k === 'resort' && q.p === 2) q.p = 0;
  open_(`<div class="ut"><div class="h"><h2>${M[k].nm(u)}</h2><span class="pill g">Сул</span></div><div id="cq"></div><button class="btn" data-go="buy:${k}:${u}">${{ haus: 'Энэ хаусыг авах', zakh: 'Энэ талбайг авах', resort: 'Энэ өрөөг авах' }[k]}</button><div class="two"><button class="btn o" data-go="visit:${g}">Үзлэг товлох</button><button class="btn o" data-go="talk:${g}">Чатлах</button></div></div>`);
  paint(0);
};
/* цонхон дээр нэгж нь тодорхой тул хэмжээ сонгохгүй; захиалгын маягтад байхгүй нөхцөлийг мөн харуулахгүй */
const trim = () => {
  if (!$('#sh #cq') || $('#sc').hidden) return;
  document.querySelectorAll('#sh [data-n=m]').forEach((b, i) => { if (!i) { b.parentNode.previousElementSibling.remove(); b.parentNode.remove(); } });
  if (S.cq.k === 'resort') $('#sh [data-n=p][data-v="2"]')?.remove();
};
/* үнэ өмнөх дүнгээсээ гүйж солигдоно */
let ct = 0;
const count = from => {
  const e = $('#cq .tot'), to = calc().t, id = ++ct, t0 = performance.now();
  if (!e || from === to || calm() || document.hidden) return;
  const st = t => {
    if (id !== ct || !e.isConnected) return;
    const x = Math.min(1, Math.max(0, (t - t0) / 480));
    e.textContent = x < 1 ? mln(Math.round(from + (to - from) * (1 - (1 - x) ** 3))) : mln(to);
    if (x < 1) requestAnimationFrame(st);
  };
  requestAnimationFrame(st);
};
const paint = from => { cdraw(); trim(); count(from); };
A.cq = d => { const from = calc().t; S.cq[d.n] = +d.v; paint(from); $(`#cq [data-n=${d.n}][data-v="${d.v}"]`)?.focus({ preventScroll: true }); };
const _calc = P.calc;
P.calc = k => { const p = _calc(k), on = p.on; return { ...p, on: () => { on(); count(0); } }; };

/* ===== Зочин: хүсэлт илгээсний дараа л нэвтрэхийг зөөлөн санал болгоно ===== */
const _buy = F.buy;
F.buy = f => {
  const r = _buy(f);
  if (typeof r !== 'string' && S.guest) setTimeout(() => {
    if (!S.guest || cur()?.[0] !== 'talk' || !$('#sc').hidden) return;
    $('#ts').hidden = true;
    open_(`<div class="h"><h2>Хүсэлт илгээгдлээ</h2></div><p class="mut" style="margin-bottom:14px">Нэвтэрвэл хүсэлтийн явц, борлуулагчийн хариуг дараа нь ч эндээс харна.</p><button class="btn w" data-a="out2">${GG}Google-ээр нэвтрэх</button><button class="btn o" style="margin-top:8px" data-a="shut">Дараа</button>`);
  }, 1800);
  return r;
};

/* ===== Профайл ===== */
const _me = T.me[3];
T.me[3] = () => `<section class="ppt"><button class="avb" data-go="prof" aria-label="Хувийн мэдээлэл засах">${mava()}<i>${lu('pencil')}</i></button><h2>${esc(full())}</h2><p>${esc(S.me.m)}</p></section><dl class="card sts"><div><dt>Гэрээ А-101</dt><dd>№ЖИШЭЭ-1</dd></div><div><dt>Гэрчилгээ</dt><dd class="y">Шилжүүлээгүй</dd></div><div><dt>Барилгын явц</dt><dd class="g">62%</dd></div></dl>` +
  _me().replace(/^<button class="card hero.*?<\/button>/s, '');

/* ===== толгойн «Зочин горим», нэвтрэх дэлгэц ===== */
const _draw = draw;
draw = function (kp) {
  _draw(kp);
  const g = S.guest && (S.in || cur());
  $('#hd').classList.toggle('gm', !!g);
  if (g) $('#hd h1')?.insertAdjacentHTML('afterend', '<span class="gst">Зочин горим</span>');
  if (!S.in && !cur()) {
    const w = $('#bd [data-a=login]'), o = $('#bd [data-a=guest]');
    o.className = 'btn';
    o.removeAttribute('style');
    o.style.marginBottom = '10px';
    w.before(o);
    o.insertAdjacentHTML('beforebegin', steps('div'));
  }
};

/* ===== интернэт буцаж ирэхэд: зурвас хураагдаж, «Холбогдлоо» ===== */
const off = $('#off');
let was = off.hidden;
new MutationObserver(() => {
  if (off.hidden === was) return;
  was = off.hidden;
  if (!was || !S.in) return;
  toast('Холбогдлоо.');
  if (calm()) return;
  const c = off.cloneNode(true);
  c.removeAttribute('id'); c.hidden = false; c.setAttribute('aria-hidden', 'true');
  c.style.cssText = 'flex:none;overflow:hidden;padding:8px 24px;background:rgba(45,212,122,.14);color:#2DD47A;font-size:13px;line-height:17px;text-align:center';
  off.after(c);
  c.animate([{ height: c.offsetHeight + 'px' }, { height: 0, paddingTop: 0, paddingBottom: 0, opacity: 0 }], { duration: 320, delay: 250, easing: 'ease' }).onfinish = () => c.remove();
}).observe(off, { attributes: true, attributeFilter: ['hidden'] });

draw();
})();
