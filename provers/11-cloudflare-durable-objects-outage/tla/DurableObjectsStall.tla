---- MODULE DurableObjectsStall ----
EXTENDS Naturals, Sequences

CONSTANTS Hardened, Actors
VARIABLES storageHealthy, ingressStatus, mutexHeld, leaseAge

vars == <<storageHealthy, ingressStatus, mutexHeld, leaseAge>>

TypeOK ==
    /\ storageHealthy \in BOOLEAN
    /\ ingressStatus \in {"GREEN_200", "DEGRADED_503"}
    /\ mutexHeld \in [Actors -> BOOLEAN]
    /\ leaseAge \in [Actors -> 0..3]

Init ==
    /\ storageHealthy = TRUE
    /\ ingressStatus = "GREEN_200"
    /\ mutexHeld = [a \in Actors |-> FALSE]
    /\ leaseAge = [a \in Actors |-> 0]

AcquireMutex(a) ==
    /\ ~mutexHeld[a]
    /\ mutexHeld' = [mutexHeld EXCEPT ![a] = TRUE]
    /\ leaseAge' = [leaseAge EXCEPT ![a] = 0]
    /\ UNCHANGED <<storageHealthy, ingressStatus>>

StorageStall ==
    /\ storageHealthy = TRUE
    /\ storageHealthy' = FALSE
    /\ ingressStatus' = IF Hardened THEN "DEGRADED_503" ELSE "GREEN_200"
    /\ UNCHANGED <<mutexHeld, leaseAge>>

TickOrphan(a) ==
    /\ mutexHeld[a]
    /\ ~storageHealthy
    /\ IF Hardened /\ leaseAge[a] >= 1
       THEN /\ mutexHeld' = [mutexHeld EXCEPT ![a] = FALSE]
            /\ leaseAge' = [leaseAge EXCEPT ![a] = 0]
       ELSE /\ leaseAge' = [leaseAge EXCEPT ![a] = IF @ < 3 THEN @ + 1 ELSE 3]
            /\ UNCHANGED mutexHeld
    /\ UNCHANGED <<storageHealthy, ingressStatus>>

RecoverStorage ==
    /\ ~storageHealthy
    /\ storageHealthy' = TRUE
    /\ ingressStatus' = "GREEN_200"
    /\ UNCHANGED <<mutexHeld, leaseAge>>

Next ==
    \/ StorageStall
    \/ RecoverStorage
    \/ \E a \in Actors : AcquireMutex(a) \/ TickOrphan(a)

Spec == Init /\ [][Next]_vars

\* Safety: Ingress must never report GREEN_200 while storage is stalled and an actor holds an orphaned mutex.
NoOrphanedMutexOnGreenHealth ==
    ~(~storageHealthy /\ ingressStatus = "GREEN_200" /\ \E a \in Actors : mutexHeld[a] /\ leaseAge[a] >= 1)

====
