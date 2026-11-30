---- MODULE ReadIndexPause ----
EXTENDS Integers

VARIABLES
  commitIndex,   \* Cluster committed revision (1 -> 2 on write)
  appliedIndex,  \* Local node applied revision
  readStarted,   \* TRUE once client initiated linearizable read
  minCommitAtStart,
  servedRev      \* 0 until read completes, else revision returned

vars == <<commitIndex, appliedIndex, readStarted, minCommitAtStart, servedRev>>

Init ==
  /\ commitIndex = 1
  /\ appliedIndex = 1
  /\ readStarted = FALSE
  /\ minCommitAtStart = 0
  /\ servedRev = 0

\* New write commits revision 2 on quorum before read starts
WriteCommit ==
  /\ commitIndex = 1
  /\ commitIndex' = 2
  /\ UNCHANGED <<appliedIndex, readStarted, minCommitAtStart, servedRev>>

\* Client starts a linearizable read after commitIndex = 2
StartRead ==
  /\ readStarted = FALSE
  /\ readStarted' = TRUE
  /\ minCommitAtStart' = commitIndex
  /\ UNCHANGED <<commitIndex, appliedIndex, servedRev>>

\* Buggy path: paused/lagging node serves local appliedIndex without waiting for readIndex <= appliedIndex
ServeStaleRead ==
  /\ readStarted = TRUE
  /\ servedRev = 0
  /\ servedRev' = appliedIndex
  /\ UNCHANGED <<commitIndex, appliedIndex, readStarted, minCommitAtStart>>

ApplyEntry ==
  /\ appliedIndex < commitIndex
  /\ appliedIndex' = commitIndex
  /\ UNCHANGED <<commitIndex, readStarted, minCommitAtStart, servedRev>>

Idle ==
  /\ servedRev > 0
  /\ UNCHANGED vars

Next ==
  \/ WriteCommit
  \/ StartRead
  \/ ServeStaleRead
  \/ ApplyEntry
  \/ Idle

Spec == Init /\ [][Next]_vars

LinearizableRead == (servedRev > 0) => (servedRev >= minCommitAtStart)

====
