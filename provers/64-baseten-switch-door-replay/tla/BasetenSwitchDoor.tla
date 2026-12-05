---- MODULE BasetenSwitchDoor ----
EXTENDS Naturals
VARIABLES routerCommits, fallbackCommits

Init == routerCommits = 0 /\ fallbackCommits = 0

RouterCommitThenRstReplay ==
  /\ routerCommits' = routerCommits + 1
  /\ fallbackCommits' = fallbackCommits + 1

Next == RouterCommitThenRstReplay
Spec == Init /\ [][Next]_<<routerCommits, fallbackCommits>>
AtMostOneUpstreamCommit == (routerCommits + fallbackCommits) <= 1
====
