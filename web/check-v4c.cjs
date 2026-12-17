const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1100 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v4.html');
  const out = await p.evaluate(() => {
    const res = [];
    const screens = [...document.querySelectorAll('.screen')];
    screens.forEach((s, si) => {
      if (!s.classList.contains('phone')) return;
      for (const el of s.querySelectorAll('button, input, a')) {
        const r = el.getBoundingClientRect();
        if (!r.width || !r.height) continue;
        if (r.height < 36 || r.width < 36) res.push({ si, t: el.className || el.tagName, txt: (el.textContent || '').trim().slice(0, 22), w: Math.round(r.width), h: Math.round(r.height) });
      }
    });
    return res;
  });
  console.log(JSON.stringify(out, null, 1));
  await b.close();
})();
