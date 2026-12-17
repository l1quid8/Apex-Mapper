const { chromium } = require('/Users/tylercaldwell/Projects/apex mapper-worktrees/feat-lottie-splash/web/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1600, height: 1000 }, deviceScaleFactor: 2 });
  await p.goto('file://' + __dirname + '/../mockups-v5.html');
  const screens = p.locator('.screen');
  const box2 = await screens.nth(1).boundingBox();
  await p.screenshot({ path: 'hdr-on.png', clip: { x: box2.x, y: box2.y, width: 393, height: 70 } });
  const m = p.locator('figure').filter({ hasText: 'Quick swap' });
  await m.scrollIntoViewIfNeeded();
  const bm = await m.boundingBox();
  await p.screenshot({ path: 'menu.png', clip: { x: bm.x, y: bm.y, width: Math.min(520, bm.width), height: Math.min(400, bm.height) } });
  await b.close();
  console.log('ok');
})();
