---- MODULE GaidlyOfflineSyncFixed ----
EXTENDS Naturals
VARIABLES serverStops, lostEdits, version
vars == <<serverStops, lostEdits, version>>
Init == /\ serverStops = 2 /\ lostEdits = 0 /\ version = 2
MergeWithVersion == /\ version = 2 /\ serverStops' = 3 /\ version' = 3 /\ UNCHANGED lostEdits
Next == MergeWithVersion \/ (version = 3 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoLostGroupEdit == lostEdits = 0
====
