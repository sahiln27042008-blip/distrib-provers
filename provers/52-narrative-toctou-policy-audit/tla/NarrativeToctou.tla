---- MODULE NarrativeToctou ----
EXTENDS Naturals
VARIABLES policyVer, reviewVer, approved
vars == <<policyVer, reviewVer, approved>>
Init == /\ policyVer = 1 /\ reviewVer = 1 /\ approved = FALSE
PolicyBump == /\ policyVer = 1 /\ policyVer' = 2 /\ UNCHANGED <<reviewVer, approved>>
ApproveStale == /\ approved = FALSE /\ approved' = TRUE /\ UNCHANGED <<policyVer, reviewVer>>
Next == PolicyBump \/ ApproveStale \/ (approved /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoStaleApproval == approved => (reviewVer = policyVer)
====
