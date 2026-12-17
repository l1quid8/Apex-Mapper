const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 460, height: 120 }, deviceScaleFactor: 8 });
  await p.goto('file://' + path.join(__dirname, 'head.html'));
  const el = p.locator('.screen').first();
  const bb = await el.boundingBox();
  const tabs = await p.locator('.tabs').first().boundingBox();
  const clip = { x: tabs.x + tabs.width - 40, y: tabs.y, width: 40, height: tabs.height };
  await p.screenshot({ path: path.join(__dirname, 'probe.png'), clip });
  await b.close();
  console.log('ok');
})();
