---- MODULE CyrebroContainmentFixed ----
EXTENDS Naturals
VARIABLES rotations, seenKey, attempt
vars == <<rotations, seenKey, attempt>>
Init == /\ rotations = 0 /\ seenKey = FALSE /\ attempt = 0
RotateWithKey ==
  /\ attempt < 2 /\ attempt' = attempt + 1
  /\ IF ~seenKey THEN /\ seenKey' = TRUE /\ rotations' = rotations + 1 ELSE UNCHANGED <<seenKey, rotations>>
Next == RotateWithKey \/ (attempt = 2 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
AtMostOneRotation == rotations <= 1
====
