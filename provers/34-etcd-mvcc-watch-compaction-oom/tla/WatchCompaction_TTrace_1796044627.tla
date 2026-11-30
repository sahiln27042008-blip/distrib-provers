---- MODULE WatchCompaction_TTrace_1796044627 ----
EXTENDS Sequences, TLCExt, Toolbox, WatchCompaction, Naturals, TLC

_expression ==
    LET WatchCompaction_TEExpression == INSTANCE WatchCompaction_TEExpression
    IN WatchCompaction_TEExpression!expression
----

_trace ==
    LET WatchCompaction_TETrace == INSTANCE WatchCompaction_TETrace
    IN WatchCompaction_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        compactedSent = (FALSE)
        /\
        watcherMinRev = (1)
        /\
        silentGap = (TRUE)
        /\
        victimBacklog = (2)
        /\
        currentRev = (3)
        /\
        compactMainRev = (3)
        /\
        chFull = (TRUE)
    )
----

_init ==
    /\ victimBacklog = _TETrace[1].victimBacklog
    /\ chFull = _TETrace[1].chFull
    /\ watcherMinRev = _TETrace[1].watcherMinRev
    /\ currentRev = _TETrace[1].currentRev
    /\ compactMainRev = _TETrace[1].compactMainRev
    /\ compactedSent = _TETrace[1].compactedSent
    /\ silentGap = _TETrace[1].silentGap
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ victimBacklog  = _TETrace[i].victimBacklog
        /\ victimBacklog' = _TETrace[j].victimBacklog
        /\ chFull  = _TETrace[i].chFull
        /\ chFull' = _TETrace[j].chFull
        /\ watcherMinRev  = _TETrace[i].watcherMinRev
        /\ watcherMinRev' = _TETrace[j].watcherMinRev
        /\ currentRev  = _TETrace[i].currentRev
        /\ currentRev' = _TETrace[j].currentRev
        /\ compactMainRev  = _TETrace[i].compactMainRev
        /\ compactMainRev' = _TETrace[j].compactMainRev
        /\ compactedSent  = _TETrace[i].compactedSent
        /\ compactedSent' = _TETrace[j].compactedSent
        /\ silentGap  = _TETrace[i].silentGap
        /\ silentGap' = _TETrace[j].silentGap

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("WatchCompaction_TTrace_1796044627.json", _TETrace)

=============================================================================

 Note that you can extract this module `WatchCompaction_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `WatchCompaction_TEExpression.tla` file takes precedence 
  over the module `WatchCompaction_TEExpression` below).

---- MODULE WatchCompaction_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, WatchCompaction, Naturals, TLC

expression == 
    [
        \* To hide variables of the `WatchCompaction` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        victimBacklog |-> victimBacklog
        ,chFull |-> chFull
        ,watcherMinRev |-> watcherMinRev
        ,currentRev |-> currentRev
        ,compactMainRev |-> compactMainRev
        ,compactedSent |-> compactedSent
        ,silentGap |-> silentGap
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_victimBacklogUnchanged |-> victimBacklog = victimBacklog'
        
        \* Format the `victimBacklog` variable as Json value.
        \* ,_victimBacklogJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(victimBacklog)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_victimBacklogModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].victimBacklog # _TETrace[s-1].victimBacklog
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE WatchCompaction_TETrace ----
\*EXTENDS IOUtils, WatchCompaction, TLC
\*
\*trace == IODeserialize("WatchCompaction_TTrace_1796044627.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE WatchCompaction_TETrace ----
EXTENDS WatchCompaction, TLC

trace == 
    <<
    ([compactedSent |-> FALSE,watcherMinRev |-> 1,silentGap |-> FALSE,victimBacklog |-> 0,currentRev |-> 1,compactMainRev |-> 1,chFull |-> TRUE]),
    ([compactedSent |-> FALSE,watcherMinRev |-> 1,silentGap |-> FALSE,victimBacklog |-> 0,currentRev |-> 3,compactMainRev |-> 3,chFull |-> TRUE]),
    ([compactedSent |-> FALSE,watcherMinRev |-> 1,silentGap |-> FALSE,victimBacklog |-> 1,currentRev |-> 3,compactMainRev |-> 3,chFull |-> TRUE]),
    ([compactedSent |-> FALSE,watcherMinRev |-> 1,silentGap |-> TRUE,victimBacklog |-> 2,currentRev |-> 3,compactMainRev |-> 3,chFull |-> TRUE])
    >>
----


=============================================================================

---- CONFIG WatchCompaction_TTrace_1796044627 ----

INVARIANT
    _inv

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Mon Nov 30 18:47:08 IST 2026