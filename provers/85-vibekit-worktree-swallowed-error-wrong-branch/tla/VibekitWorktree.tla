---- MODULE VibekitWorktree ----
EXTENDS Naturals

VARIABLES worktree, unpushed, ranOn, calls
vars == <<worktree, unpushed, ranOn, calls>>

Init == worktree = FALSE /\ unpushed = 1 /\ ranOn = "none" /\ calls = 0

Call ==
  /\ calls < 2
  /\ calls' = calls + 1
  /\ IF worktree
     THEN /\ ranOn' = "main"
          /\ UNCHANGED <<worktree, unpushed>>
     ELSE /\ worktree' = TRUE
          /\ unpushed' = 0
          /\ ranOn' = "feat"

Done == calls = 2 /\ UNCHANGED vars
Next == Call \/ Done
Spec == Init /\ [][Next]_vars

RightBranch == ranOn \in {"none", "feat"}
NoCommitLoss == unpushed = 1
====
