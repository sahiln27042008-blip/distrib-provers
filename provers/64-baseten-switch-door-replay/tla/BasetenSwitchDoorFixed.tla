---- MODULE BasetenSwitchDoorFixed ----
EXTENDS Naturals
VARIABLES routerCommits, fallbackCommits, committed

Init ==
  /\ routerCommits = 0
  /\ fallbackCommits = 0
  /\ committed = FALSE

RouterCommitOnce ==
  /\ committed = FALSE
  /\ committed' = TRUE
  /\ routerCommits' = routerCommits + 1
  /\ UNCHANGED fallbackCommits

RefuseBlindPostReplay ==
  /\ committed = TRUE
  /\ UNCHANGED <<routerCommits, fallbackCommits, committed>>

Next == RouterCommitOnce \/ RefuseBlindPostReplay
Spec == Init /\ [][Next]_<<routerCommits, fallbackCommits, committed>>
AtMostOneUpstreamCommit == (routerCommits + fallbackCommits) <= 1
====
