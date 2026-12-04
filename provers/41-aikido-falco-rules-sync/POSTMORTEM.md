# Prover 41: AikidoSec `kubernetes-agent` Silent Falco Rule Drift

- **Target:** `AikidoSec/kubernetes-agent` (commit `8533816`)
- **Files:** `internal/services/manager/threat_detection.go` (lines 73–101), `internal/services/manager/falco.go` (lines 28–50, 68–84)
- **DISTRIB Invariants:** `CONVERGENCE`, `RESPONSE`, `PRECEDENCE`

## What Goes Wrong

In `handleThreatDetectionHeartbeat`, the agent updates its in-memory `AgentState` (`SetEnabledThreatRules` at line 99 and `SetThreatDetectionExceptions` at line 85) **before** the Kubernetes `ConfigMap` write (`rebuildFalcoRulesConfig` / `rebuildFalcoExceptionsConfig`) and `restartDaemonSet` (line 92) succeed.

If `ConfigMaps().Update()` or `restartDaemonSet()` returns an error (API timeout, RBAC error, or 409 conflict), the error is only logged. On the next heartbeat, `rulesChangedFromHeartbeat` (line 73) and `exceptionsChangedFromHeartbeat` (line 74) compare the server list against the already-updated in-memory list, see no difference, and skip updating the cluster. Falco silently keeps running stale rules until the pod restarts.

## Verification

- **Deterministic Prover (`npm test`):** Reproduces permanent `ConfigMap` and Falco drift after a single transient K8s API blip, and proves convergence once `AgentState` is committed only after the `ConfigMap` write and `DaemonSet` restart succeed.
- **TLA+ TLC (`tla/AikidoFalcoSync.tla`):** Violates `NoSilentSplit` in 3 states (`memRules = 1`, `cmRules = 0`, `falcoRules = 0`).
- **TLA+ TLC Fixed (`tla/AikidoFalcoSyncFixed.tla`):** `No error has been found` across all reachable states (25 states generated, 10 distinct states).
- **DISTRIB Advanced:** `audit` returns `BLOCKED` at depth 1; `verify` with ablations returns `APPROVED` across `1,191` evaluations.
