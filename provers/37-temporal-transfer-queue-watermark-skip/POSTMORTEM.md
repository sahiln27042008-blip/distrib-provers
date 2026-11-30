# Postmortem: Temporal Transfer Queue Watermark Advancing Past Undispatched Tasks

## Target Slice

Source file inspected in temporalio/temporal: service/history/queues/convert.go (ToPersistenceQueueState at line 59 and FromPersistenceQueueState at line 131 for exclusiveReaderHighWatermark). Upstream reference: issue #12300.

## Failure Mechanism

When a history shard reloads or is re-acquired, exclusiveReaderHighWatermark.taskId can advance past persisted transfer tasks that were never dispatched to matching. Because subsequent queue scans only read at or above exclusiveReaderHighWatermark, any task ID below the watermark is never retried, stranding workflows in RUNNING state with PENDING_WORKFLOW_TASK_STATE_SCHEDULED.

## TLA+ and TLC2 Verification

The baseline spec TransferWatermark models DispatchTask and ShardReloadAdvanceBlind against NoSkippedUndispatchedTask. TLC2 violated NoSkippedUndispatchedTask in 4 states generated (4 distinct states).

The fixed spec TransferWatermarkFixed clamps exclusiveReaderHighWatermark to at most the lowest undispatched task ID on reload. TLC2 reported Model checking completed. No error has been found across 17 states generated (7 distinct states).

## DISTRIB Verification

Running baseline.config.json through runAuditOnConfig returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold through runVerifyOnConfig returned APPROVED.
