const { chromium } = require('/Users/tylercaldwell/Projects/apex mapper-worktrees/feat-lottie-splash/web/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 760, height: 300 }, deviceScaleFactor: 2 });
  await p.goto('file://' + __dirname + '/zoom.html');
  await p.screenshot({ path: 'z.png' });
  await b.close();
  console.log('ok');
})();
