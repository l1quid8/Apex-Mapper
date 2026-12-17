const fs = require('fs');
const path = require('path');
const dir = __dirname;
const parts = ['a', 'b', 'c'].map((k) => {
  const file = path.join(dir, 'frag-' + k + '.html');
  return fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '<!-- missing ' + file + ' -->';
});
const head = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Apex Mapper · phone remote · V5</title>
<link rel="stylesheet" href="v5/base.css">
</head>
<body>
<h1 style="flex-basis:100%;font:700 15px/1.3 inherit;color:#8C98AA;letter-spacing:.04em">V5 · native header, swap lobe molded under Play, brand menu for setup</h1>
`;
fs.writeFileSync(path.join(dir, '..', 'mockups-v5.html'), head + parts.join('\n') + '\n</body>\n</html>\n');
console.log('wrote docs/remote/mockups-v5.html');
