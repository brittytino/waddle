import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { arrival, PLUGINS, rangeProblem, scoreOf, trend } from './src/engine.js';

test('every item weighs the same', () => {
  assert.deepEqual(scoreOf({ habits: [true, true, false], water: true, sleep: false }), { score: 60, left: 2 });
  assert.equal(scoreOf({ habits: [], water: true, sleep: true }).score, 100);
});
test('a rest day only asks for water and sleep', () => {
  assert.deepEqual(scoreOf({ habits: [false, false], water: true, sleep: true, rest: true }), { score: 100, left: 0 });
});
test('trend and arrival', () => {
  const line = trend([80, 79.9, 79.8, 79.7]);
  assert.ok(Math.abs(line.slope + 0.1) < 1e-9);
  assert.ok([10, 11].includes(arrival(line, 3, 78.7)));
  assert.equal(arrival(line, 3, 90), 0);
  assert.equal(arrival(trend([80, 80.2, 80.4]), 2, 70), null);
  assert.ok([10, 11].includes(arrival(trend([60, 60.1, 60.2]), 2, 61.2, true)));
  assert.equal(arrival(trend([60, 59.9, 59.8]), 2, 61, true), null);
});
test('any sensible pair of weights works', () => {
  assert.equal(rangeProblem({ from: 160, to: 95, unit: 'kg' }), null);
  assert.equal(rangeProblem({ from: 400, to: 210, unit: 'lb' }), null);
  assert.equal(rangeProblem({ from: 58, to: 68, unit: 'kg' }), null);
  assert.match(rangeProblem({ from: 70, to: 70, unit: 'kg' }), /same/);
  assert.match(rangeProblem({ from: 0, to: 0, unit: 'kg' }), /30 to 300/);
});
test('the demo only offers plugins that exist in the app', () => {
  const app = readFileSync(new URL('../lib/core/plugins.dart', import.meta.url), 'utf8');
  for (const p of PLUGINS) {
    const start = app.indexOf(`Plugin('${p.name}'`);
    assert.ok(start > 0, p.name);
    const block = app.slice(start, app.indexOf('\n    ]),', start));
    for (const item of p.items) assert.ok(block.includes(`'${item}'`), `${p.name}: ${item}`);
  }
  assert.equal(app.match(/^ {4}Plugin\('/gm).length, 12, 'the page says twelve plugins');
});
