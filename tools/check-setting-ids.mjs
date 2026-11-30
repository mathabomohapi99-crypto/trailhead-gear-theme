// Compares the setting ids SAVED in templates/*.json with the ids each block's schema defines.
// Theme Check does not notice a renamed id; this does.
import fs from 'node:fs';
import path from 'node:path';

const schemaOf = (file) => {
  const m = fs.readFileSync(file, 'utf8').match(/\{%-?\s*schema\s*-?%\}([\s\S]*?)\{%-?\s*endschema\s*-?%\}/);
  return m ? JSON.parse(m[1]) : null;
};
const ids = {};
for (const f of fs.readdirSync('blocks')) {
  const s = schemaOf(path.join('blocks', f));
  if (s) ids[f.replace('.liquid', '')] = new Set((s.settings || []).map((x) => x.id));
}
let bad = 0;
const walk = (blocks) => {
  for (const b of Object.values(blocks || {})) {
    if (ids[b.type]) for (const k of Object.keys(b.settings || {})) if (!ids[b.type].has(k)) { console.log('MISSING setting id "' + k + '" on block type "' + b.type + '"'); bad++; }
    walk(b.blocks);
  }
};
for (const f of fs.readdirSync('templates')) {
  if (!f.endsWith('.json')) continue;
  const t = JSON.parse(fs.readFileSync(path.join('templates', f), 'utf8').replace(/\/\*[\s\S]*?\*\//g, ''));
  for (const s of Object.values(t.sections || {})) walk(s.blocks);
}
console.log(bad === 0 ? 'OK: every saved setting id still exists.' : bad + ' saved setting id(s) no longer exist.');
process.exit(bad === 0 ? 0 : 1);