---- MODULE NarrativeToctouFixed ----
EXTENDS Naturals
VARIABLES policyVer, reviewVer, approved
vars == <<policyVer, reviewVer, approved>>
Init == /\ policyVer = 1 /\ reviewVer = 1 /\ approved = FALSE
ApproveChecked == /\ approved = FALSE /\ reviewVer = policyVer /\ approved' = TRUE /\ UNCHANGED <<policyVer, reviewVer>>
Next == ApproveChecked \/ (approved /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoStaleApproval == approved => (reviewVer = policyVer)
====
