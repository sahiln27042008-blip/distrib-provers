# Split-Brain Writes in kubernetes/client-go Leader Election

Systems built on kubernetes/client-go (tools/leaderelection/leaderelection.go) can execute concurrent leader writes during clock drift, process stalls, or API latency. This is not an operator configuration mistake. It is a structural consequence of using time-bounded leases without monotonic fencing at the downstream storage boundary.

## Mechanism and Failure Mode

In tools/leaderelection/leaderelection.go, LeaderElector.Run() (lines 284-303) loops in acquire() (lines 354-379) until it updates the Lease object. Once acquire() returns true, Run() starts the controller callback in a background goroutine via OnStartedLeading (line 297) and enters renew() (lines 382-415) on the foreground goroutine.

Expiration checks inside tryAcquireOrRenew() (lines 749-821) rely on client-side wall-clock readings. Whenever a client observes a change in the Lease record, setObservedRecord() (lines 884-890) sets observedTime to le.clock.Now(). Later, isLeaseValid() (lines 874-880) checks whether observedTime + LeaseDuration is still after the client's local clock.

Optimistic concurrency via resourceVersion prevents two clients from corrupting the Lease object itself, but it provides no protection for downstream writes already dispatched by OnStartedLeading. If client A stalls or its local clock lags while client B's clock advances past observedTime + LeaseDuration, client B acquires the Lease and starts OnStartedLeading while client A's goroutine is still active.

## DISTRIB Architectural Check

Modeling the topology in distrib-audit.ts (heldDuringExternalChannel: true, fencingTokenEnforced: false, idempotencyEnabled: false, continueOnViolation: true, maxDepth: 2) produced a BLOCKED verdict in 150.98ms.

```text
Verdict: BLOCKED
Violated Invariants: native-lease-epoch-expiry, native-lease-clock-skew-split-brain, r04-network-idempotency, native-network-idempotency
Minimal Counterexample: DELAY (clockSkewMs: 15001) on LeaderElector-A (reproduced: true)
```

After enabling storage-layer fencing (fencingTokenEnforced: true), idempotent retries (idempotencyEnabled: true), zero external-channel lease holds (heldDuringExternalChannel: false), and tagging the lock role as leader_lock, Two-Tier search (mode: two_tier, maxDepth: 2) returned APPROVED with 0 violations across 607 schedules (507 IDDFS schedules and 100 Guided Swarm runs).

## TLA+ and TLC Verification

We modeled the leaderelection.go state machine in tla/LeaderElection.tla with ClientGet, TryAcquireOrRenew, TickClient, and StopLeadingOnDeadline, checking the invariant AtMostOneLeader == Cardinality({c \in Clients : isLeading[c] = TRUE}) <= 1 using TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant AtMostOneLeader is violated.
2064 states generated, 907 distinct states found, depth 7, finished in 02s
```

In the 7-state trace, c1 acquires the lease at localClock[c1] = 1 (holder = "c1", rv = 1, isLeading[c1] = TRUE). Next, c2 calls ClientGet("c2") and records observedTime[c2] = 1. As c2's localClock ticks to 4 (LeaseDuration = 3) while c1 stays at 1, c2 calls TryAcquireOrRenew("c2") and sets isLeading[c2] = TRUE while isLeading[c1] is still TRUE.

Shortening LeaseDuration or re-checking local timers before writing does not close this window, because an in-flight packet sent before a GC pause can arrive at downstream storage after a new leader has taken over.

In tla/LeaderElectionFenced.tla, we kept clock skew and overlapping isLeading = TRUE states enabled, attached clientToken[c] = rv to every write, and required downstream storage to reject writes where clientToken[c] < storeToken. Checking NoStaleWrites and NoInterleavedSplitBrain within bounds rv < 4 and MaxTime = 6 yielded:

```text
Model checking completed. No error has been found.
6413507 states generated, 1471709 distinct states found, 0 states left on queue, depth 26, finished in 26s
```

## Verification Boundary

DISTRIB checked all 507 1-fault and 2-fault schedules at maxDepth: 2 plus 100 Guided Swarm runs. It does not exhaustively check arbitrary depth-26 interleavings. TLC exhaustively checked 1,471,709 distinct states within rv < 4 and MaxTime = 6, assuming downstream storage enforces the monotonic token check.

## Reproducibility

```powershell
npm run test:k8s-leader
java -cp tla2tools.jar tlc2.TLC tla/LeaderElection.tla -config tla/LeaderElection.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/LeaderElectionFenced.tla -config tla/LeaderElectionFenced.cfg -workers auto
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
