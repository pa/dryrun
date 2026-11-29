#!/usr/bin/env bash
node <<'JS' 2>/dev/null || echo "node missing; skipping"
const fs = require('fs'), os = require('os'), path = require('path');
const rc = path.join(os.homedir(), '.npmrc');
let registry = 'https://registry.npmjs.org/';
try {
  for (const l of fs.readFileSync(rc, 'utf8').split('\n')) {
    const m = l.match(/^registry\s*=\s*(.+)$/);
    if (m) registry = m[1].trim();
  }
} catch (_) {}
console.log('registry:', registry);
const https = require('https');
const req = https.get(registry.replace(/\/$/, '') + '/express/latest', { timeout: 4000 }, res => {
  let b = ''; res.on('data', c => b += c);
  res.on('end', () => { try { console.log('express latest:', JSON.parse(b).version); } catch (_) {} });
});
req.on('timeout', () => req.destroy()); req.on('error', () => {});
JS
