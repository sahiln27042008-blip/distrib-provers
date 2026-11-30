# Postmortem: Temporal Matching periodicSync Phase-Locking Into Metastable QPS Bursts

## Target Slice

Source files inspected in temporalio/temporal: service/matching/fair_backlog_manager.go (periodicSync at lines 217-234, using backoff.Jitter(c.config.UpdateAckInterval(), 0.1) at line 222) and service/matching/pri_backlog_manager.go (lines 209-214). Upstream reference: issue #12538.

## Failure Mechanism

When thousands of task queue partitions load or retry simultaneously after a database drop or mass ownership transfer, an unjittered periodicSync loop reschedules every partition at the exact same fixed UpdateAckInterval (1 minute). Every partition remains phase-locked indefinitely, producing sub-second ResourceExhausted bursts against matching.persistenceMaxQPS on each interval even when average QPS is well below the limit.

## TLA+ and TLC2 Verification

The baseline spec PeriodicSyncPhaseLock models StepUnjittered starting from synchronized ticks (tickP1 = 1, tickP2 = 1) against BurstWithinBudget. TLC2 violated BurstWithinBudget in 2 states generated (2 distinct states).

The fixed spec PeriodicSyncPhaseLockFixed models jittered initial and recurring offsets (matching backoff.Jitter(UpdateAckInterval, 0.1)). TLC2 reported Model checking completed. No error has been found across 3 states generated (3 distinct states).

## DISTRIB Verification

Running baseline.config.json through runAuditOnConfig returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold through runVerifyOnConfig returned APPROVED.
