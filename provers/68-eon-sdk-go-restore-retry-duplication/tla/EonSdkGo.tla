---- MODULE EonSdkGo ----
EXTENDS Naturals
VARIABLES restoreCalls, unclosedBodies

Init == restoreCalls = 0 /\ unclosedBodies = 0

PostCommit503Retry ==
  /\ restoreCalls' = restoreCalls + 2
  /\ unclosedBodies' = unclosedBodies + 1

Next == PostCommit503Retry
Spec == Init /\ [][Next]_<<restoreCalls, unclosedBodies>>
SingleRestoreAndCleanBodies == restoreCalls <= 1 /\ unclosedBodies = 0
====
