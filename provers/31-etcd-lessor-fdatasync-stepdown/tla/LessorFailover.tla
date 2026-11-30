---- MODULE LessorFailover ----
EXTENDS Integers

VARIABLES
  raftTerm,          \* Current cluster Raft term (1 -> 2 on leader failover)
  leader1RevokePend, \* TRUE if old leader (term 1) queued Revoke before fdatasync stall
  leaseAlive,        \* TRUE if lease is currently valid/renewed
  renewedInTerm2,    \* TRUE if new leader (term 2) renewed the lease
  staleRevoked       \* TRUE if old leader's stale Revoke committed after term-2 renew

vars == <<raftTerm, leader1RevokePend, leaseAlive, renewedInTerm2, staleRevoked>>

Init ==
  /\ raftTerm = 1
  /\ leader1RevokePend = FALSE
  /\ leaseAlive = TRUE
  /\ renewedInTerm2 = FALSE
  /\ staleRevoked = FALSE

\* Old leader sees local expiry and starts Revoke, then stalls in fdatasync
OldLeaderStartRevoke ==
  /\ raftTerm = 1
  /\ leader1RevokePend = FALSE
  /\ leader1RevokePend' = TRUE
  /\ UNCHANGED <<raftTerm, leaseAlive, renewedInTerm2, staleRevoked>>

\* Failover to term 2; new leader promotes and renews the lease
FailoverAndRenew ==
  /\ raftTerm = 1
  /\ raftTerm' = 2
  /\ leaseAlive' = TRUE
  /\ renewedInTerm2' = TRUE
  /\ UNCHANGED <<leader1RevokePend, staleRevoked>>

\* Old leader wakes from fdatasync stall without checking term/demotec and commits Revoke
OldLeaderFinishRevoke ==
  /\ leader1RevokePend = TRUE
  /\ leader1RevokePend' = FALSE
  /\ leaseAlive' = FALSE
  /\ staleRevoked' = IF renewedInTerm2 THEN TRUE ELSE staleRevoked
  /\ UNCHANGED <<raftTerm, renewedInTerm2>>

Idle ==
  /\ raftTerm = 2
  /\ leader1RevokePend = FALSE
  /\ UNCHANGED vars

Next ==
  \/ OldLeaderStartRevoke
  \/ FailoverAndRenew
  \/ OldLeaderFinishRevoke
  \/ Idle

Spec == Init /\ [][Next]_vars

NoStaleRevokeAfterRenew == staleRevoked = FALSE

====
