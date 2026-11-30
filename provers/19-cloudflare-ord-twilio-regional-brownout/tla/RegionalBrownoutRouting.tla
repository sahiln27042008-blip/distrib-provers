---- MODULE RegionalBrownoutRouting ----
EXTENDS Naturals

CONSTANTS Hardened
VARIABLES globalProbeGreen, ordDegraded, trafficToOrd, regionalBlackhole

vars == <<globalProbeGreen, ordDegraded, trafficToOrd, regionalBlackhole>>

TypeOK ==
    /\ globalProbeGreen \in BOOLEAN
    /\ ordDegraded \in BOOLEAN
    /\ trafficToOrd \in BOOLEAN
    /\ regionalBlackhole \in BOOLEAN

Init ==
    /\ globalProbeGreen = TRUE
    /\ ordDegraded = FALSE
    /\ trafficToOrd = TRUE
    /\ regionalBlackhole = FALSE

OrdBrownoutStarts ==
    /\ ~ordDegraded
    /\ ordDegraded' = TRUE
    /\ IF Hardened
       THEN /\ trafficToOrd' = FALSE
            /\ regionalBlackhole' = FALSE
       ELSE /\ trafficToOrd' = TRUE
            /\ regionalBlackhole' = TRUE
    /\ UNCHANGED globalProbeGreen

Next ==
    OrdBrownoutStarts

Spec == Init /\ [][Next]_vars

\* Safety: Regional POP brownout must never keep routing client traffic into a blackhole.
NoBlindRegionalBlackhole ==
    ~(ordDegraded /\ trafficToOrd /\ regionalBlackhole)

====
