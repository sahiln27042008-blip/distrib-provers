---- MODULE LetpayToctou ----
EXTENDS Integers

VARIABLES balance, pc1, pc2, snap1, snap2

Init ==
  /\ balance = 10
  /\ pc1 = "READ"
  /\ pc2 = "READ"
  /\ snap1 = 0
  /\ snap2 = 0

Read1 ==
  /\ pc1 = "READ"
  /\ snap1' = balance
  /\ pc1' = "COMMIT"
  /\ UNCHANGED <<balance, pc2, snap2>>

Read2 ==
  /\ pc2 = "READ"
  /\ snap2' = balance
  /\ pc2' = "COMMIT"
  /\ UNCHANGED <<balance, pc1, snap1>>

Commit1 ==
  /\ pc1 = "COMMIT"
  /\ snap1 >= 7
  /\ balance' = balance - 7
  /\ pc1' = "DONE"
  /\ UNCHANGED <<pc2, snap1, snap2>>

Commit2 ==
  /\ pc2 = "COMMIT"
  /\ snap2 >= 7
  /\ balance' = balance - 7
  /\ pc2' = "DONE"
  /\ UNCHANGED <<pc1, snap1, snap2>>

Next == Read1 \/ Read2 \/ Commit1 \/ Commit2

NonNegativeBalance == balance >= 0
====
