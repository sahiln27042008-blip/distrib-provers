---- MODULE AeroC2Lease ----
EXTENDS Naturals
VARIABLES groundActive, onboardFailsafe, rfUp
vars == <<groundActive, onboardFailsafe, rfUp>>
Init == /\ groundActive = TRUE /\ onboardFailsafe = FALSE /\ rfUp = TRUE
RfDrop == /\ rfUp = TRUE /\ rfUp' = FALSE /\ onboardFailsafe' = TRUE /\ UNCHANGED groundActive
Next == RfDrop \/ (~rfUp /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleAuthority == ~(groundActive /\ onboardFailsafe)
====
