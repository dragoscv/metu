#!/usr/bin/env node
// gate:rename-display — the retired brand term must not appear as DISPLAY text anywhere new.
// Baseline is a ratchet: it may only SHRINK. Exit 1 on a NEW display occurrence.
import { readFileSync, existsSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { census } from './rename/census.mjs';
import { loadManifest } from './rename/manifest.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '..', '..');
const manifestFile = join(root, 'rename', 'codai-to-codwen.json');
const baselineFile = join(root, 'rename', 'codai-to-codwen.baseline.json');
if (!existsSync(manifestFile) || !existsSync(baselineFile)) {
  process.stderr.write('rename-display: manifest/baseline missing under rename/\n');
  process.exit(1);
}
const manifest = loadManifest(manifestFile);
const c = census(root, manifest);
const baseline = new Set(JSON.parse(readFileSync(baselineFile, 'utf8')).offenders || []);
const offenders = [];
const seen = new Set();
for (const o of c.occurrences) {
  if (o.class !== 'display') continue;
  const k = `${o.path}::${o.text}`;
  if (baseline.has(k) || seen.has(k)) continue;
  seen.add(k);
  offenders.push(o);
}
if (offenders.length) {
  process.stdout.write(
    `rename-display: ${offenders.length} NEW display occurrence(s) of "codai":\n` +
      offenders.slice(0, 40).map((o) => `  ${o.path}:${o.line}  ${o.text}`).join('\n') +
      (offenders.length > 40 ? `\n  ... and ${offenders.length - 40} more\n` : '\n') +
      'Use "Codwen", or (only for a genuine record) add the path to skipPaths in rename/codai-to-codwen.json.\n',
  );
  process.exit(1);
}
const live = new Set(c.occurrences.filter((o) => o.class === 'display').map((o) => `${o.path}::${o.text}`));
const resolved = [...baseline].filter((k) => !live.has(k));
process.stdout.write(`rename-display: ok (${live.size} baselined)${resolved.length ? ` - ${resolved.length} row(s) can be removed` : ''}\n`);
