---- MODULE EonSdkGoFixed ----
EXTENDS Naturals
VARIABLES restoreCalls, unclosedBodies, keySeen

Init == restoreCalls = 0 /\ unclosedBodies = 0 /\ keySeen = FALSE

RestoreWithIdempotencyKey ==
  /\ keySeen = FALSE
  /\ keySeen' = TRUE
  /\ restoreCalls' = restoreCalls + 1
  /\ UNCHANGED unclosedBodies

RetryDeduplicated ==
  /\ keySeen = TRUE
  /\ UNCHANGED <<restoreCalls, unclosedBodies, keySeen>>

Next == RestoreWithIdempotencyKey \/ RetryDeduplicated
Spec == Init /\ [][Next]_<<restoreCalls, unclosedBodies, keySeen>>
SingleRestoreAndCleanBodies == restoreCalls <= 1 /\ unclosedBodies = 0
====
