#!/usr/bin/env node
// SPDX-FileCopyrightText: Cyberismo Ltd and contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Renders reports in workspaces that differ from the test content, and checks
// the text.
//
// The text of a report depends on the template, so assertion tests cannot check
// it. Some cases also need another workspace, for example one with two
// governance programmes. Each test case is a folder in tests/reportScenarios
// with:
//
// - scenario.json: {"report": {"name": ..., "cardKey": ...}, "expect": [...],
//   "reject": [...], "remove": [...]}. The rendered report must contain each
//   "expect" text and no "reject" text. "remove" (optional) lists card folders,
//   relative to "Test content", that the runner removes from the copy.
// - cards (optional): card folders that the runner adds under "Test content"
//   in a temporary copy of the module. A card folder that is already there
//   replaces the card.
//
// usage: node tests/run-report-scenarios.mjs [case ...]
// Requires the cyberismo CLI. Exits with 1 if a test fails.

import { execFileSync } from 'node:child_process';
import { cpSync, existsSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const moduleRoot = join(dirname(fileURLToPath(import.meta.url)), '..');
const casesFolder = join(moduleRoot, 'tests', 'reportScenarios');
const testContent = join('cardRoot', 'eucra_c6kff6l5', 'c');

const wanted = process.argv.slice(2);
const allCases = readdirSync(casesFolder, { withFileTypes: true })
  .filter((entry) => entry.isDirectory())
  .map((entry) => entry.name);
const unknown = wanted.filter((name) => !allCases.includes(name));
if (unknown.length > 0) {
  console.error(`Unknown test case: ${unknown.join(', ')}`);
  console.error(`Known test cases: ${allCases.join(', ')}`);
  process.exit(1);
}
const cases = allCases.filter((name) => wanted.length === 0 || wanted.includes(name));

let failed = 0;
for (const name of cases) {
  const folder = join(casesFolder, name);
  const scenario = JSON.parse(readFileSync(join(folder, 'scenario.json'), 'utf8'));
  const copy = mkdtempSync(join(tmpdir(), 'eucra-report-'));
  console.log(`\n${name}`);
  try {
    cpSync(moduleRoot, copy, {
      recursive: true,
      filter: (source) => !/[\\/](\.git|\.claude|node_modules)$/.test(source),
    });
    if (existsSync(join(folder, 'cards'))) {
      cpSync(join(folder, 'cards'), join(copy, testContent), { recursive: true });
    }
    for (const card of scenario.remove ?? []) {
      rmSync(join(copy, testContent, card), { recursive: true });
    }
    const parameters = join(copy, 'report-parameters.json');
    writeFileSync(parameters, JSON.stringify({ name: scenario.report.name, parameters: scenario.report }));
    let output;
    try {
      output = execFileSync('cyberismo', ['report', parameters, '-p', copy], {
        maxBuffer: 1 << 28,
        stdio: ['ignore', 'pipe', 'pipe'],
      }).toString();
    } catch (error) {
      console.log(`  FAIL  the report did not render: ${(error.stderr?.toString() || error.message).trim()}`);
      failed++;
      continue;
    }
    // A widget renders as an SVG image in base64. Add the text of each image
    // after it, as "[widget: ...]", so that a case can check the titles and the
    // values of the widgets.
    output = output.replace(/data:image\/svg\+xml;base64,([A-Za-z0-9+/=]+)/g, (image, data) => {
      const svg = Buffer.from(data, 'base64').toString('utf8');
      const texts = [...svg.matchAll(/<text[^>]*>([\s\S]*?)<\/text>/g)]
        .map((match) => match[1].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim())
        .filter(Boolean);
      return `${image} [widget: ${texts.join(' | ')}]`;
    });
    const problems = [
      ...(scenario.expect ?? []).filter((text) => !output.includes(text)).map((text) => `missing: ${text}`),
      ...(scenario.reject ?? []).filter((text) => output.includes(text)).map((text) => `unexpected: ${text}`),
    ];
    if (output.includes('{{')) problems.push('unexpected: {{');
    if (problems.length === 0) {
      console.log('  PASS');
    } else {
      for (const problem of problems) console.log(`  FAIL  ${problem}`);
      failed++;
    }
  } finally {
    rmSync(copy, { recursive: true, force: true });
  }
}

console.log(`\n${cases.length - failed} passed, ${failed} failed`);
process.exit(failed === 0 ? 0 : 1);
