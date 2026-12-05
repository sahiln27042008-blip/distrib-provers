---- MODULE MarloweCbrustFixed ----
EXTENDS Naturals
VARIABLES maintainerAlive, activeWorkers, backoffCount

Init == maintainerAlive = TRUE /\ activeWorkers = 0 /\ backoffCount = 0

HandleMysqlErrorWithBackoff ==
  /\ backoffCount < 2
  /\ backoffCount' = backoffCount + 1
  /\ UNCHANGED <<maintainerAlive, activeWorkers>>

AcquireHostLease ==
  /\ activeWorkers = 0
  /\ activeWorkers' = 1
  /\ UNCHANGED <<maintainerAlive, backoffCount>>

ReleaseHostLease ==
  /\ activeWorkers = 1
  /\ activeWorkers' = 0
  /\ UNCHANGED <<maintainerAlive, backoffCount>>

Next == HandleMysqlErrorWithBackoff \/ AcquireHostLease \/ ReleaseHostLease
Spec == Init /\ [][Next]_<<maintainerAlive, activeWorkers, backoffCount>>
SafeMaintainer == maintainerAlive = TRUE /\ activeWorkers <= 1
====
