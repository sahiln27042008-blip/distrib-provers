---- MODULE LetpayToctouFixed ----
EXTENDS Integers

VARIABLES balance, pc1, pc2, lockHeld, seenKey

Init ==
  /\ balance = 10
  /\ pc1 = "IDLE"
  /\ pc2 = "IDLE"
  /\ lockHeld = FALSE
  /\ seenKey = FALSE

AtomicPay1 ==
  /\ pc1 = "IDLE"
  /\ ~lockHeld
  /\ IF ~seenKey /\ balance >= 7
       THEN /\ balance' = balance - 7
            /\ seenKey' = TRUE
       ELSE /\ UNCHANGED <<balance, seenKey>>
  /\ pc1' = "DONE"
  /\ UNCHANGED <<pc2, lockHeld>>

AtomicPay2 ==
  /\ pc2 = "IDLE"
  /\ ~lockHeld
  /\ IF ~seenKey /\ balance >= 7
       THEN /\ balance' = balance - 7
            /\ seenKey' = TRUE
       ELSE /\ UNCHANGED <<balance, seenKey>>
  /\ pc2' = "DONE"
  /\ UNCHANGED <<pc1, lockHeld>>

Done ==
  /\ pc1 = "DONE"
  /\ pc2 = "DONE"
  /\ UNCHANGED <<balance, pc1, pc2, lockHeld, seenKey>>

Next == AtomicPay1 \/ AtomicPay2 \/ Done

NonNegativeBalance == balance >= 0
====
