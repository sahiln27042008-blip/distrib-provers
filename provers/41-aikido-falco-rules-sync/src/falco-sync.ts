// Deterministic model of AikidoSec/kubernetes-agent (commit 8533816)
// internal/services/manager/threat_detection.go:73-101 & falco.go:28-50

export interface ClusterState {
  serverRules: string[];
  memRules: string[];
  configMapRules: string[];
  falcoRunningRules: string[];
  k8sApiHealthy: boolean;
}

function sameRules(a: string[], b: string[]): boolean {
  return a.length === b.length && a.every((v, i) => v === b[i]);
}

// Mirrors handleThreatDetectionHeartbeat + UpdateEnabledThreatRules (buggy order)
export function heartbeatBuggy(state: ClusterState): void {
  const rulesChanged = !sameRules(state.memRules, state.serverRules);
  if (!rulesChanged) return;

  // Bug: mutates in-memory AgentState BEFORE ConfigMap update & DaemonSet restart
  state.memRules = [...state.serverRules];

  if (!state.k8sApiHealthy) {
    // Logged and ignored; memRules stays updated, ConfigMap & Falco stay stale
    return;
  }

  state.configMapRules = [...state.serverRules];
  state.falcoRunningRules = [...state.serverRules];
}

// Fixed order: only commit in-memory AgentState after durable ConfigMap + DaemonSet restart succeed
export function heartbeatFixed(state: ClusterState): void {
  const rulesChanged = !sameRules(state.memRules, state.serverRules);
  if (!rulesChanged) return;

  if (!state.k8sApiHealthy) {
    // Leave memRules unchanged so next heartbeat automatically retries
    return;
  }

  state.configMapRules = [...state.serverRules];
  state.falcoRunningRules = [...state.serverRules];
  state.memRules = [...state.serverRules];
}
