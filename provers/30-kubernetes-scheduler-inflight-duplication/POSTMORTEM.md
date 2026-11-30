# Scheduler In-Flight Pod vs. activeQ Duplication

In pkg/scheduler/schedule_one.go, scheduleOnePod() runs the synchronous scheduling cycle and then spawns an asynchronous binding goroutine via go sched.runBindingCycle(...) (line 142). If a concurrent Pod update re-inserts the Pod into activeQ before the binding goroutine calls SchedulingQueue.Done(pod.UID), the scheduler can pop and bind the same Pod concurrently.

## Mechanism and Code Trace

ScheduleOne() (lines 68-91) pulls the next scheduling entity via sched.NextEntity(logger) (line 70) and calls scheduleOnePod() (lines 94-143). After schedulingCycle() selects a node (line 135), scheduleOnePod() dispatches runBindingCycle() asynchronously at line 142.

Inside runBindingCycle() (lines 146-165), bindingCycle() executes the API server bind call (line 160). Only on completion or error handler cleanup does the scheduler release the Pod's in-flight tracking via SchedulingQueue.Done(pod.UID). If queue add/update paths fail to gate against in-flight binding state, the Pod enters activeQ while runBindingCycle() is still executing.

## TLA+ and TLC Verification

We modeled the async binding handoff in tla/SchedulerInFlight.tla with invariant AtMostOneBind == bindingCount <= 1 and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant AtMostOneBind is violated.
5 states generated, 5 distinct states found, depth 4, finished in 00s
```

StartBinding pops the Pod from activeQ and sets inBinding = TRUE (bindingCount = 1). ConcurrentRequeue sets inActiveQ = TRUE while inBinding = TRUE, and DuplicateSchedule pops it again (bindingCount = 2).

In tla/SchedulerInFlightFixed.tla, guarding activeQ re-insertion until doneCalled = TRUE eliminates duplicate scheduling:

```text
Model checking completed. No error has been found.
5 states generated, 3 distinct states found, 0 states left on queue, depth 3, finished in 00s
```

## DISTRIB Architectural Check

Running distrib-core on baseline.config.json (heldDuringExternalChannel: true, idempotencyEnabled: false, DUPLICATE count 2) returned BLOCKED. Applying enforce_idempotency, fencing_token_enabled, zero_hold_lease, and shed_at_threshold returned APPROVED.

## Verification Boundary

SchedulerInFlight.tla models a single Pod lifecycle across StartBinding, ConcurrentRequeue, and FinishBinding. DISTRIB checks the abstract channel-duplication and lease-hold topology rather than Go scheduler queue lock internals.

## Reproducibility

```powershell
npm run test:k8s-scheduler
java -cp tla2tools.jar tlc2.TLC tla/SchedulerInFlight.tla -config tla/SchedulerInFlight.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/SchedulerInFlightFixed.tla -config tla/SchedulerInFlightFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
