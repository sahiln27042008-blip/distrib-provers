# In-Flight Pod vs. activeQ Duplication: Dual-Layer Verification of Kubernetes Scheduler

In `pkg/scheduler/schedule_one.go`, `scheduleOnePod()` (lines 94–143) runs the synchronous scheduling cycle and then spawns `go sched.runBindingCycle(...)` asynchronously at line 142. While that goroutine is still binding the Pod to a node, concurrent Pod updates arriving at the `SchedulingQueue` must be gated until `Done(pod.UID)` is called—otherwise the same Pod can be re-queued into `activeQ` and scheduled twice simultaneously.

## 1. TLA+ / TLC Formal Proof

- **Unpatched (`SchedulerInFlight.tla`):** `Error: Invariant AtMostOneBind is violated.` at depth 4 (5 states generated, 5 distinct states): `StartBinding` (`bindingCount = 1`, `inBinding = TRUE`) → `ConcurrentRequeue` (`inActiveQ = TRUE`) → `DuplicateSchedule` (`bindingCount = 2`).
- **Patched (`SchedulerInFlightFixed.tla`):** Blocking `activeQ` re-insertion while `inBinding = TRUE /\ doneCalled = FALSE` eliminates duplicate binds: TLC reports **Model checking completed. No error has been found.** (5 states generated, 3 distinct states, depth 3).

## 2. DISTRIB Bounded Model Proof

- **Baseline (`baseline.config.json`):** **BLOCKED** under `DUPLICATE` / `heldDuringExternalChannel: true`.
- **Patched (`enforce_idempotency`, `fencing_token_enabled`, `zero_hold_lease`, `shed_at_threshold`):** **APPROVED**.

## 3. Reproducibility

```powershell
npm run test:k8s-scheduler
java -cp tla2tools.jar tlc2.TLC tla/SchedulerInFlight.tla -config tla/SchedulerInFlight.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/SchedulerInFlightFixed.tla -config tla/SchedulerInFlightFixed.cfg -workers 1
```
