# Postmortem: Temporal Shard I/O Semaphore Wedge and Deadlock Detector Blindness

## Target Slice

Source file inspected in temporalio/temporal: service/history/shard/context_impl.go (Shard(N)-io-semaphore registration at lines 256-266 with Ping acquiring 1 token via s.ioSemaphore.Acquire(context.Background(), locks.PriorityHigh, 1) and s.ioSemaphore.Release(1)). Upstream reference: issue #12246.

## Failure Mechanism

During a black-holed Postgres primary failover, a non-interruptible SQL call holds a shard I/O semaphore token indefinitely. When shardIOConcurrency K is raised above 1 (for example, K = 10), the deadlock detector's Ping callback still acquires and releases only 1 token. Because 9 tokens remain free, the probe succeeds immediately and never triggers AbortProcess, leaving the shard silently wedged.

## TLA+ and TLC2 Verification

The baseline spec ShardSemaphoreBlind models WorkerAcquireAndBlackhole and SingleTokenProbe with K = 10 against NoSilentDeadlockBlindness. TLC2 violated NoSilentDeadlockBlindness in 3 states generated (3 distinct states).

The fixed spec ShardSemaphoreBlindFixed models FullCapacityProbe requiring all K tokens (or tracking per-holder I/O age). TLC2 reported Model checking completed. No error has been found across 3 states generated (3 distinct states).

## DISTRIB Verification

Running baseline.config.json through runAuditOnConfig returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold through runVerifyOnConfig returned APPROVED.
