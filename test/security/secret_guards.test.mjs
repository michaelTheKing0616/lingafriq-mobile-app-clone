// P1-003 and P1-006: seeded violations must fail the guards.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { randomBytes } from 'node:crypto';
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';

const guard = path.resolve('scripts/ci/check_no_client_keys.mjs');
const hygiene = path.resolve('scripts/secrets-hygiene-check.mjs');
const tmp = () => mkdtempSync(path.join(tmpdir(), 'guard-'));
const run = (script, args, cwd) => spawnSync('node', [script, ...args], { cwd, encoding: 'utf8' });
const body = (n) => 'aB3dE6gH9jK2'.repeat(10).slice(0, n);

test('guard passes on this repository', () => {
  const r = run(guard, []);
  assert.equal(r.status, 0, r.stderr);
});

for (const symbol of ['GROQ_API_KEY', 'HUGGINGFACE_TOKEN', 'STABILITY_AI_KEY', 'REPLICATE_API_KEY', 'LEONARDO_API_KEY', 'groqApiKey']) {
  test(`guard fails when ${symbol} returns under lib/`, () => {
    const root = tmp();
    mkdirSync(path.join(root, 'lib'));
    writeFileSync(path.join(root, 'lib/a.dart'), `const ${symbol} = '';\n`);
    const r = run(guard, ['--root', root]);
    assert.equal(r.status, 1);
    assert.match(r.stderr, /lib\/a\.dart:1/);
  });
}

test('guard fails when a workflow defines a provider key', () => {
  const root = tmp();
  mkdirSync(path.join(root, '.github/workflows'), { recursive: true });
  writeFileSync(path.join(root, '.github/workflows/b.yml'), 'run: flutter build apk --dart-define=GROQ_API_KEY=x\n');
  assert.match(run(guard, ['--root', root]).stderr, /b\.yml:1/);
});

for (const [prefix, n] of [['gsk', 52], ['hf', 34], ['r8', 37], ['sk', 48]]) {
  test(`binary scan finds a ${prefix} key and never prints it`, () => {
    const dir = tmp();
    const key = prefix + (prefix === 'sk' ? '-' : '_') + body(n);
    writeFileSync(path.join(dir, 'libapp.so'), Buffer.concat([Buffer.from([0, 1, 2]), Buffer.from(key), Buffer.from([0])]));
    const r = run(guard, ['--binary', dir]);
    assert.equal(r.status, 1);
    assert.match(r.stderr, /libapp\.so/);
    assert.ok(!r.stderr.includes(key));
  });
}

test('binary scan passes on clean output and fails on a missing path', () => {
  const dir = tmp();
  writeFileSync(path.join(dir, 'libapp.so'), 'task-management risk-free hf_short');
  assert.equal(run(guard, ['--binary', dir]).status, 0);
  assert.notEqual(run(guard, ['--binary', path.join(dir, 'none')]).status, 0);
});

test('hygiene check fails on a seeded violation', () => {
  const root = tmp();
  execFileSync('git', ['init', '-q'], { cwd: root });
  writeFileSync(path.join(root, 'config.ini'), `api_key=${body(30)}\n`);
  execFileSync('git', ['add', '.'], { cwd: root });
  const r = run(hygiene, ['--strict'], root);
  assert.equal(r.status, 1);
  assert.ok(!r.stderr.includes(body(30)));
});

test('secrets-scan workflow runs both guards on pull requests', () => {
  const wf = readFileSync('.github/workflows/secrets-scan.yml', 'utf8');
  for (const s of ['pull_request', 'secrets-hygiene-check.mjs --strict', 'check_no_client_keys.mjs', 'gitleaks']) assert.ok(wf.includes(s), s);
  assert.ok(!wf.includes('continue-on-error'));
});

const hasGitleaks = spawnSync('gitleaks', ['version']).status === 0;
test('gitleaks with the repo config rejects a seeded private key', { skip: !hasGitleaks }, () => {
  const root = tmp();
  const git = (...a) => execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@t.invalid', ...a], { cwd: root });
  git('init', '-q');
  mkdirSync(path.join(root, 'lib'));
  writeFileSync(path.join(root, 'lib/k.pem'), execFileSync('openssl', ['genrsa', '2048'], { stdio: ['ignore', 'pipe', 'ignore'] }));
  git('add', '.');
  const r = spawnSync('gitleaks', ['git', '--pre-commit', '--staged', '--redact', '--no-banner', '-c', path.resolve('.gitleaks.toml')], { cwd: root });
  assert.equal(r.status, 1);
});

test('gitleaks with the repo config finds AI provider keys', { skip: !hasGitleaks }, () => {
  const dir = tmp();
  const rnd = (n) => randomBytes(n).toString('base64').replace(/[^A-Za-z0-9]/g, '').slice(0, n);
  for (const p of ['gsk_', 'r8_', 'sk-']) writeFileSync(path.join(dir, `${p.slice(0, 2)}.dart`), `const a = '${p}${rnd(48)}';\n`);
  const report = path.join(tmp(), 'r.json');
  spawnSync('gitleaks', ['dir', dir, '--redact', '--no-banner', '-c', path.resolve('.gitleaks.toml'), '-f', 'json', '-r', report]);
  const ids = JSON.parse(readFileSync(report, 'utf8')).map((f) => f.RuleID).sort();
  assert.deepEqual(ids, ['groq-api-key', 'replicate-api-token', 'stability-api-key']);
});

test('the installed git hook runs gitleaks', () => {
  assert.match(readFileSync('.githooks/pre-commit', 'utf8'), /gitleaks git --pre-commit --staged/);
});
