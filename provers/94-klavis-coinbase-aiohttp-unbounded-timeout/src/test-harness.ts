import assert from 'node:assert/strict';
import { runCoinbaseRequest } from './model.ts';

const buggy = runCoinbaseRequest(25000, null);
assert.equal(buggy.outcome, 'HUNG_300S_DEFAULT', 'ClientSession without explicit timeout stalls on 300s aiohttp default');

const fixed = runCoinbaseRequest(25000, 1500);
assert.equal(fixed.outcome, 'BOUNDED_TIMEOUT', 'Explicit ClientTimeout bounds Coinbase MCP request');

console.log(JSON.stringify({ buggy, fixed }));
