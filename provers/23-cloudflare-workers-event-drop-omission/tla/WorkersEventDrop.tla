---- MODULE WorkersEventDrop ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES eventEmitted, webhookDropped, pullReconciled, orchestratorFrozen

vars == <<eventEmitted, webhookDropped, pullReconciled, orchestratorFrozen>>

TypeOK ==
    /\ eventEmitted \in BOOLEAN
    /\ webhookDropped \in BOOLEAN
    /\ pullReconciled \in BOOLEAN
    /\ orchestratorFrozen \in BOOLEAN

Init ==
    /\ eventEmitted = FALSE
    /\ webhookDropped = FALSE
    /\ pullReconciled = FALSE
    /\ orchestratorFrozen = FALSE

EmitAndDropWebhook ==
    /\ ~eventEmitted
    /\ eventEmitted' = TRUE
    /\ webhookDropped' = TRUE
    /\ IF Hardened
       THEN /\ pullReconciled' = TRUE
            /\ orchestratorFrozen' = FALSE
       ELSE /\ pullReconciled' = FALSE
            /\ orchestratorFrozen' = TRUE

Next ==
    EmitAndDropWebhook

Spec == Init /\ [][Next]_vars

\* Safety: Silent webhook omission must never freeze the CI/CD orchestrator on stale state.
NoSilentOrchestratorFreeze ==
    ~orchestratorFrozen

====
