---- MODULE PsnThunderingHerd ----
EXTENDS Naturals

CONSTANTS Hardened, MaxSlots, AuthReserve
VARIABLES downloadUsed, authUsed, authStarved

vars == <<downloadUsed, authUsed, authStarved>>

TypeOK ==
    /\ downloadUsed \in 0..MaxSlots
    /\ authUsed \in 0..MaxSlots
    /\ downloadUsed + authUsed <= MaxSlots
    /\ authStarved \in BOOLEAN

Init ==
    /\ downloadUsed = 0
    /\ authUsed = 0
    /\ authStarved = FALSE

FirmwareBurst ==
    LET maxDl == IF Hardened THEN MaxSlots - AuthReserve ELSE MaxSlots
    IN  /\ downloadUsed + authUsed < MaxSlots
        /\ downloadUsed < maxDl
        /\ downloadUsed' = downloadUsed + 1
        /\ UNCHANGED <<authUsed, authStarved>>

AuthRequest ==
    IF downloadUsed + authUsed < MaxSlots
    THEN /\ authUsed' = authUsed + 1
         /\ UNCHANGED <<downloadUsed, authStarved>>
    ELSE /\ authStarved' = TRUE
         /\ UNCHANGED <<downloadUsed, authUsed>>

ReleaseDownload ==
    /\ downloadUsed > 0
    /\ downloadUsed' = downloadUsed - 1
    /\ UNCHANGED <<authUsed, authStarved>>

Next ==
    \/ FirmwareBurst
    \/ AuthRequest
    \/ ReleaseDownload

Spec == Init /\ [][Next]_vars

\* Safety: Mandatory firmware downloads must never starve core authentication below AuthReserve.
NoAuthStarvation ==
    ~(authStarved /\ authUsed < AuthReserve)

====
