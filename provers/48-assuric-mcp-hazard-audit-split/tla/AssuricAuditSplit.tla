---- MODULE AssuricAuditSplit ----
EXTENDS Naturals
VARIABLES hazardWrites, auditAppends
vars == <<hazardWrites, auditAppends>>
Init == /\ hazardWrites = 0 /\ auditAppends = 0
MutateWithoutAudit == /\ hazardWrites = 0 /\ hazardWrites' = 1 /\ UNCHANGED auditAppends
Next == MutateWithoutAudit \/ (hazardWrites = 1 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
EveryWriteAudited == hazardWrites = auditAppends
====
