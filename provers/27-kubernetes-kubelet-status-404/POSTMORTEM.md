# Kubelet StatusManager 404 Retry Loop and API Server Capacity Collapse

In pkg/kubelet/status/status_manager.go, an early return on 404 NotFound inside syncPod() leaves the deleted Pod's entry in Kubelet's local podStatuses cache without updating apiStatusVersions. On every subsequent syncBatch() tick, needsUpdate() evaluates the entry as unsynced and sends another Get() request to the API server for a Pod that no longer exists.

## Mechanism and Code Trace

During periodic reconciliation, syncBatch() iterates over podStatuses and calls needsUpdate() (lines 1470-1480). At lines 1471-1474, needsUpdate() reads latest, ok := m.apiStatusVersions[kubetypes.MirrorPodUID(uid)] and returns true whenever !ok || latest < status.version.

Inside syncPod() (lines 1391-1466), Kubelet calls m.kubeClient.CoreV1().Pods(status.podNamespace).Get() at line 1394. When the API server returns 404 NotFound (line 1395), syncPod() logs "Pod does not exist on the server" and returns at line 1401, deferring cleanup to RemoveOrphanedStatuses.

Because syncPod() returns at line 1401, execution never reaches line 1448 (m.apiStatusVersions[...] = status.version) and never calls m.deletePodStatus(uid). Until RemoveOrphanedStatuses removes the entry, every syncBatch() tick passes needsUpdate() and triggers another 404 Get() call. A similar early return exists at lines 1458-1461 if Delete() returns an error before line 1464 (m.deletePodStatus(uid)).

## TLA+ and TLC Verification

We modeled syncPod() and needsUpdate() in tla/StatusManager404.tla with invariant Bounded404Retries == getCalls404 <= 1 and checked it with TLC2 (2026.11.28.004411, Eclipse Temurin JDK 21).

```text
Error: Invariant Bounded404Retries is violated.
6 states generated, 6 distinct states found, depth 4, finished in 00s
```

In the 4-state counterexample, ServerDeletePod sets serverPodExists = FALSE while hasLocalStatus remains TRUE and apiStatusVersion remains 0. Two consecutive SyncTick404 transitions drive getCalls404 from 0 to 1 to 2.

In tla/StatusManager404Fixed.tla, clearing hasLocalStatus = FALSE immediately on 404 NotFound prevents subsequent ticks from calling Get():

```text
Model checking completed. No error has been found.
8 states generated, 5 distinct states found, 0 states left on queue, depth 3, finished in 00s
```

## DISTRIB Blast-Radius and Hidden Capacity Check

Using DISTRIB's 10x10 matrix (SERVICE and CACHE roles, continueOnViolation: true, maxDepth: 2), the unpatched topology returned BLOCKED on r04-network-idempotency and native-channel-cascade. With idempotent retries and admission-control load shedding (shedAtThresholdEnabled: true), Two-Tier verification returned APPROVED across 207 schedules.

To measure the downstream impact of a 404 error-path loop, we ran sweepHiddenCapacity with capacityUnitsPerSec: 1000, fastPathCost: 1, errorOrMissPathCost: 5, and cacheHitRate: 0.9:

```text
advertisedCapacityQps: 714
hiddenCapacityQps: 66
metastableCollapseFound: true
amplificationAtCollapse: 2.743
```

Error-path work amplification reduces effective API server capacity from 714 QPS to 66 QPS.

## Verification Boundary

The early return at line 1401 is a code-level control-flow bug identified by inspecting status_manager.go and proven in StatusManager404.tla. DISTRIB does not parse Go control flow; it verifies the architectural retry and saturation physics and quantifies the resulting Hidden Capacity cliff.

## Reproducibility

```powershell
npm run test:k8s-status
java -cp tla2tools.jar tlc2.TLC tla/StatusManager404.tla -config tla/StatusManager404.cfg -workers 1
java -cp tla2tools.jar tlc2.TLC tla/StatusManager404Fixed.tla -config tla/StatusManager404Fixed.cfg -workers 1
```

Repository: https://github.com/sahiln27042008-blip/distrib-provers
