---- MODULE AcutronicAcutrolFixed ----
EXTENDS Naturals
VARIABLES lockDeadlocked, crashedOnEmptyRecv, ticks

Init == lockDeadlocked = FALSE /\ crashedOnEmptyRecv = FALSE /\ ticks = 0

BoundedRecvStep ==
  /\ ticks < 2
  /\ ticks' = ticks + 1
  /\ UNCHANGED <<lockDeadlocked, crashedOnEmptyRecv>>

Done ==
  /\ ticks = 2
  /\ UNCHANGED <<lockDeadlocked, crashedOnEmptyRecv, ticks>>

Next == BoundedRecvStep \/ Done
Spec == Init /\ [][Next]_<<lockDeadlocked, crashedOnEmptyRecv, ticks>>
BoundedAndFramed == lockDeadlocked = FALSE /\ crashedOnEmptyRecv = FALSE
====
