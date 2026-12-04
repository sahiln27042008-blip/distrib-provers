---- MODULE OraStreamZombie ----
EXTENDS Naturals
VARIABLES streamDrops, status
vars == <<streamDrops, status>>
Init == /\ streamDrops = 0 /\ status = "running"
DropPastLimit == /\ streamDrops = 0 /\ streamDrops' = 6 /\ UNCHANGED status
Next == DropPastLimit \/ (streamDrops = 6 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoPermanentRunningAfterDrop == (streamDrops > 5) => (status # "running")
====
