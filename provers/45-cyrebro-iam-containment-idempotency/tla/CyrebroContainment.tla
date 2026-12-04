---- MODULE CyrebroContainment ----
EXTENDS Naturals
VARIABLES rotations, attempt
vars == <<rotations, attempt>>
Init == /\ rotations = 0 /\ attempt = 0
RotateAndDropAck == /\ attempt < 2 /\ attempt' = attempt + 1 /\ rotations' = rotations + 1
Next == RotateAndDropAck \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
AtMostOneRotation == rotations <= 1
====
