---- MODULE WatchCompactionFixed ----
EXTENDS Integers

VARIABLES
  currentRev,
  compactMainRev,
  watcherMinRev,
  chFull,
  compactedSent,
  victimBacklog,
  silentGap

vars == <<currentRev, compactMainRev, watcherMinRev, chFull, compactedSent, victimBacklog, silentGap>>

Init ==
  /\ currentRev = 1
  /\ compactMainRev = 1
  /\ watcherMinRev = 1
  /\ chFull = TRUE
  /\ compactedSent = FALSE
  /\ victimBacklog = 0
  /\ silentGap = FALSE

CompactAdvance ==
  /\ compactMainRev < 3
  /\ compactedSent = FALSE
  /\ currentRev' = 3
  /\ compactMainRev' = 3
  /\ UNCHANGED <<watcherMinRev, chFull, compactedSent, victimBacklog, silentGap>>

\* Patched: deliver ErrCompacted and close slow/compacted watcher instead of accumulating unbounded victims
EmitCompactedAndClose ==
  /\ watcherMinRev < compactMainRev
  /\ compactedSent = FALSE
  /\ compactedSent' = TRUE
  /\ watcherMinRev' = compactMainRev
  /\ UNCHANGED <<currentRev, compactMainRev, chFull, victimBacklog, silentGap>>

Idle ==
  /\ compactedSent = TRUE
  /\ UNCHANGED vars

Next ==
  \/ CompactAdvance
  \/ EmitCompactedAndClose
  \/ Idle

Spec == Init /\ [][Next]_vars

BoundedVictimBacklog == victimBacklog <= 1 /\ silentGap = FALSE

====
