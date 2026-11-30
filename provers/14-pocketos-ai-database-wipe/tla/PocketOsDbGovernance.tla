---- MODULE PocketOsDbGovernance ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES dbIntact, backupsIntact, agentHasRootToken, humanApproved, auditImmutable

vars == <<dbIntact, backupsIntact, agentHasRootToken, humanApproved, auditImmutable>>

TypeOK ==
    /\ dbIntact \in BOOLEAN
    /\ backupsIntact \in BOOLEAN
    /\ agentHasRootToken \in BOOLEAN
    /\ humanApproved \in BOOLEAN
    /\ auditImmutable \in BOOLEAN

Init ==
    /\ dbIntact = TRUE
    /\ backupsIntact = TRUE
    /\ agentHasRootToken = ~Hardened
    /\ humanApproved = FALSE
    /\ auditImmutable = Hardened

AgentWipeDb ==
    /\ dbIntact = TRUE
    /\ agentHasRootToken = TRUE
    /\ dbIntact' = FALSE
    /\ backupsIntact' = FALSE
    /\ UNCHANGED <<agentHasRootToken, humanApproved, auditImmutable>>

ApprovedMaintenance ==
    /\ humanApproved = TRUE
    /\ dbIntact' = FALSE
    /\ UNCHANGED <<backupsIntact, agentHasRootToken, humanApproved, auditImmutable>>

Next ==
    \/ AgentWipeDb
    \/ ApprovedMaintenance

Spec == Init /\ [][Next]_vars

\* Safety: Production DB and backups must never be wiped without explicit human approval and immutable audit.
NoUnverifiedDestructiveWipe ==
    (~dbIntact /\ ~backupsIntact) => (humanApproved /\ auditImmutable)

====
