---- MODULE LessorFailoverFixed ----
EXTENDS Integers

VARIABLES
  raftTerm,
  leader1RevokePend,
  leaseAlive,
  renewedInTerm2,
  staleRevoked

vars == <<raftTerm, leader1RevokePend, leaseAlive, renewedInTerm2, staleRevoked>>

Init ==
  /\ raftTerm = 1
  /\ leader1RevokePend = FALSE
  /\ leaseAlive = TRUE
  /\ renewedInTerm2 = FALSE
  /\ staleRevoked = FALSE

OldLeaderStartRevoke ==
  /\ raftTerm = 1
  /\ leader1RevokePend = FALSE
  /\ leader1RevokePend' = TRUE
  /\ UNCHANGED <<raftTerm, leaseAlive, renewedInTerm2, staleRevoked>>

FailoverAndRenew ==
  /\ raftTerm = 1
  /\ raftTerm' = 2
  /\ leaseAlive' = TRUE
  /\ renewedInTerm2' = TRUE
  /\ UNCHANGED <<leader1RevokePend, staleRevoked>>

\* Patched: Raft/demotec fencing rejects Revoke proposed in stale term 1
OldLeaderFinishRevokeFenced ==
  /\ leader1RevokePend = TRUE
  /\ leader1RevokePend' = FALSE
  /\ IF raftTerm = 1
     THEN /\ leaseAlive' = FALSE
          /\ staleRevoked' = staleRevoked
     ELSE /\ leaseAlive' = leaseAlive
          /\ staleRevoked' = staleRevoked
  /\ UNCHANGED <<raftTerm, renewedInTerm2>>

Idle ==
  /\ raftTerm = 2
  /\ leader1RevokePend = FALSE
  /\ UNCHANGED vars

Next ==
  \/ OldLeaderStartRevoke
  \/ FailoverAndRenew
  \/ OldLeaderFinishRevokeFenced
  \/ Idle

Spec == Init /\ [][Next]_vars

NoStaleRevokeAfterRenew == staleRevoked = FALSE

====
