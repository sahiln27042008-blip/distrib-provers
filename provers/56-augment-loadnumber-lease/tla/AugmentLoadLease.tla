---- MODULE AugmentLoadLease ----
EXTENDS Naturals
VARIABLES bookings
Init == bookings = 0
VoiceAndEmailBook == bookings = 0 /\ bookings' = 2
Next == VoiceAndEmailBook \/ (bookings = 2 /\ UNCHANGED bookings)
Spec == Init /\ [][Next]_bookings
AtMostOneBooking == bookings <= 1
====
