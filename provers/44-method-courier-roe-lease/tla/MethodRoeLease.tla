---- MODULE MethodRoeLease ----
EXTENDS Naturals
VARIABLES roeAllowed, jackalRunning, noStrikeUpdated
vars == <<roeAllowed, jackalRunning, noStrikeUpdated>>
Init == /\ roeAllowed = TRUE /\ jackalRunning = FALSE /\ noStrikeUpdated = FALSE
DispatchJackal == /\ roeAllowed = TRUE /\ jackalRunning' = TRUE /\ UNCHANGED <<roeAllowed, noStrikeUpdated>>
UpdateNoStrike == /\ noStrikeUpdated = FALSE /\ noStrikeUpdated' = TRUE /\ roeAllowed' = FALSE /\ UNCHANGED jackalRunning
Next == DispatchJackal \/ UpdateNoStrike \/ (noStrikeUpdated /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoActionOnNoStrike == ~(jackalRunning /\ noStrikeUpdated)
====
