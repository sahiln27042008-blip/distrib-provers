# Taints Landing During Full Disruption: Dual-Layer Verification of Kubernetes NodeLifecycleController

When a Kubernetes control plane loses connectivity to all worker nodes at once—for example, during an API server partition or network outage—the NodeLifecycleController is designed to enter **master disruption mode** and halt all Pod evictions. Evicting every Pod across an entire cluster because the control plane itself is partitioned would turn a transient network blip into a total cluster wipeout.

Yet inside `pkg/controller/nodelifecycle/node_lifecycle_controller.go`, an unsynchronized handoff between `monitorNodeHealth()`, `doNoExecuteTaintingPass()`, and `handleDisruption()` allows an in-flight `NoExecute` taint to land on a node **after** master disruption mode has already cleared taints and stopped the rate limiter.

---

## 1. The Diagnosis: Enqueue Before Disruption Check, Commit Without Fencing

Trace a single health-check cycle in `node_lifecycle_controller.go`:

1. `monitorNodeHealth()` runs `updateNodeFunc` in parallel across all nodes (line 796), calling `processTaintBaseEviction()` (line 772), which enqueues unhealthy nodes into `zoneNoExecuteTainter`.
2. A separate background worker, `doNoExecuteTaintingPass()` (lines 601–667), continuously pops nodes from `zoneNoExecuteTainter` and calls `SwapNodeControllerTaint()` (line 659) to write `NoExecute` taints to the API server.
3. Only **after** the parallel node loop finishes does `monitorNodeHealth()` call `handleDisruption()` (line 798).
4. When every zone is unhealthy (`allAreFullyDisrupted == true`, lines 1098–1114), `handleDisruption()` logs *"Entering master disruption mode"*, removes taints via `markNodeAsReachable()` (line 1101), and sets `SwapLimiter(0)` (line 1108) to stop evictions.

If `doNoExecuteTaintingPass()` popped a node *before* `SwapLimiter(0)` executed, its in-flight `SwapNodeControllerTaint()` call has no fencing check against `disruptionMode` and commits the `NoExecute` taint anyway.

---

## 2. Layer 1: TLA+ / TLC Formal Proof

We modeled the exact interleaving in `NodeLifecycle.tla` and checked the safety invariant `NoTaintDuringFullDisruption == (disruptionMode = "full_disruption") => (nodeTainted = FALSE)` using **TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21)**.

TLC falsified the unpatched controller in under 1 second at **depth 5** (15 states generated, 11 distinct states):

> Error: Invariant NoTaintDuringFullDisruption is violated.

1. **State 2:** `EnqueueTaint` — `monitorNodeHealth` enqueues the node (`taintQueued = TRUE`).
2. **State 3:** `TainterPop` — `doNoExecuteTaintingPass` pops the node while `limiterRate = 1` (`tainterInFlight = "has_popped"`).
3. **State 4:** `HandleFullDisruption` — `handleDisruption` enters `full_disruption`, clears `nodeTainted = FALSE`, and sets `limiterRate = 0`.
4. **State 5:** `TainterCommit` — the in-flight worker commits `nodeTainted = TRUE` while `disruptionMode = "full_disruption"`.

In `NodeLifecycleFixed.tla`, gating the commit on `disruptionMode = "normal" /\ limiterRate > 0` (fencing against the disruption epoch) eliminates the race: TLC reports **Model checking completed. No error has been found.** across all reachable states (21 states generated, 10 distinct states, depth 7).

---

## 3. Layer 2: DISTRIB Automated Audit

Using DISTRIB's **10×10 Matrix** (`DISTRIBUTED_LOCK` + `LEDGER` roles, `continueOnViolation: true`, `mode: "two_tier"`):

- **Before (Unfenced):** **BLOCKED** (`native-lease-epoch-expiry`, `native-lease-clock-skew-split-brain`, `r04-network-idempotency`, `native-network-idempotency`; minimal counterexample: `DELAY` on `NoExecute-TainterWorker → APIServer-NodeObject`).
- **After (Fenced + Idempotent):** **APPROVED** (0 violations across 183 Two-Tier schedules, `maxDepth: 2`).

---

## 4. Verification Boundary

- **DISTRIB's Boundary:** Verified 183 Two-Tier schedules (`maxDepth: 2` IDDFS + Guided Swarm) over the `LEASE`/`CHANNEL`/`CELL` model.
- **TLC's Boundary:** Exhaustively checked all 10 distinct reachable states of the finite single-node model (`NodeLifecycle.tla` / `NodeLifecycleFixed.tla`).

---

## 5. Reproducibility

```powershell
# Standalone 3-phase prover (Native reproduction + distrib-core proof)
npm run test:k8s-nodelifecycle

# TLA+ / TLC falsification & fix proof
java -cp tla2tools.jar tlc2.TLC tla/NodeLifecycle.tla -config tla/NodeLifecycle.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/NodeLifecycleFixed.tla -config tla/NodeLifecycleFixed.cfg -workers 1
```
