const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1000 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v3.html');
  const doc = await p.evaluate(() => ({ sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth }));
  const overflow = await p.evaluate(() => [...document.querySelectorAll('.pbody,.pod')].map(e => e.scrollHeight - e.clientHeight).filter(n => n > 0));
  const small = await p.evaluate(() => [...document.querySelectorAll('button,.b44,.phnav b,.corners b,.mrow,.chips b,.target,.ib,.tright,.prow')]
    .filter(e => { const r = e.getBoundingClientRect(); return r.height > 0 && r.height < 28; })
    .map(e => (e.textContent || e.className).trim().slice(0, 24) + ':' + Math.round(e.getBoundingClientRect().height)));
  const strips = await p.evaluate(() => document.querySelectorAll('.tether').length);
  const remoteChip = await p.evaluate(() => getComputedStyle(document.querySelector('.target.remote')).color);
  console.log(JSON.stringify({ doc, overflow, small, strips, remoteChip }));
  await p.screenshot({ path: '/tmp/v3-full.png', fullPage: true });
  await b.close();
})();
