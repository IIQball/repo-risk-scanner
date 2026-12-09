#!/usr/bin/env node
const { spawnSync } = require('node:child_process');
const { join } = require('node:path');

const windows = process.platform === 'win32';
const candidates = windows ? [['py', '-3'], ['python'], ['python3']] : [['python3'], ['python']];
const check = 'import sys; raise SystemExit(sys.version_info < (3, 9))';

for (const [python, ...flags] of candidates) {
  const probe = spawnSync(python, [...flags, '-I', '-c', check], { stdio: 'ignore' });
  if (probe.status !== 0) continue;

  const result = spawnSync(
    python,
    [...flags, '-I', join(__dirname, 'repo-risk-scanner.pyz'), ...process.argv.slice(2)],
    { stdio: 'inherit' },
  );
  if (result.error) console.error(result.error.message);
  process.exit(result.status ?? 1);
}

console.error('Python 3.9 or newer is required. Run the setup script included with the release.');
process.exit(1);
