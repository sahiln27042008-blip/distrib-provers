---- MODULE OraStreamZombieFixed ----
EXTENDS Naturals
VARIABLES streamDrops, status
vars == <<streamDrops, status>>
Init == /\ streamDrops = 0 /\ status = "running"
ServerPersistsTerminal == /\ streamDrops = 0 /\ streamDrops' = 6 /\ status' = "completed"
Next == ServerPersistsTerminal \/ (streamDrops = 6 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoPermanentRunningAfterDrop == (streamDrops > 5) => (status # "running")
====
