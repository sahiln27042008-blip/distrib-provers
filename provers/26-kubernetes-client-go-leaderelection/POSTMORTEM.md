# Unfenced Leases Are Broken by Construction: Dual-Layer Verification of kubernetes/client-go

Every engineering team running high-availability Kubernetes controllers eventually relies on the same comforting assumption: *"We use client-go leader election, so only one pod can write at a time."*

That assumption holds right up until a controller pod stalls in a garbage-collection pause, a VM clock drifts, or an API call hangs—and two pods quietly mutate downstream state at the exact same moment. That failure isn't caused by operator error or exotic network hardware. In systems built on `kubernetes/client-go` (`tools/leaderelection/leaderelection.go`), split-brain writes are a deterministic consequence of relying on time-bounded leases without monotonic fencing at the storage layer.

---

## 1. The Diagnosis: Split-Brain as Architectural Inevitability

Trace what happens inside `leaderelection.go` when a controller starts. `LeaderElector.Run()` (lines 284–303) loops in `acquire()` (lines 354–379) until it wins the Kubernetes Lease object. The instant it wins, `Run()` launches your controller's work in a background goroutine via `OnStartedLeading` (line 297), while the foreground loop enters `renew()` (lines 382–415) to extend the lease.

Now look at how `tryAcquireOrRenew()` (lines 749–821) decides whether a lease has expired:

- Whenever a client observes a Lease change, `setObservedRecord()` (lines 884–890) stamps `observedTime` using **that client's own local clock**, not the API server's clock.
- `isLeaseValid()` (lines 874–880) checks whether `observedTime + LeaseDuration` is still after the client's local `now`.
- Optimistic concurrency (`resourceVersion`) ensures two pods cannot corrupt the Lease object itself. It gives you zero authority over the downstream database writes, webhook calls, or cloud mutations that `OnStartedLeading` is already firing.

To test this cleanly, we verify two invariants:

- **EXCLUSION (AtMostOneLeader):** At most one actor executes privileged mutations against downstream storage at any point in time.
- **MONOTONIC:** Every downstream state mutation carries a strictly non-decreasing epoch or fencing token enforced at the storage boundary.

---

## 2. Layer 1 Autopsy: Sub-Second Architectural Verification (DISTRIB)

Rather than writing custom verification rules for Kubernetes, DISTRIB compiles the topology through its **10×10 Fault/Invariant Alphabet**. Tagging the controller nodes as `DISTRIBUTED_LOCK` and the downstream store as `LEDGER` automatically attaches EXCLUSION, MONOTONIC, IDEMPOTENCY, CONSERVATION, ISOLATION, and RESPONSE.

When we ran the unfenced LeaderElector model (holding the lease across external writes, with storage fencing disabled and unkeyed retries) using `continueOnViolation: true` at `maxDepth: 2`, DISTRIB flagged the architecture as **BLOCKED** in milliseconds—surfacing all distinct bug classes in one pass:

- **Verdict:** BLOCKED
- **Violated Invariants:** `native-lease-clock-skew-split-brain`, `native-lease-epoch-expiry`, `r04-network-idempotency`, `native-network-idempotency`
- **Minimal Counterexample:** `DELAY` (`clockSkewMs: 15001`) on LeaderElector-A, deterministically reproduced on replay (`reproduced: true`)

```mermaid
sequenceDiagram
    participant A as LeaderElector-A
    participant API as Lease Store
    participant B as LeaderElector-B
    participant S as Downstream Cell

    A->>API: Acquire Lease (epoch 1, ttl 15000ms)
    Note over A: Local clock lags / stalls (DELAY 15001ms)
    B->>API: Challenger observes expiry
    B->>API: Acquire Lease (epoch 2)
    B->>S: Mutate State (unfenced)
    A->>S: Stale Mutation (unfenced, local timer unexpired)
    Note over S: BLOCKED: EXCLUSION & MONOTONIC violated
```

Because LeaderElector-A's local timer hasn't crossed `RenewDeadline`, its background `OnStartedLeading` goroutine still believes it holds leadership—even after LeaderElector-B has legally taken over the Lease on the API server.

---

## 3. Layer 2 Autopsy: Exhaustive Protocol Falsification (TLA+ / TLC)

Skeptical engineers rightly ask whether a simulator finding is just an artifact of a coarse abstraction. To prove the bug lives in the protocol itself, we translated the `leaderelection.go` state machine into `LeaderElection.tla` and ran **TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21)**.

TLC falsified the protocol in **2 seconds** at **depth 7** (2,064 states generated, 907 distinct states):

> Error: Invariant AtMostOneLeader is violated.

The 7-state counterexample mirrors production outages step for step:

1. **State 2:** Client `c1` acquires the Lease (`holder = "c1"`, `rv = 1`, `isLeading[c1] = TRUE`, `observedTime[c1] = 1`).
2. **State 3:** Client `c2` reads the Lease (`observedHolder[c2] = "c1"`, `observedTime[c2] = 1`).
3. **States 4–6:** Client `c2`'s local clock ticks forward to 4 (`LeaseDuration = 3`) while `c1` stalls at 1.
4. **State 7:** Client `c2` sees its local clock has passed `observedTime[c2] + LeaseDuration`, updates the Lease (`holder = "c2"`, `rv = 2`), and sets `isLeading[c2] = TRUE`—leaving **both `c1` and `c2` leading simultaneously**.

This also explains why common quick fixes fail. Shortening `LeaseDuration`, tightening `RetryPeriod`, or checking a local timer right before issuing a write only narrows the window; it never closes it. Even with perfectly synchronized clocks, a packet dispatched *before* a 2-second GC pause can arrive at downstream storage *after* a new leader has already taken over.

---

## 4. The Remediation & Dual-Layer Verdict (APPROVED)

You cannot make time-based leases safe with better timers. You make them safe by moving the authority check to the **storage boundary** using **monotonic fencing tokens**:

1. Every Lease acquisition or renewal returns a strictly increasing epoch (`clientToken[c] = rv`).
2. Every downstream write carries that token, and the storage engine rejects any write where `clientToken[c] < storeToken` (`fencingTokenEnforced: true`, which rejects stale epochs via `cell.stale_write_rejected`).
3. Alongside fencing, eliminating unfenced external holds (`heldDuringExternalChannel: false`), enabling idempotent retries (`idempotencyEnabled: true`), and tagging single-leader locks (`role: "leader_lock"`) closes the remaining retry-duplication path without false-positiving on normal lock contention.

We verified this patched architecture across both layers. In `LeaderElectionFenced.tla`, we deliberately kept clock skew and simultaneous `isLeading = TRUE` states active so `c1` and `c2` could still race—and asked TLC whether a stale write could ever commit:

| Verification Layer | Artifact / Target | Bounded Scope | Outcome |
| :--- | :--- | :--- | :--- |
| **DISTRIB (Pre-Deployment Gate)** | `distrib-audit.ts` (`role: "leader_lock"`, `mode: "two_tier"`) | Tier 1: 507 exhaustive IDDFS schedules (`maxDepth: 2`) + Tier 2: 100 Guided Swarm runs (607 total) | **APPROVED** (0 violations across 607 schedules) |
| **TLA+ / TLC (Protocol Prover)** | `LeaderElectionFenced.tla` (`clientToken[c] >= storeToken`) | `rv < 4`, `MaxTime = 6`, depth 26 | **No error has been found** (6,413,507 states generated; 1,471,709 distinct) |

Across **1.47 million distinct reachable states**, not a single stale write or interleaved split-brain mutation succeeded.

---

## 5. The Verification Boundary

Good engineering requires stating what a proof covers—and what it does not:

- **DISTRIB's Boundary:** Exhaustively verified all 507 1-fault and 2-fault schedules at `maxDepth: 2`, plus 100 state-hash Guided Swarm trajectories (607 schedules total), without manual TLA+ authoring. `Cell` enforces `epoch < this.epoch` via `cell.stale_write_rejected` when `fencingTokenEnforced: true`, and `lease-epoch-expired.ts` flags any unrejected stale mutation after expiry. It does not exhaustively prove arbitrary depth-26 interleavings or OS kernel/NIC hardware faults.
- **TLC's Boundary:** Exhaustively proved `NoStaleWrites` and `NoInterleavedSplitBrain` across 1,471,709 distinct states up to depth 26 within finite model bounds (`rv < 4`, `MaxTime = 6`). It assumes downstream storage actually validates the monotonic fencing token and requires manual formal specification.

Together, the two layers form a practical survival stack: **DISTRIB** acts as the sub-second pre-deployment gate across full microservice topologies, while **TLA+ / TLC** serves as the deep protocol microscope for critical locking and consensus cores.

---

## 6. Empirical Reproducibility Artifact

All audit scripts and formal specifications live in `G:\META\audits\k8s-leaderelection\audit\`:

```powershell
# Layer 1: DISTRIB before (BLOCKED) and after (APPROVED across 607 schedules)
node distrib-audit.ts

# Layer 2: TLC2 falsification (unfenced) and 6.4M-state proof (fenced)
java -cp tla2tools.jar tlc2.TLC LeaderElection.tla -config LeaderElection.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC LeaderElectionFenced.tla -config LeaderElectionFenced.cfg -workers auto
```

Public core repository: https://github.com/sahiln27042008-blip/distrib
