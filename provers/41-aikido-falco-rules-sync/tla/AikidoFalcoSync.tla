---- MODULE AikidoFalcoSync ----
EXTENDS Naturals

CONSTANTS Rules

VARIABLES serverRules, memRules, cmRules, falcoRules, k8sUp

vars == <<serverRules, memRules, cmRules, falcoRules, k8sUp>>

Init ==
  /\ serverRules = 1
  /\ memRules = 0
  /\ cmRules = 0
  /\ falcoRules = 0
  /\ k8sUp = TRUE

ServerPushNewRule ==
  /\ serverRules = 1
  /\ serverRules' = 2
  /\ UNCHANGED <<memRules, cmRules, falcoRules, k8sUp>>

K8sDrop ==
  /\ k8sUp = TRUE
  /\ k8sUp' = FALSE
  /\ UNCHANGED <<serverRules, memRules, cmRules, falcoRules>>

K8sRecover ==
  /\ k8sUp = FALSE
  /\ k8sUp' = TRUE
  /\ UNCHANGED <<serverRules, memRules, cmRules, falcoRules>>

\* Exact behavior of handleThreatDetectionHeartbeat + UpdateEnabledThreatRules:
\* 1. Checks rulesChanged := (memRules # serverRules)
\* 2. Mutates memRules := serverRules BEFORE ConfigMap update succeeds
\* 3. If K8s API is down, logs error and leaves cmRules/falcoRules stale
Heartbeat ==
  IF memRules # serverRules THEN
    /\ memRules' = serverRules
    /\ IF k8sUp
         THEN /\ cmRules' = serverRules
              /\ falcoRules' = serverRules
         ELSE UNCHANGED <<cmRules, falcoRules>>
    /\ UNCHANGED <<serverRules, k8sUp>>
  ELSE
    UNCHANGED vars

Next ==
  \/ ServerPushNewRule
  \/ K8sDrop
  \/ K8sRecover
  \/ Heartbeat

Spec == Init /\ [][Next]_vars

\* Safety invariant: if in-memory AgentState claims it matches serverRules
\* (causing future heartbeats to skip updates), the ConfigMap and Falco MUST match.
NoSilentSplit ==
  (memRules = serverRules) => (cmRules = serverRules /\ falcoRules = serverRules)
====
