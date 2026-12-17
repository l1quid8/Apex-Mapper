const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 500, height: 200 }, deviceScaleFactor: 4 });
  await p.goto('file://' + path.join(__dirname, '..', 'mockups-v5.html'));
  const el = p.locator('.screen').first();
  const bb = await el.boundingBox();
  await p.screenshot({ path: path.join(__dirname, 'notch.png'), clip: { x: bb.x + 100, y: bb.y + 4, width: 293, height: 56 } });
  await b.close();
  console.log('ok');
})();
