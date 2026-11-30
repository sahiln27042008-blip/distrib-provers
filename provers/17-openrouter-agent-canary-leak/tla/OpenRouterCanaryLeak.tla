---- MODULE OpenRouterCanaryLeak ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES zdrHop1, downstreamLogged, secretCommitted, canaryLeaked

vars == <<zdrHop1, downstreamLogged, secretCommitted, canaryLeaked>>

TypeOK ==
    /\ zdrHop1 \in BOOLEAN
    /\ downstreamLogged \in BOOLEAN
    /\ secretCommitted \in BOOLEAN
    /\ canaryLeaked \in BOOLEAN

Init ==
    /\ zdrHop1 = TRUE
    /\ downstreamLogged = FALSE
    /\ secretCommitted = FALSE
    /\ canaryLeaked = FALSE

ForwardToReseller ==
    /\ zdrHop1 = TRUE
    /\ ~Hardened
    /\ downstreamLogged' = TRUE
    /\ canaryLeaked' = TRUE
    /\ UNCHANGED <<zdrHop1, secretCommitted>>

AgentPushCommit ==
    /\ ~Hardened
    /\ secretCommitted' = TRUE
    /\ canaryLeaked' = TRUE
    /\ UNCHANGED <<zdrHop1, downstreamLogged>>

Next ==
    \/ ForwardToReseller
    \/ AgentPushCommit

Spec == Init /\ [][Next]_vars

\* Safety: Canary keys and HF tokens must never leak via downstream resellers or public commits.
NoSecretLeakAcrossHops ==
    ~canaryLeaked

====
