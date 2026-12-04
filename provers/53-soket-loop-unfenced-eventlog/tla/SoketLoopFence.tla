---- MODULE SoketLoopFence ----
EXTENDS Naturals
VARIABLES writerA, writerB, logLen
vars == <<writerA, writerB, logLen>>
Init == /\ writerA = TRUE /\ writerB = TRUE /\ logLen = 0
BothAppend == /\ logLen = 0 /\ logLen' = 2 /\ UNCHANGED <<writerA, writerB>>
Next == BothAppend \/ (logLen = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
AtMostOneAppend == logLen <= 1
====
