# NoExecute Taint vs. Master Disruption Race in NodeLifecycleController

During a cluster-wide control-plane or network disruption where all nodes become unreachable, NodeLifecycleController is intended to enter master disruption mode, clear existing taints, and stop Pod evictions. In pkg/controller/nodelifecycle/node_lifecycle_controller.go, an unsynchronized handoff between monitorNodeHealth(), doNoExecuteTaintingPass(), and handleDisruption() allows an in-flight NoExecute taint to land after master disruption mode is already active.

## Mechanism and Code Trace

In monitorNodeHealth() (lines 685-801), workqueue.ParallelizeUntil() (line 796) invokes updateNodeFunc across all nodes, calling processTaintBaseEviction() (line 772) to enqueue unhealthy nodes into nc.zoneNoExecuteTainter.

A separate background worker, doNoExecuteTaintingPass() (lines 601-669), pops nodes from nc.zoneNoExecuteTainter (line 628) and calls controllerutil.SwapNodeControllerTaint() (line 659) to apply NoExecute taints.

Only after ParallelizeUntil() finishes does monitorNodeHealth() call handleDisruption() (line 798). When all zones are in stateFullDisruption (allAreFullyDisrupted == true, lines 1098-1115), handleDisruption() calls markNodeAsReachable() (line 1101) to remove taints and calls SwapLimiter(0) (line 1108) to halt future evictions. If doNoExecuteTaintingPass() popped a node before SwapLimiter(0) ran, its in-flight SwapNodeControllerTaint() call has no check against disruptionMode and writes the NoExecute taint after markNodeAsReachable() cleared it.

## TLA+ and TLC Verification

We modeled this interleaving in tla/NodeLifecycle.tla with safety invariant NoTaintDuringFullDisruption == (disruptionMode = "full_disruption") => (nodeTainted = FALSE) and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant NoTaintDuringFullDisruption is violated.
15 states generated, 11 distinct states found, depth 5, finished in 00s
```

The 5-state trace runs EnqueueTaint (taintQueued = TRUE), TainterPop (tainterInFlight = "has_popped" while limiterRate = 1), HandleFullDisruption (disruptionMode = "full_disruption", nodeTainted = FALSE, limiterRate = 0), and TainterCommit (nodeTainted = TRUE during full_disruption).

In tla/NodeLifecycleFixed.tla, clearing taintQueued on full disruption and gating TainterCommitFenced on disruptionMode = "normal" /\ limiterRate > 0 eliminates the violation:

```text
Model checking completed. No error has been found.
21 states generated, 10 distinct states found, 0 states left on queue, depth 7, finished in 00s
```

## DISTRIB Architectural Check

Using DISTRIB's 10x10 matrix (DISTRIBUTED_LOCK and LEDGER roles, continueOnViolation: true, maxDepth: 2), the unfenced model returned BLOCKED on native-lease-epoch-expiry, native-lease-clock-skew-split-brain, r04-network-idempotency, and native-network-idempotency. With fencingTokenEnforced: true, idempotencyEnabled: true, and heldDuringExternalChannel: false, Two-Tier verification returned APPROVED across 183 schedules.

## Verification Boundary

DISTRIB checked 183 Two-Tier schedules (maxDepth: 2 IDDFS plus Guided Swarm) over the abstract LEASE/CHANNEL/CELL model. TLC exhaustively checked all 10 distinct reachable states of the single-node protocol model in NodeLifecycle.tla and NodeLifecycleFixed.tla.

## Reproducibility

```powershell
npm run test:k8s-nodelifecycle
java -cp tla2tools.jar tlc2.TLC tla/NodeLifecycle.tla -config tla/NodeLifecycle.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/NodeLifecycleFixed.tla -config tla/NodeLifecycleFixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
