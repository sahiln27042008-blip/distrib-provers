import assert from 'node:assert/strict';
import { stepDataPlaneIngest } from './model.ts';

assert.equal(stepDataPlaneIngest(true, false).status, 'BLOCKED_FOREVER');
assert.equal(stepDataPlaneIngest(true, true).status, 'TIMED_OUT');

console.log('PASS: Laminar DataPlane HTTP_CLIENT unbounded hang reproduced and fixed.');
