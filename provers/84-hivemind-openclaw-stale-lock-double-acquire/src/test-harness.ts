import assert from 'node:assert';
import { run } from './model.ts';
assert.deepStrictEqual(run(false), ['A', 'B']);
assert.deepStrictEqual(run(true), ['A']);
console.log('ok: buggy lets both workers hold the lock, fixed lets one');
