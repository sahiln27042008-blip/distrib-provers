# Postmortem: Temporal Durable WorkflowTaskTimeout Exhausting Error Budget Into DLQ

## Target Slice

Source files inspected in temporalio/temporal: service/history/queues/executable.go (HandleErr at lines 595-697, unexpectedErrorAttempts++ at line 643, and maxUnexpectedErrorAttempts DLQ check at lines 684-694) and service/history/timer_queue_active_task_executor.go (executeWorkflowTaskTimeoutTask at line 382). Upstream reference: issue #12962.

## Failure Mechanism

During a Postgres outage such as disk-full (53100) or PgBouncer failure (08P01), SQL errors from AppendHistoryNodes map to serviceerror.Unavailable. Because HandleErr does not classify this as an expected retryable error, each retry increments unexpectedErrorAttempts. After 70 attempts, executableImpl marks the task with ErrTerminalTaskFailure and moves the durable WorkflowTaskTimeoutTask into the terminal DLQ, leaving the workflow task without a timeout driver even after the database recovers.

## TLA+ and TLC2 Verification

The baseline spec WorkflowTimeoutDLQ models FailUnavailable, DBRecover, and ExecuteTimeout against NoTerminalDLQOnTransientDBOutage. TLC2 violated NoTerminalDLQOnTransientDBOutage in 7 states generated (7 distinct states).

The fixed spec WorkflowTimeoutDLQFixed treats serviceerror.Unavailable as an expected dependency retry without incrementing unexpectedErrorAttempts. TLC2 reported Model checking completed. No error has been found across 4 states generated (3 distinct states).

## DISTRIB Verification

Running baseline.config.json through runAuditOnConfig returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold through runVerifyOnConfig returned APPROVED.
