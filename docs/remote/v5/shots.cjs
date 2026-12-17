const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1200 }, deviceScaleFactor: 1 });
  await p.goto('file://' + path.join(__dirname, '..', 'mockups-v5.html'));
  const screens = await p.locator('.screen').all();
  for (let i = 0; i < screens.length; i++) {
    await screens[i].screenshot({ path: path.join(__dirname, 'shot-' + i + '.png') });
  }
  console.log('shots', screens.length);
  await b.close();
})();
