---- MODULE GaidlyOfflineSync ----
EXTENDS Naturals
VARIABLES serverStops, lostEdits
vars == <<serverStops, lostEdits>>
Init == /\ serverStops = 2 /\ lostEdits = 0
BlindOverwrite == /\ lostEdits = 0 /\ serverStops' = 1 /\ lostEdits' = 1
Next == BlindOverwrite \/ (lostEdits = 1 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoLostGroupEdit == lostEdits = 0
====
