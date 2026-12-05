---- MODULE MarloweCbrust ----
EXTENDS Naturals
VARIABLES maintainerAlive, activeWorkers

Init == maintainerAlive = TRUE /\ activeWorkers = 0

MysqlTcpRstPanic == maintainerAlive' = FALSE /\ UNCHANGED activeWorkers
UnfencedResume == activeWorkers' = activeWorkers + 1 /\ UNCHANGED maintainerAlive

Next == MysqlTcpRstPanic \/ UnfencedResume
Spec == Init /\ [][Next]_<<maintainerAlive, activeWorkers>>
SafeMaintainer == maintainerAlive = TRUE /\ activeWorkers <= 1
====
