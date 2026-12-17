const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1200 } });
  await p.goto('file://' + path.join(__dirname, '..', 'mockups-v5.html'));
  const s = p.locator('.screen').first();
  const r = await p.evaluate(() => {
    const scr = document.querySelector('.screen');
    const dip = scr.querySelector('.dip');
    const chev = scr.querySelector('.chev');
    const tabs = scr.querySelector('.tabs');
    const proj = scr.querySelector('.proj');
    const g = e => { const b = e.getBoundingClientRect(); return { x: +b.x.toFixed(1), y: +b.y.toFixed(1), w: +b.width.toFixed(1), h: +b.height.toFixed(1), right: +b.right.toFixed(1) }; };
    const cs = getComputedStyle(chev);
    return { dip: g(dip), chev: g(chev), tabs: g(tabs), proj: g(proj), chevRadius: cs.borderRadius, chevW: cs.width, chevH: cs.height, scrollW: scr.scrollWidth, clientW: scr.clientWidth, scrollH: scr.scrollHeight, clientH: scr.clientHeight };
  });
  console.log(JSON.stringify(r, null, 1));
  await b.close();
})();
