const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1500, height: 1000 } });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v3.html');
  const r = await p.evaluate(() => {
    const inside = sel => [...document.querySelectorAll(sel)].map(e => {
      const b = e.getBoundingClientRect(), s = e.closest('.screen, .win').getBoundingClientRect();
      return b.left < s.left - 1 || b.right > s.right + 1 || b.top < s.top - 1 || b.bottom > s.bottom + 1;
    });
    return {
      podOut: inside('.pod').filter(Boolean).length,
      barOut: inside('.ph *').filter(Boolean).length,
      qr: document.querySelectorAll('.qr').length,
      chipsRemote: document.querySelectorAll('.target.remote').length,
      volt: getComputedStyle(document.querySelector('.phnav b.on')).backgroundColor,
      ink: getComputedStyle(document.querySelector('.phnav b.on')).color
    };
  });
  console.log(JSON.stringify(r));
  await p.screenshot({ path: '/tmp/v3-a.png', clip: { x: 0, y: 0, width: 1500, height: 1200 } });
  await p.screenshot({ path: '/tmp/v3-b.png', clip: { x: 0, y: 1600, width: 1500, height: 1200 } });
  await b.close();
})();
