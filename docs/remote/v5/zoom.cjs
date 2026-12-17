const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1200 }, deviceScaleFactor: 3 });
  await p.goto('file://' + path.join(__dirname, '..', 'mockups-v5.html'));
  const el = p.locator('.screen').first();
  const bb = await el.boundingBox();
  await p.screenshot({ path: path.join(__dirname, 'hdr-zoom.png'), clip: { x: bb.x, y: bb.y, width: bb.width, height: 66 } });
  await b.close();
  console.log('ok');
})();
