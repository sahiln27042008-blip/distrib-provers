---- MODULE AcutronicAcutrol ----
EXTENDS Naturals
VARIABLES lockDeadlocked, crashedOnEmptyRecv

Init == lockDeadlocked = FALSE /\ crashedOnEmptyRecv = FALSE

StalledRecvHoldsLock == lockDeadlocked' = TRUE /\ UNCHANGED crashedOnEmptyRecv
EmptyRecvValueError == crashedOnEmptyRecv' = TRUE /\ UNCHANGED lockDeadlocked

Next == StalledRecvHoldsLock \/ EmptyRecvValueError
Spec == Init /\ [][Next]_<<lockDeadlocked, crashedOnEmptyRecv>>
BoundedAndFramed == lockDeadlocked = FALSE /\ crashedOnEmptyRecv = FALSE
====
