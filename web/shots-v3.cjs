const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1100 }, deviceScaleFactor: 1 });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v3.html');
  const sheets = await p.$$('.sheet');
  let i = 0;
  for (const s of sheets) {
    await s.screenshot({ path: `/tmp/v3-${i}.png` });
    i++;
  }
  console.log(JSON.stringify({ sheets: i }));
  await b.close();
})();
