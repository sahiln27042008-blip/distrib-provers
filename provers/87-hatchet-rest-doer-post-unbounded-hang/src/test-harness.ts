import assert from 'node:assert/strict';
import { stepRestMutation } from './model.ts';

const buggy = stepRestMutation('POST', true, false);
assert.equal(buggy.phase, 'WAITING', 'Buggy POST hangs unboundedly on packet drop');

const fixed = stepRestMutation('POST', true, true);
assert.equal(fixed.phase, 'TIMED_OUT', 'Fixed POST fails boundedly on packet drop');

console.log('PASS: Hatchet RestDoer POST unbounded hang reproduced and fixed.');
