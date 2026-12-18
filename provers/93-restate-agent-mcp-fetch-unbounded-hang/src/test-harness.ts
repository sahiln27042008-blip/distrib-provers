import assert from 'node:assert/strict';
import { runNoRedirectFetch } from './model.ts';

const buggy = runNoRedirectFetch(25000, null);
assert.equal(buggy.outcome, 'HUNG', 'Unbounded noRedirectFetch must hang on stalled MCP server');

const fixed = runNoRedirectFetch(25000, 1500);
assert.equal(fixed.outcome, 'BOUNDED_TIMEOUT', 'Bounded noRedirectFetch must fail fast with TimeoutError');

console.log(JSON.stringify({ buggy, fixed }));
