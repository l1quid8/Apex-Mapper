const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1000 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v3.html');
  const out = await p.evaluate(() => [...document.querySelectorAll('.ph')].map(ph => ({
    bar: Math.round(ph.getBoundingClientRect().width),
    kids: [...ph.children].map(c => Math.round(c.getBoundingClientRect().width)),
    clip: [...ph.querySelectorAll('.target .t')].map(t => t.scrollWidth - t.clientWidth)
  })));
  const pods = await p.evaluate(() => [...document.querySelectorAll('.pod')].map(e => ({h: Math.round(e.getBoundingClientRect().height), ph: Math.round(e.parentElement.getBoundingClientRect().height)})));
  console.log(JSON.stringify({ out, pods }));
  await b.close();
})();
