---- MODULE AugmentLoadLeaseFixed ----
EXTENDS Naturals
VARIABLES bookings, locked
vars == <<bookings, locked>>
Init == /\ bookings = 0 /\ locked = FALSE
BookWithLease == /\ ~locked /\ locked' = TRUE /\ bookings' = 1
Next == BookWithLease \/ (locked /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
AtMostOneBooking == bookings <= 1
====
