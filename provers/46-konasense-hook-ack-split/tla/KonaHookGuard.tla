---- MODULE KonaHookGuard ----
EXTENDS Naturals
VARIABLES policyDecision, actuatorRan
vars == <<policyDecision, actuatorRan>>
Init == /\ policyDecision = "DENY" /\ actuatorRan = FALSE
FailOpenOnTimeout == /\ policyDecision = "DENY" /\ actuatorRan' = TRUE /\ UNCHANGED policyDecision
Next == FailOpenOnTimeout \/ (actuatorRan /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NeverRunAfterDeny == ~(policyDecision = "DENY" /\ actuatorRan)
====
