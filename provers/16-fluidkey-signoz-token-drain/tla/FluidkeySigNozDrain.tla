---- MODULE FluidkeySigNozDrain ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES tokenInSpan, attackerHasToken, limitRaised, walletDrained

vars == <<tokenInSpan, attackerHasToken, limitRaised, walletDrained>>

TypeOK ==
    /\ tokenInSpan \in BOOLEAN
    /\ attackerHasToken \in BOOLEAN
    /\ limitRaised \in BOOLEAN
    /\ walletDrained \in BOOLEAN

Init ==
    /\ tokenInSpan = ~Hardened
    /\ attackerHasToken = FALSE
    /\ limitRaised = FALSE
    /\ walletDrained = FALSE

HarvestFromSigNoz ==
    /\ tokenInSpan = TRUE
    /\ attackerHasToken' = TRUE
    /\ UNCHANGED <<tokenInSpan, limitRaised, walletDrained>>

RaiseDailyLimit ==
    /\ attackerHasToken = TRUE
    /\ ~Hardened
    /\ limitRaised' = TRUE
    /\ UNCHANGED <<tokenInSpan, attackerHasToken, walletDrained>>

DrainViaMicroDeposit ==
    /\ limitRaised = TRUE
    /\ walletDrained' = TRUE
    /\ UNCHANGED <<tokenInSpan, attackerHasToken, limitRaised>>

Next ==
    \/ HarvestFromSigNoz
    \/ RaiseDailyLimit
    \/ DrainViaMicroDeposit

Spec == Init /\ [][Next]_vars

\* Safety: A leaked session token must never permit raising limits and draining the wallet.
NoUnauthorizedTokenDrain ==
    ~walletDrained

====
