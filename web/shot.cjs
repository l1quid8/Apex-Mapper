const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1000 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups.html');
  const doc = await p.evaluate(() => ({ sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth }));
  const overflow = await p.evaluate(() => [...document.querySelectorAll('.pbody')].map(e => e.scrollHeight - e.clientHeight));
  console.log(JSON.stringify({ doc, overflow }));
  const box = await p.locator('.win').boundingBox();
  await p.screenshot({ path: '/tmp/desk.png', clip: box });
  const phones = await p.locator('.phone').all();
  for (let i = 0; i < phones.length; i++) await phones[i].screenshot({ path: `/tmp/ph${i}.png` });
  await b.close();
})();
