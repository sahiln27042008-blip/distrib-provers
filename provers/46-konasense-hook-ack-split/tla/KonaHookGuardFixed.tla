---- MODULE KonaHookGuardFixed ----
EXTENDS Naturals
VARIABLES policyDecision, actuatorRan, allowToken
vars == <<policyDecision, actuatorRan, allowToken>>
Init == /\ policyDecision = "DENY" /\ actuatorRan = FALSE /\ allowToken = FALSE
RunOnlyWithAllow == /\ policyDecision = "ALLOW" /\ allowToken = TRUE /\ actuatorRan' = TRUE /\ UNCHANGED <<policyDecision, allowToken>>
Idle == UNCHANGED vars
Next == RunOnlyWithAllow \/ Idle
Spec == Init /\ [][Next]_vars
NeverRunAfterDeny == ~(policyDecision = "DENY" /\ actuatorRan)
====
