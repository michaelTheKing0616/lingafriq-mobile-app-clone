// P1-001: history purge on a throwaway fixture repository.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';

const script = path.resolve('scripts/security/purge_history.sh');
const has = (cmd, args) => spawnSync(cmd, args, { stdio: 'ignore' }).status === 0;
const git = (cwd, ...a) => execFileSync('git', ['-c', 'user.name=t', '-c', 'user.email=t@t.invalid', ...a], { cwd, encoding: 'utf8' });
const run = (...a) => spawnSync('bash', [script, ...a], { encoding: 'utf8' });

const purged = ['sample.json', 'src/services/x-firebase-adminsdk-1.json', 'AuthKey_ABC.p8', '.env', 'admin/.env', 'android/app/google-services.json', 'GoogleService-Info.plist'];
const kept = ['README.md', 'evidence.sample.json', '.env.example', 'GoogleService-Info.plist.example'];

function fixture() {
  const dir = mkdtempSync(path.join(tmpdir(), 'purge-'));
  const work = path.join(dir, 'work');
  mkdirSync(work);
  git(work, 'init', '-q', '-b', 'main');
  for (const f of [...purged, ...kept]) {
    mkdirSync(path.dirname(path.join(work, f)), { recursive: true });
    writeFileSync(path.join(work, f), `content of ${f}\n`);
  }
  git(work, 'add', '-f', '.');
  git(work, 'commit', '-qm', 'add');
  git(work, 'rm', '-q', ...purged);
  git(work, 'commit', '-qm', 'remove');
  const mirror = path.join(dir, 'mirror.git');
  git(dir, 'clone', '-q', '--mirror', work, mirror);
  return { dir, work, mirror };
}
const history = (repo) => git(repo, 'log', '--all', '--format=', '--name-only').split('\n').filter(Boolean);

test('dry run lists every matched blob and rewrites nothing', () => {
  const { mirror } = fixture();
  const before = git(mirror, 'rev-parse', 'HEAD');
  const r = run('--repo', mirror, '--dry-run');
  assert.equal(r.status, 0, r.stderr);
  for (const f of purged) assert.match(r.stdout, new RegExp(`[0-9a-f]{40} ${f.replace('.', '\\.')}$`, 'm'));
  for (const f of kept) assert.ok(!r.stdout.includes(f), f);
  assert.equal(git(mirror, 'rev-parse', 'HEAD'), before);
});

test('apply without --confirm-backup exits 2 and rewrites nothing', () => {
  const { mirror } = fixture();
  const before = git(mirror, 'rev-parse', 'HEAD');
  assert.equal(run('--repo', mirror, '--apply').status, 2);
  assert.equal(git(mirror, 'rev-parse', 'HEAD'), before);
});

test('apply refuses a working checkout', () => {
  const { work } = fixture();
  assert.equal(run('--repo', work, '--apply', '--confirm-backup').status, 2);
});

test('apply removes the paths from all history and keeps the rest', { skip: !has('git', ['filter-repo', '--version']) }, () => {
  const { mirror } = fixture();
  const r = run('--repo', mirror, '--apply', '--confirm-backup');
  assert.equal(r.status, 0, r.stderr);
  assert.deepEqual(history(mirror).sort(), [...kept].sort());
});

test('gitleaks finds nothing after apply', { skip: !(has('gitleaks', ['version']) && has('git', ['filter-repo', '--version'])) }, () => {
  const { dir, work } = fixture();
  const body = execFileSync('openssl', ['genrsa', '2048'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
  writeFileSync(path.join(work, 'AuthKey_XYZ.p8'), body);
  writeFileSync(path.join(work, 'options.dart'), `const k = '${'AI' + 'za'}${'SyB3dE6gH9jK2mN5pQ8rS1tU4vW7xY0zAbC'}';\n`);
  git(work, 'add', '.');
  git(work, 'commit', '-qm', 'leak');
  const mirror = path.join(dir, 'm2.git');
  git(dir, 'clone', '-q', '--mirror', work, mirror);
  const scan = () => spawnSync('gitleaks', ['git', mirror, '--redact', '--no-banner'], { encoding: 'utf8' }).status;
  assert.equal(scan(), 1);
  assert.equal(run('--repo', mirror, '--apply', '--confirm-backup').status, 0);
  assert.equal(scan(), 0);
  assert.match(git(mirror, 'show', 'HEAD:options.dart'), /REDACTED/);
});

test('revocation checklist covers every exposed secret', () => {
  const text = readFileSync('docs/security/REVOCATION_CHECKLIST.md', 'utf8');
  assert.match(text, /EXT-21/);
  for (const name of ['Firebase service account', 'Apple .p8', 'Groq', 'Hugging Face', 'Stability', 'Replicate', 'Leonardo']) {
    const row = text.split('\n').find((l) => /^\| \[[ xX]\] \|/.test(l) && l.includes(name));
    assert.ok(row, name);
    const cells = row.split('|').slice(1, -1).map((c) => c.trim());
    assert.ok(cells.slice(1, 5).every(Boolean), name);
  }
});
