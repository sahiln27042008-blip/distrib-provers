---- MODULE AzureApimCredentialTheft ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES mgmtPlaneExposed, secretStatic, tokenReplayed

vars == <<mgmtPlaneExposed, secretStatic, tokenReplayed>>

TypeOK ==
    /\ mgmtPlaneExposed \in BOOLEAN
    /\ secretStatic \in BOOLEAN
    /\ tokenReplayed \in BOOLEAN

Init ==
    /\ mgmtPlaneExposed = ~Hardened
    /\ secretStatic = ~Hardened
    /\ tokenReplayed = FALSE

ReplayStolenNamedValue ==
    /\ mgmtPlaneExposed = TRUE
    /\ secretStatic = TRUE
    /\ tokenReplayed' = TRUE
    /\ UNCHANGED <<mgmtPlaneExposed, secretStatic>>

Next ==
    ReplayStolenNamedValue

Spec == Init /\ [][Next]_vars

\* Safety: Static management-plane secrets must never be replayable against downstream backends.
NoIndefiniteSecretReplay ==
    ~tokenReplayed

====
