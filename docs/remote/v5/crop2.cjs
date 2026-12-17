const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 460, height: 120 }, deviceScaleFactor: 4 });
  await p.goto('file://' + path.join(__dirname, 'head.html'));
  const el = p.locator('.screen').first();
  const bb = await el.boundingBox();
  await p.screenshot({ path: path.join(__dirname, 'notch.png'), clip: { x: bb.x + 200, y: bb.y + 2, width: 193, height: 50 } });
  await b.close();
  console.log('ok');
})();
