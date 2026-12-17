const { chromium } = require('/Users/tylercaldwell/Projects/apex mapper-worktrees/feat-lottie-splash/web/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1000, height: 300 }, deviceScaleFactor: 3 });
  await p.goto('file://' + __dirname + '/zoom.html');
  await p.evaluate(() => { document.body.style.zoom = '1'; document.body.style.background = '#2a2f38'; });
  await p.screenshot({ path: 'z2.png' });
  await b.close();
  console.log('ok');
})();
