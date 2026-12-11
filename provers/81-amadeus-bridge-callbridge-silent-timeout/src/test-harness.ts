import assert from 'node:assert/strict';
import { stepDeliverOrder, type RelayerState } from './model.ts';

function runScenario(fixed: boolean): RelayerState {
  const state: RelayerState = {
    queue: new Set([42]),
    finalizedOnAmadeus: new Set(),
    droppedOrders: new Set(),
  };

  // Upstream ex/lib/api/api_tx.ex:127 response when tx is not finalized in 6s
  const timeoutResp = {
    error: 'timeout',
    hash: '5Kd3MockTxHash',
    receipt: null,
  };

  stepDeliverOrder(state, 42, timeoutResp, false, fixed);
  return state;
}

const buggy = runScenario(false);
assert.equal(buggy.queue.has(42), false, 'Buggy relayer deletes order from queue on timeout');
assert.equal(buggy.droppedOrders.has(42), true, 'Buggy relayer silently drops unfinalized order');

const fixed = runScenario(true);
assert.equal(fixed.queue.has(42), true, 'Fixed relayer keeps order in queue for retry on timeout');
assert.equal(fixed.droppedOrders.has(42), false, 'Fixed relayer has zero silently dropped orders');

console.log('PASS: Buggy drops order #42 on HTTP 200 timeout; Fixed retains #42 for retry.');
