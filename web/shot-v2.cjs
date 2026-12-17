const { chromium } = require('playwright');

/** Renders the V2 mockup and prints the geometry the design has to hold to. */
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1560, height: 1100 }, deviceScaleFactor: 2 });
  await p.goto('file:///Users/tylercaldwell/Projects/apex%20mapper-worktrees/feat-lottie-splash/docs/remote/mockups-v2.html');
  const report = await p.evaluate(() => {
    const box = (s) => document.querySelector(s).getBoundingClientRect();
    const css = (s, prop) => getComputedStyle(document.querySelector(s))[prop];
    return {
      doc: { sw: document.documentElement.scrollWidth, cw: document.documentElement.clientWidth },
      scroll: [...document.querySelectorAll('.screen, .pbody')].map((e) => e.scrollHeight - e.clientHeight),
      short: [...document.querySelectorAll('.screen')].map((s) =>
        [...s.querySelectorAll('.b44, .chips b, .corners b, .phnav b, .nudge b')]
          .filter((e) => e.getBoundingClientRect().height < 36)
          .map((e) => e.textContent.trim().slice(0, 8)),
      ),
      dialog: {
        width: Math.round(box('.dlg').width),
        radius: css('.dlg', 'borderRadius'),
        fits: box('.dlg').height <= box('.body').height - 16,
      },
      accent: { fill: css('.phnav b.on', 'backgroundColor'), ink: css('.phnav b.on', 'color') },
      line: css('.dlg', 'borderColor'),
    };
  });
  console.log(JSON.stringify(report));
  await p.locator('.win').screenshot({ path: '/tmp/v2-desk.png' });
  const phones = await p.locator('.phone').all();
  for (let i = 0; i < phones.length; i++) await phones[i].screenshot({ path: `/tmp/v2-ph${i}.png` });
  await b.close();
})();
