const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1100 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v4.html');
  const doc = await p.evaluate(() => ({ sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth }));
  const screens = await p.evaluate(() => [...document.querySelectorAll('.screen')].map((e, i) => ({
    i, cls: e.className, over: e.scrollHeight - e.clientHeight, overW: e.scrollWidth - e.clientWidth
  })));
  const small = await p.evaluate(() => {
    const allow = new Set(['sw', 'grp', 'dockhead', 'seg', 'proj']);
    const out = [];
    for (const el of document.querySelectorAll('.screen *')) {
      if (el.closest('svg')) continue;
      if ([...allow].some(c => el.closest('.' + c))) continue;
      const r = el.getBoundingClientRect();
      if (r.height > 0 && r.width > 0 && (r.height < 36 || r.width < 24)) out.push({ t: el.className || el.tagName, w: Math.round(r.width), h: Math.round(r.height) });
    }
    return out;
  });
  const vars = await p.evaluate(() => {
    const bad = [];
    for (const el of document.querySelectorAll('.screen *')) {
      const cs = getComputedStyle(el);
      for (const v of ['backgroundColor', 'color', 'borderTopColor']) {
        if (cs[v] === 'rgba(0, 0, 0, 0)' && v === 'backgroundColor') continue;
      }
      if (cs.backgroundColor.includes('rgba(0, 0, 0, 0)') && el.matches('.card,.panel,.menu,.dlg,.pop')) bad.push(el.className);
    }
    return bad;
  });
  console.log(JSON.stringify({ doc, screens, small: small.slice(0, 40), smallCount: small.length, vars }, null, 1));
  const list = await p.locator('.screen').all();
  for (let i = 0; i < list.length; i++) await list[i].screenshot({ path: `/tmp/v4-${i}.png` });
  await b.close();
})();
