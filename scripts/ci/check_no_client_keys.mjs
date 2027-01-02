#!/usr/bin/env node
// Fails when an AI provider key reaches the client (P1-006). Prints locations only.
//   check_no_client_keys.mjs [--root DIR]      scan source and build config
//   check_no_client_keys.mjs --binary PATH...  scan extracted build output
import { readdirSync, readFileSync, statSync, existsSync } from 'node:fs';
import path from 'node:path';

const SYMBOL = /groq_?api_?key|hugging_?face_?token|stability_?ai_?key|replicate_?api_?key|leonardo_?api_?key/i;
// Leonardo keys are plain UUIDs, so only the symbol check covers them.
const KEYS = {
  groq: /(?<![A-Za-z0-9])gsk_[A-Za-z0-9]{40,}/,
  huggingface: /(?<![A-Za-z0-9_])hf_[A-Za-z0-9]{30,}/,
  replicate: /(?<![A-Za-z0-9_])r8_[A-Za-z0-9]{30,}/,
  'stability/openai': /(?<![A-Za-z0-9_-])sk-[A-Za-z0-9]{40,}/,
};
const SOURCE = ['lib', '.github/workflows', 'scripts/build_stable_apk.sh', 'android/app/build.gradle', 'android/app/build.gradle.kts'];

function* files(p) {
  if (statSync(p).isDirectory()) for (const e of readdirSync(p)) yield* files(path.join(p, e));
  else yield p;
}

const args = process.argv.slice(2);
const hits = [];
if (args[0] === '--binary') {
  if (args.length < 2) { console.error('--binary needs a path'); process.exit(2); }
  for (const target of args.slice(1)) {
    for (const f of files(target)) {
      const buf = readFileSync(f);
      // Dart stores some strings as UTF-16.
      const views = [buf.toString('latin1'), buf.toString('utf16le'), buf.subarray(1).toString('utf16le')];
      for (const [name, re] of Object.entries(KEYS)) if (views.some((v) => re.test(v))) hits.push(`${f}: ${name} key`);
    }
  }
} else {
  const root = args[0] === '--root' ? args[1] : '.';
  for (const s of SOURCE) {
    const target = path.join(root, s);
    if (!existsSync(target)) continue;
    for (const f of files(target)) {
      readFileSync(f, 'utf8').split('\n').forEach((line, i) => {
        if (SYMBOL.test(line)) hits.push(`${path.relative(root, f)}:${i + 1}: provider key symbol`);
      });
    }
  }
}
if (hits.length) { console.error(hits.join('\n')); process.exit(1); }
console.log('check_no_client_keys: clean');
