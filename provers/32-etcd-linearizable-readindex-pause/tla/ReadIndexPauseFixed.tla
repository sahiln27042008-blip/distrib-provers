---- MODULE ReadIndexPauseFixed ----
EXTENDS Integers

VARIABLES
  commitIndex,
  appliedIndex,
  readStarted,
  readIndex,
  minCommitAtStart,
  servedRev

vars == <<commitIndex, appliedIndex, readStarted, readIndex, minCommitAtStart, servedRev>>

Init ==
  /\ commitIndex = 1
  /\ appliedIndex = 1
  /\ readStarted = FALSE
  /\ readIndex = 0
  /\ minCommitAtStart = 0
  /\ servedRev = 0

WriteCommit ==
  /\ commitIndex = 1
  /\ commitIndex' = 2
  /\ UNCHANGED <<appliedIndex, readStarted, readIndex, minCommitAtStart, servedRev>>

\* Quorum-confirmed ReadIndex records commitIndex at read start
StartRead ==
  /\ readStarted = FALSE
  /\ readStarted' = TRUE
  /\ readIndex' = commitIndex
  /\ minCommitAtStart' = commitIndex
  /\ UNCHANGED <<commitIndex, appliedIndex, servedRev>>

ApplyEntry ==
  /\ appliedIndex < commitIndex
  /\ appliedIndex' = commitIndex
  /\ UNCHANGED <<commitIndex, readStarted, readIndex, minCommitAtStart, servedRev>>

\* Patched: linearizableReadLoop waits until appliedIndex >= readIndex
ServeLinearizableRead ==
  /\ readStarted = TRUE
  /\ servedRev = 0
  /\ appliedIndex >= readIndex
  /\ servedRev' = appliedIndex
  /\ UNCHANGED <<commitIndex, appliedIndex, readStarted, readIndex, minCommitAtStart>>

Idle ==
  /\ servedRev > 0
  /\ UNCHANGED vars

Next ==
  \/ WriteCommit
  \/ StartRead
  \/ ApplyEntry
  \/ ServeLinearizableRead
  \/ Idle

Spec == Init /\ [][Next]_vars

LinearizableRead == (servedRev > 0) => (servedRev >= minCommitAtStart)

====
