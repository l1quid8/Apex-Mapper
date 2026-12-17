const fs = require('fs');
const path = require('path');

// silhouette: 174x58 pill with a wide shallow lobe rolled into the bottom edge under Play
const D = 'M22 0H152A22 22 0 0 1 174 22A22 22 0 0 1 152 44H120C112 44 108 47 105 51C102 55 99 59 87 59C75 59 72 55 69 51C66 47 62 44 54 44H22A22 22 0 0 1 0 22A22 22 0 0 1 22 0Z';
const L = 'M120 44C112 44 108 47 105 51C102 55 99 59 87 59C75 59 72 55 69 51C66 47 62 44 54 44';

const sil =
  '<svg class="sil" viewBox="0 0 174 61" aria-hidden="true">' +
  '<defs><clipPath id="nc"><path d="' + D + '"/></clipPath>' +
  '<filter id="ng" x="-30%" y="-60%" width="160%" height="220%"><feGaussianBlur stdDeviation="2.4"/></filter></defs>' +
  '<path class="face" d="' + D + '"/>' +
  '<path class="glow" d="' + L + '" filter="url(#ng)" clip-path="url(#nc)"/>' +
  '<path class="glowline" d="' + L + '" clip-path="url(#nc)"/>' +
  '<path class="edge" d="' + D + '"/></svg>' +
  '<button class="chev" aria-label="Swap machine"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M7 10l5 4 5-4"/></svg></button>';

const links = ['none', 'on', 'on', 'on', 'none', 'on', 'on', 'none', 'none', 'warn', 'none', 'on'];

for (const f of ['frag-a.html', 'frag-c.html']) {
  const p = path.join(__dirname, f);
  let s = fs.readFileSync(p, 'utf8');
  let i = 0;
  s = s.replace(/<div class="tabs"[^>]*>([\s\S]*?)<\/div>/g, (m, inner) => {
    const link = links[i] || 'none';
    i++;
    const btns = inner
      .replace(/<svg class="sil"[\s\S]*?<\/svg>/, '')
      .replace(/<button class="chev"[\s\S]*?<\/button>/, '')
      .trimEnd();
    return '<div class="tabs" data-link="' + link + '">' + btns + sil + '</div>';
  });
  fs.writeFileSync(p, s);
  console.log(f, 'patched', i);
}

const cp = path.join(__dirname, 'base.css');
let css = fs.readFileSync(cp, 'utf8');
const start = css.indexOf('/* quick swap:');
const end = css.indexOf('/* brand dropdown */');
const block = `/* quick swap: a shallow lobe rolled into the bottom edge of the tab pill, right under Play */
.tabs{position:relative;width:174px;height:61px;flex:none;padding:0;border:0;background:none;border-radius:0}
.tabs .sil{position:absolute;inset:0;width:174px;height:61px;display:block;z-index:0}
.sil .face{fill:var(--nav-pill)}
.sil .edge{fill:none;stroke:var(--hairline);stroke-width:1}
.sil .glow{fill:none;stroke:var(--cyan);stroke-width:2.2;opacity:0;transition:opacity .18s}
.sil .glowline{fill:none;stroke:var(--cyan);stroke-width:1;opacity:0;transition:opacity .18s}
.tabs[data-link="on"] .glow{opacity:.4}
.tabs[data-link="on"] .glowline{opacity:.7}
.tabs[data-link="warn"] .glow{stroke:var(--amber);opacity:.4}
.tabs[data-link="warn"] .glowline{stroke:var(--amber);opacity:.7}
.tabs button{position:absolute;top:4px;height:36px;width:56px;border:0;background:none;color:var(--ink-2);font:600 13px/1 inherit;border-radius:18px;min-width:0;min-height:0;padding:0;z-index:2}
.tabs button:nth-of-type(1){left:3px}
.tabs button:nth-of-type(2){left:59px}
.tabs button:nth-of-type(3){left:115px}
.tabs button[aria-selected="true"]{background:var(--volt);color:var(--volt-ink)}
.tabs button.chev{left:53px;top:38px;width:68px;height:27px;border-radius:0 0 9px 9px;display:grid;place-items:center;color:rgba(255,255,255,.42);transition:color .18s;z-index:3}
.chev svg{width:22px;height:22px;transform:translateY(3px);filter:drop-shadow(0 1px 2px rgba(0,0,0,.7))}
.tabs[data-link="on"] .chev{color:var(--cyan);filter:drop-shadow(0 0 5px rgba(34,211,238,.75))}
.tabs[data-link="warn"] .chev{color:var(--amber)}
`;
css = css.slice(0, start) + block + css.slice(end);
css = css.replace(/\.bmenu\{position:absolute;z-index:7;top:\d+px/, '.bmenu{position:absolute;z-index:7;top:70px');
fs.writeFileSync(cp, css);
console.log('css patched');
