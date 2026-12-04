---- MODULE AssuricAuditSplitFixed ----
EXTENDS Naturals
VARIABLES hazardWrites, auditAppends
vars == <<hazardWrites, auditAppends>>
Init == /\ hazardWrites = 0 /\ auditAppends = 0
AtomicMutateAndAudit == /\ hazardWrites = 0 /\ hazardWrites' = 1 /\ auditAppends' = 1
Next == AtomicMutateAndAudit \/ (hazardWrites = 1 /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
EveryWriteAudited == hazardWrites = auditAppends
====
