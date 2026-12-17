const { chromium } = require('/Users/tylercaldwell/Projects/apex mapper-worktrees/feat-lottie-splash/web/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1600, height: 1000 }, deviceScaleFactor: 2 });
  await p.goto('file://' + __dirname + '/../mockups-v5.html');
  const box = await p.locator('.screen').first().boundingBox();
  await p.screenshot({ path: 'hdr-real.png', clip: { x: box.x, y: box.y, width: 393, height: 70 } });
  await b.close();
  console.log('ok');
})();
