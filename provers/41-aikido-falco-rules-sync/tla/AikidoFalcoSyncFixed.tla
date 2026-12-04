---- MODULE AikidoFalcoSyncFixed ----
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

\* Fixed behavior: only commit memRules' = serverRules AFTER ConfigMap update
\* and DaemonSet restart succeed. Otherwise keep memRules unchanged so next heartbeat retries.
Heartbeat ==
  IF memRules # serverRules /\ k8sUp THEN
    /\ cmRules' = serverRules
    /\ falcoRules' = serverRules
    /\ memRules' = serverRules
    /\ UNCHANGED <<serverRules, k8sUp>>
  ELSE
    UNCHANGED vars

Next ==
  \/ ServerPushNewRule
  \/ K8sDrop
  \/ K8sRecover
  \/ Heartbeat

Spec == Init /\ [][Next]_vars

NoSilentSplit ==
  (memRules = serverRules) => (cmRules = serverRules /\ falcoRules = serverRules)
====
