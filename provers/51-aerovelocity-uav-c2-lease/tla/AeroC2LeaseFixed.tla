---- MODULE AeroC2LeaseFixed ----
EXTENDS Naturals
VARIABLES groundActive, onboardFailsafe, rfUp, epoch
vars == <<groundActive, onboardFailsafe, rfUp, epoch>>
Init == /\ groundActive = TRUE /\ onboardFailsafe = FALSE /\ rfUp = TRUE /\ epoch = 1
RfDropFenced == /\ rfUp = TRUE /\ rfUp' = FALSE /\ groundActive' = FALSE /\ onboardFailsafe' = TRUE /\ epoch' = epoch + 1
Next == RfDropFenced \/ (~rfUp /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
SingleAuthority == ~(groundActive /\ onboardFailsafe)
====
