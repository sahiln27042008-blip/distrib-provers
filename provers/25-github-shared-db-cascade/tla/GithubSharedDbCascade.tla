---- MODULE GithubSharedDbCascade ----
EXTENDS Naturals

CONSTANTS Hardened, PoolSize, PrReserve
VARIABLES actionsConns, prConns, prStarved

vars == <<actionsConns, prConns, prStarved>>

TypeOK ==
    /\ actionsConns \in 0..PoolSize
    /\ prConns \in 0..PoolSize
    /\ actionsConns + prConns <= PoolSize
    /\ prStarved \in BOOLEAN

Init ==
    /\ actionsConns = 0
    /\ prConns = 0
    /\ prStarved = FALSE

ActionsFlood ==
    LET maxActions == IF Hardened THEN PoolSize - PrReserve ELSE PoolSize
    IN  /\ actionsConns + prConns < PoolSize
        /\ actionsConns < maxActions
        /\ actionsConns' = actionsConns + 1
        /\ UNCHANGED <<prConns, prStarved>>

PrOrGitQuery ==
    IF actionsConns + prConns < PoolSize
    THEN /\ prConns' = prConns + 1
         /\ UNCHANGED <<actionsConns, prStarved>>
    ELSE /\ prStarved' = TRUE
         /\ UNCHANGED <<actionsConns, prConns>>

Next ==
    \/ ActionsFlood
    \/ PrOrGitQuery

Spec == Init /\ [][Next]_vars

\* Safety: Actions/Webhook floods must never starve PR/Issues/Git queries below PrReserve.
NoMultiSurfaceStarvation ==
    ~(prStarved /\ prConns < PrReserve)

====
