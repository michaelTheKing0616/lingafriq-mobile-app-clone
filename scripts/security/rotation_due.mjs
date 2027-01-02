#!/usr/bin/env node
// Opens one GitHub issue per secret in ROTATION_CALENDAR.md that is due.
// Usage: rotation_due.mjs [--calendar FILE] [--today YYYY-MM-DD] [--dry-run]
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';

function isoDate(value) {
  const d = new Date(`${value}T00:00:00Z`);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value) || Number.isNaN(d.getTime()) || d.toISOString().slice(0, 10) !== value) {
    throw new Error(`Not a date: ${value}`);
  }
  return value;
}

/** Parses the calendar table. Throws on a malformed row or an empty table. */
export function parseCalendar(text) {
  const rows = [];
  let inTable = false;
  for (const line of text.split('\n')) {
    if (/^\|\s*Secret\s*\|/.test(line)) { inTable = true; continue; }
    if (!inTable) continue;
    if (!line.startsWith('|')) break;
    if (/^\|[\s|:-]+\|?$/.test(line.trim())) continue;
    const [secret, owner, interval, due] = line.split('|').slice(1, -1).map((c) => c.trim());
    const days = /^(\d+) days$/.exec(interval ?? '');
    if (!secret || !owner || !days) throw new Error(`Malformed calendar row: ${line}`);
    rows.push({ secret, owner, intervalDays: Number(days[1]), due: isoDate(due ?? '') });
  }
  if (rows.length === 0) throw new Error('Calendar has no rows');
  return rows;
}

/** Returns the issues to open on `today`, skipping titles that already exist. */
export function dueIssues(rows, today, existingTitles) {
  isoDate(today);
  const seen = new Set(existingTitles);
  return rows
    .filter((r) => r.due <= today)
    .map((r) => ({
      title: `Rotate secret: ${r.secret} (due ${r.due})`,
      body: `Owner: ${r.owner}. Create a new key, deploy it, revoke the old one, then move the date in docs/security/ROTATION_CALENDAR.md forward ${r.intervalDays} days. Do not paste key values here.`,
    }))
    .filter((i) => !seen.has(i.title));
}

const gh = (...args) => execFileSync('gh', args, { encoding: 'utf8' });

function main() {
  const { values } = parseArgs({
    options: {
      calendar: { type: 'string', default: 'docs/security/ROTATION_CALENDAR.md' },
      today: { type: 'string', default: new Date().toISOString().slice(0, 10) },
      'dry-run': { type: 'boolean', default: false },
    },
  });
  const rows = parseCalendar(readFileSync(values.calendar, 'utf8'));
  const due = dueIssues(rows, values.today, []);
  if (values['dry-run']) { for (const i of due) console.log(i.title); return; }
  if (due.length === 0) { console.log('No secrets due'); return; }
  const existing = JSON.parse(gh('issue', 'list', '--state', 'all', '--limit', '1000', '--search', 'Rotate secret in:title', '--json', 'title'));
  for (const i of dueIssues(rows, values.today, existing.map((e) => e.title))) {
    console.log(gh('issue', 'create', '--title', i.title, '--body', i.body).trim());
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
