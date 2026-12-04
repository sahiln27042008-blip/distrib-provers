---- MODULE MethodRoeLeaseFixed ----
EXTENDS Naturals
VARIABLES roeAllowed, jackalRunning, noStrikeUpdated, epoch, jackalEpoch
vars == <<roeAllowed, jackalRunning, noStrikeUpdated, epoch, jackalEpoch>>
Init == /\ roeAllowed = TRUE /\ jackalRunning = FALSE /\ noStrikeUpdated = FALSE /\ epoch = 1 /\ jackalEpoch = 1
UpdateNoStrike ==
  /\ noStrikeUpdated = FALSE
  /\ noStrikeUpdated' = TRUE
  /\ roeAllowed' = FALSE
  /\ epoch' = epoch + 1
  /\ jackalRunning' = FALSE
  /\ UNCHANGED jackalEpoch
DispatchJackal ==
  /\ roeAllowed = TRUE
  /\ ~noStrikeUpdated
  /\ jackalEpoch = epoch
  /\ jackalRunning' = TRUE
  /\ UNCHANGED <<roeAllowed, noStrikeUpdated, epoch, jackalEpoch>>
Next == UpdateNoStrike \/ DispatchJackal \/ (noStrikeUpdated /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoActionOnNoStrike == ~(jackalRunning /\ noStrikeUpdated)
====
