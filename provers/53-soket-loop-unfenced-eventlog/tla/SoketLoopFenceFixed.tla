---- MODULE SoketLoopFenceFixed ----
EXTENDS Naturals
VARIABLES activeEpoch, logLen
vars == <<activeEpoch, logLen>>
Init == /\ activeEpoch = 2 /\ logLen = 0
FencedAppend(e) == /\ logLen = 0 /\ e = activeEpoch /\ logLen' = 1 /\ UNCHANGED activeEpoch
Next == FencedAppend(1) \/ FencedAppend(2) \/ (logLen = 1 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
AtMostOneAppend == logLen <= 1
====
