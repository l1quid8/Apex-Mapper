const { chromium } = require('/Users/tylercaldwell/Projects/apex mapper-worktrees/feat-lottie-splash/web/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1600, height: 1000 }, deviceScaleFactor: 2 });
  await p.goto('file://' + __dirname + '/../mockups-v5.html');
  await p.locator('.screen').first().screenshot({ path: 'full1.png' });
  await b.close();
  console.log('ok');
})();
