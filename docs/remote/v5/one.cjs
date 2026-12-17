const fs = require('fs');
const path = require('path');
const html = fs.readFileSync(path.join(__dirname, '..', 'mockups-v5.html'), 'utf8');
const css = fs.readFileSync(path.join(__dirname, 'base.css'), 'utf8');
const start = html.indexOf('<figure>');
const end = html.indexOf('</figure>') + 9;
const body = html.slice(start, end);
fs.writeFileSync(path.join(__dirname, 'head.html'), '<!doctype html><meta charset=utf-8><style>' + css + 'body{padding:10px}</style>' + body);
console.log('ok');
