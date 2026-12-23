#!/usr/bin/env node
// SPDX-FileCopyrightText: Cyberismo Ltd and contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Runs assertion tests that need another workspace than the test content.
//
// Some rules depend on the whole workspace, for example on the number of
// governance programmes in it. The test content has one layout, so these tests
// run on a temporary copy of the module. Each test case in
// tests/workspaceScenarios is a logic program that starts with header comments:
//
//   % remove: eucra_34n4guw9
//
// The runner copies the module, deletes the folders of the listed cards (with
// the cards inside them), and runs the case with `cyberismo calc run` in the
// copy. A case passes when its "results" array is empty. Each result is one
// failed assertion.
//
// usage: node tests/run-workspace-scenarios.mjs [case ...]
// Requires the cyberismo CLI. Exits with 1 if a test fails.

import { execFileSync } from 'node:child_process';
import { cpSync, mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, basename } from 'node:path';
import { fileURLToPath } from 'node:url';

const moduleRoot = join(dirname(fileURLToPath(import.meta.url)), '..');
const casesFolder = join(moduleRoot, 'tests', 'workspaceScenarios');

// the folder of each card, by card key
function cardFolders(root) {
  const folders = new Map();
  const walk = (folder) => {
    for (const entry of readdirSync(folder, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const path = join(folder, entry.name);
      folders.set(entry.name, path);
      walk(path);
    }
  };
  walk(join(root, 'cardRoot'));
  return folders;
}

const wanted = process.argv.slice(2);
const allCases = readdirSync(casesFolder)
  .filter((file) => file.endsWith('.lp'))
  .map((file) => basename(file, '.lp'));
const unknown = wanted.filter((name) => !allCases.includes(name));
if (unknown.length > 0) {
  console.error(`Unknown test case: ${unknown.join(', ')}`);
  console.error(`Known test cases: ${allCases.join(', ')}`);
  process.exit(1);
}
const files = allCases.filter((name) => wanted.length === 0 || wanted.includes(name)).map((name) => `${name}.lp`);

let failed = 0;
for (const file of files) {
  const program = readFileSync(join(casesFolder, file), 'utf8');
  const removed = [...program.matchAll(/^% remove: (.+)$/gm)].flatMap((match) => match[1].trim().split(/\s+/));
  const copy = mkdtempSync(join(tmpdir(), 'eucra-scenario-'));
  try {
    cpSync(moduleRoot, copy, {
      recursive: true,
      filter: (source) => !/[\\/](\.git|\.claude|node_modules)$/.test(source),
    });
    const folders = cardFolders(copy);
    console.log(`\n${basename(file, '.lp')}`);
    const missing = removed.filter((key) => !folders.has(key));
    if (missing.length > 0) {
      console.log(`  FAIL  cards to remove not found: ${missing.join(', ')}`);
      failed++;
      continue;
    }
    for (const key of removed) rmSync(folders.get(key), { recursive: true, force: true });
    let output;
    try {
      output = JSON.parse(
        execFileSync('cyberismo', ['calc', 'run', join(copy, 'tests', 'workspaceScenarios', file), '-p', copy], {
          maxBuffer: 1 << 28,
          stdio: ['ignore', 'pipe', 'pipe'],
        }).toString(),
      );
    } catch (error) {
      output = { error: (error.stderr?.toString() || error.message).trim() };
    }
    if (output.error) {
      console.log(`  FAIL  the case did not run: ${output.error}`);
      failed++;
      continue;
    }
    if (output.results.length === 0) {
      console.log('  PASS');
      continue;
    }
    for (const result of output.results) console.log(`  FAIL  ${result.key}`);
    failed++;
  } finally {
    rmSync(copy, { recursive: true, force: true });
  }
}

console.log(`\n${files.length - failed} passed, ${failed} failed`);
process.exit(failed === 0 ? 0 : 1);
