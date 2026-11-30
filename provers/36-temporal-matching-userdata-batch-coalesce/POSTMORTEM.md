# Postmortem: Temporal Matching UserData Batch Coalescing Drop and Cache Divergence

## Target Slice

Source files inspected in temporalio/temporal: service/matching/matching_engine.go (applyUserDataUpdateBatch at lines 3473-3490) and service/matching/user_data_manager.go (refreshUserDataFromDB at lines 419-459). Upstream reference: issue #13133.

## Failure Mechanism

During partition ownership transfer overlap, two managers enqueue user data updates for the same root task queue within a single batch window. In applyUserDataUpdateBatch, updatesMap is keyed by update.taskQueue, so the later entry overwrites the earlier entry in the map before UpdateTaskQueueUserData runs. Only the winning payload is persisted, but both callers receive a nil error and advance their cached version to the new persisted version. When the superseded manager issues a subsequent CAS write using its diverged cache at that version, the CAS succeeds and overwrites the committed update.

## TLA+ and TLC2 Verification

The baseline spec MatchingBatchCoalesce models WriteM1, WriteM2Coalesce, FlushAndSharedAck, and SubsequentCAS against the invariant NoFalseAckAndCacheDivergence. TLC2 violated NoFalseAckAndCacheDivergence in 7 states generated (5 distinct states).

The fixed spec MatchingBatchCoalesceFixed rejects or chains superseded entries instead of returning a shared nil acknowledgment for an unpersisted payload. TLC2 reported Model checking completed. No error has been found across 4 states generated (4 distinct states).

## DISTRIB Verification

Running baseline.config.json through runAuditOnConfig returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold through runVerifyOnConfig returned APPROVED.
