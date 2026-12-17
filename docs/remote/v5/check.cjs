const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1200 } });
  const errors = [];
  p.on('pageerror', (e) => errors.push(String(e)));
  await p.goto('file://' + require('path').join(__dirname, '..', 'mockups-v5.html'));
  const out = await p.evaluate(() => {
    const res = { doc: 0, small: [], overflow: [], transparent: [] };
    res.doc = document.documentElement.scrollWidth - document.documentElement.clientWidth;
    const screens = [...document.querySelectorAll('.screen')];
    screens.forEach((s, si) => {
      if (s.scrollHeight - s.clientHeight > 1 || s.scrollWidth - s.clientWidth > 1)
        res.overflow.push({ si, h: s.scrollHeight - s.clientHeight, w: s.scrollWidth - s.clientWidth });
      for (const el of s.querySelectorAll('button, input, a')) {
        const r = el.getBoundingClientRect();
        if (!r.width || !r.height) continue;
        if (r.height < 36 || r.width < 36)
          res.small.push({ si, c: el.className, t: (el.textContent || '').trim().slice(0, 20), w: Math.round(r.width), h: Math.round(r.height) });
      }
    });
    for (const el of document.querySelectorAll('.screen, .bmenu, .dlg, .pop, .rset, .list')) {
      const bg = getComputedStyle(el).backgroundColor;
      if (bg === 'rgba(0, 0, 0, 0)' || bg === 'transparent') res.transparent.push(el.className);
    }
    return res;
  });
  console.log(JSON.stringify({ ...out, errors }, null, 1));
  await b.close();
})();
