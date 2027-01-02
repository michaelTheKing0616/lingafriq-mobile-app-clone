// P1-005: rotation calendar and reminder dry run.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, mkdtempSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { parseCalendar, dueIssues } from '../../scripts/security/rotation_due.mjs';

const calendar = readFileSync('docs/security/ROTATION_CALENDAR.md', 'utf8');
const fixture = `| Secret | Owner | Interval | Next due |
|---|---|---|---|
| Alpha | Tope | 90 days | 2027-03-01 |
| Beta | Tope | 90 days | 2027-03-02 |
| Gamma | Tope | 90 days | 2027-03-03 |
`;

test('every checklist secret has an owner, 90-day interval and due date', () => {
  const rows = parseCalendar(calendar);
  const checklist = readFileSync('docs/security/REVOCATION_CHECKLIST.md', 'utf8')
    .split('\n').filter((l) => l.startsWith('| [')).map((l) => l.split('|')[2].trim());
  assert.ok(checklist.length >= 7);
  for (const name of checklist) assert.ok(rows.some((r) => r.secret === name), name);
  for (const r of rows) {
    assert.ok(r.owner);
    assert.equal(r.intervalDays, 90);
    assert.match(r.due, /^\d{4}-\d{2}-\d{2}$/);
  }
});

test('one issue per due secret and none for the rest', () => {
  const issues = dueIssues(parseCalendar(fixture), '2027-03-02', []);
  assert.deepEqual(issues.map((i) => i.title), ['Rotate secret: Alpha (due 2027-03-01)', 'Rotate secret: Beta (due 2027-03-02)']);
});

test('an existing issue is not opened twice', () => {
  const issues = dueIssues(parseCalendar(fixture), '2027-03-02', ['Rotate secret: Alpha (due 2027-03-01)']);
  assert.equal(issues.length, 1);
});

test('a malformed row or date fails loudly', () => {
  assert.throws(() => parseCalendar(fixture.replace('2027-03-01', 'soon')));
  assert.throws(() => parseCalendar('nothing here'));
  assert.throws(() => dueIssues(parseCalendar(fixture), 'today', []));
});

test('workflow dry run prints due issues and creates none', () => {
  const file = path.join(mkdtempSync(path.join(tmpdir(), 'rot-')), 'cal.md');
  writeFileSync(file, fixture);
  const r = spawnSync('node', ['scripts/security/rotation_due.mjs', '--calendar', file, '--today', '2027-03-01', '--dry-run'], { encoding: 'utf8' });
  assert.equal(r.status, 0, r.stderr);
  assert.equal(r.stdout.trim(), 'Rotate secret: Alpha (due 2027-03-01)');
  assert.match(readFileSync('.github/workflows/rotation-reminder.yml', 'utf8'), /rotation_due\.mjs/);
});
