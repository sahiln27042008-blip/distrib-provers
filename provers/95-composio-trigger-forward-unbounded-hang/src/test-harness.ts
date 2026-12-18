import assert from 'node:assert/strict';
import { runTriggerForward } from './model.ts';

const buggy = runTriggerForward(25000, null);
assert.equal(buggy.outcome, 'HUNG', 'Unbounded trigger forward fetch must hang on stalled target');

const fixed = runTriggerForward(25000, 1500);
assert.equal(fixed.outcome, 'BOUNDED_TIMEOUT', 'Bounded trigger forward fetch must fail fast');

console.log(JSON.stringify({ buggy, fixed }));
