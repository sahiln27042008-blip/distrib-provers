# Silent Retry Storms in Kubernetes Kubelet: Dual-Layer Verification of StatusManager

When a Kubernetes Pod is deleted on the API server, you expect the node's Kubelet to stop syncing its status. Instead, a subtle early return in `pkg/kubelet/status/status_manager.go` can trap Kubelet in a loop that repeatedly sends `Get()` requests for a Pod that no longer exists—turning a routine deletion into a self-inflicted 404 storm against the API server.

---

## 1. The Diagnosis: An Early Return That Leaves Dirty State Behind

Inside `status_manager.go`, `syncBatch()` periodically scans local `podStatuses` and calls `needsUpdate()` (lines 1470–1480) to decide which Pods still need to be synced to the API server. `needsUpdate()` checks whether `apiStatusVersions[uid] < status.version`.

Now look at `syncPod()` (lines 1391–1408):

1. Kubelet calls `Pods().Get()` on the API server (line 1394).
2. If the Pod is already gone (`errors.IsNotFound(err)`, line 1395), `syncPod()` logs *"Pod does not exist on the server"* and **returns immediately at line 1401**—assuming `RemoveOrphanedStatuses` will clean it up later.
3. Because `syncPod()` returned early, it never updates `apiStatusVersions` (line 1448) and never calls `deletePodStatus(uid)`.
4. On the next `syncBatch()` tick, `needsUpdate()` still sees `apiStatusVersions < status.version`, returns `true`, and fires another `Get()`—repeating the 404 loop on every sync cycle.

---

## 2. Layer 1: TLA+ / TLC Formal Proof (Unbounded 404 Loop)

We modeled `syncPod()` and `needsUpdate()` directly in `StatusManager404.tla` and checked the `BOUNDED` safety property `Bounded404Retries == getCalls404 <= 1` using **TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21)**.

TLC falsified the unpatched state machine in under 1 second at **depth 4** (6 states generated):

> Error: Invariant Bounded404Retries is violated.

1. **State 1:** Kubelet has a queued local status update (`hasLocalStatus = TRUE`, `apiStatusVersion = 0`, `localVersion = 1`).
2. **State 2:** The Pod is deleted on the API server (`serverPodExists = FALSE`).
3. **State 3:** `syncPod()` calls `Get()`, receives 404, and returns early (`getCalls404 = 1`, `hasLocalStatus` remains `TRUE`).
4. **State 4:** Next `syncBatch()` tick sees `apiStatusVersion < localVersion` and fires another 404 `Get()` (`getCalls404 = 2`).

In `StatusManager404Fixed.tla`, clearing the stale local entry on 404 (`hasLocalStatus' = FALSE`) eliminates the loop: TLC reports **Model checking completed. No error has been found.** across all reachable states (8 states generated, 5 distinct states, depth 3).

---

## 3. Layer 2: DISTRIB Blast-Radius & Hidden Capacity Verification

While TLA+/TLC proves the code-level 404 loop, DISTRIB's **10×10 Matrix** and **Hidden Capacity** binary search quantify what that retry amplification does to an API server under load:

- **Role-Compiled Audit (`SERVICE` + `CACHE`, `continueOnViolation: true`):**
  - **Before:** **BLOCKED** (`r04-network-idempotency`, `native-channel-cascade`) on `Kubelet-StatusManager → APIServer-Pods`.
  - **After (Idempotent + Admission Shedding):** **APPROVED** (0 violations across 207 Two-Tier schedules, `maxDepth: 2`).
- **Hidden Capacity Collapse (`sweepHiddenCapacity`, `errorOrMissPathCost: 5`, `cacheHitRate: 0.9`):**
  - Advertised Capacity: **714 QPS**
  - Hidden Capacity: **66 QPS** (metastable collapse triggered with **2.743×** work amplification)

A small error-path retry loop drops effective API server capacity by roughly **90%**.

---

## 4. Verification Boundary

- **Code vs. Architecture:** The early `return` on `IsNotFound` is a code-level control-flow bug discovered by inspecting `status_manager.go` and proven in `StatusManager404.tla`. DISTRIB does not parse Go `if/return` branches; it verifies the architectural retry/saturation physics and quantifies the resulting Hidden Capacity cliff.
- **Bounded Scope:** DISTRIB verified 207 Two-Tier schedules (`maxDepth: 2` IDDFS + Guided Swarm), and TLC checked all reachable states of the finite 1-Pod model (`Max404Calls = 3`).

---

## 5. Reproducibility

```powershell
# Standalone 3-phase prover (Native reproduction + distrib-core proof)
npm run test:k8s-status

# TLA+ / TLC falsification & fix proof
java -cp tla2tools.jar tlc2.TLC tla/StatusManager404.tla -config tla/StatusManager404.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/StatusManager404Fixed.tla -config tla/StatusManager404Fixed.cfg -workers 1
```
