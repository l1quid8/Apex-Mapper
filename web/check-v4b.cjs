const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1100 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v4.html');
  const small = await p.evaluate(() => {
    const out = [];
    for (const el of document.querySelectorAll('button, input, a')) {
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) continue;
      if (r.height < 36 || r.width < 36) out.push({ t: el.className || el.tagName, txt: (el.textContent || '').trim().slice(0, 24), w: Math.round(r.width), h: Math.round(r.height) });
    }
    return out;
  });
  const accent = await p.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue('--volt'));
  console.log(JSON.stringify({ small, smallCount: small.length, accent }, null, 1));
  const list = await p.locator('.screen').all();
  for (let i = 0; i < list.length; i++) await list[i].screenshot({ path: `/tmp/v4-${i}.png` });
  await b.close();
})();
