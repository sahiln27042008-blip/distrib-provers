---- MODULE IamSsoNlbBlackhole ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES ssoUp, nlbBlackholed, operatorAccess, crossAzFailover

vars == <<ssoUp, nlbBlackholed, operatorAccess, crossAzFailover>>

TypeOK ==
    /\ ssoUp \in BOOLEAN
    /\ nlbBlackholed \in BOOLEAN
    /\ operatorAccess \in BOOLEAN
    /\ crossAzFailover \in BOOLEAN

Init ==
    /\ ssoUp = TRUE
    /\ nlbBlackholed = FALSE
    /\ operatorAccess = TRUE
    /\ crossAzFailover = FALSE

SsoAndNlbFail ==
    /\ ssoUp = TRUE
    /\ ssoUp' = FALSE
    /\ nlbBlackholed' = TRUE
    /\ operatorAccess' = IF Hardened THEN TRUE ELSE FALSE
    /\ crossAzFailover' = IF Hardened THEN TRUE ELSE FALSE

MitigateBlackhole ==
    /\ nlbBlackholed = TRUE
    /\ (operatorAccess \/ crossAzFailover)
    /\ nlbBlackholed' = FALSE
    /\ UNCHANGED <<ssoUp, operatorAccess, crossAzFailover>>

Next ==
    \/ SsoAndNlbFail
    \/ MitigateBlackhole

Spec == Init /\ [][Next]_vars

\* Safety: A single-AZ NLB blackhole must never leave both operator access and cross-AZ failover disabled.
NoControlPlaneDeadlock ==
    ~(nlbBlackholed /\ ~operatorAccess /\ ~crossAzFailover)

====
