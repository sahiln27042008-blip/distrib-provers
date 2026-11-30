---- MODULE SpikeRecursionBlackout ----
EXTENDS Naturals

CONSTANTS Hardened, MaxWorkers
VARIABLES workersBusy, probeStatus, recursionDepth, fleetBlackout

vars == <<workersBusy, probeStatus, recursionDepth, fleetBlackout>>

TypeOK ==
    /\ workersBusy \in 0..MaxWorkers
    /\ probeStatus \in {"GREEN_200", "SHED_503"}
    /\ recursionDepth \in 0..3
    /\ fleetBlackout \in BOOLEAN

Init ==
    /\ workersBusy = 0
    /\ probeStatus = "GREEN_200"
    /\ recursionDepth = 0
    /\ fleetBlackout = FALSE

PoisonPillRecurse ==
    /\ workersBusy < MaxWorkers
    /\ IF Hardened /\ recursionDepth >= 2
       THEN /\ probeStatus' = "SHED_503"
            /\ UNCHANGED <<workersBusy, recursionDepth, fleetBlackout>>
       ELSE /\ workersBusy' = workersBusy + 1
            /\ recursionDepth' = IF recursionDepth < 3 THEN recursionDepth + 1 ELSE 3
            /\ IF workersBusy + 1 = MaxWorkers /\ ~Hardened
               THEN /\ fleetBlackout' = TRUE
                    /\ probeStatus' = "GREEN_200"
               ELSE UNCHANGED <<fleetBlackout, probeStatus>>

Next ==
    PoisonPillRecurse

Spec == Init /\ [][Next]_vars

\* Safety: Fleet blackout must never occur while the liveness probe still reports GREEN_200.
NoBlackoutWithGreenProbe ==
    ~(fleetBlackout /\ probeStatus = "GREEN_200")

====
