---- MODULE ReadIndexPause_TTrace_1796044622 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, ReadIndexPause

_expression ==
    LET ReadIndexPause_TEExpression == INSTANCE ReadIndexPause_TEExpression
    IN ReadIndexPause_TEExpression!expression
----

_trace ==
    LET ReadIndexPause_TETrace == INSTANCE ReadIndexPause_TETrace
    IN ReadIndexPause_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        minCommitAtStart = (2)
        /\
        readStarted = (TRUE)
        /\
        servedRev = (1)
        /\
        appliedIndex = (1)
        /\
        commitIndex = (2)
    )
----

_init ==
    /\ appliedIndex = _TETrace[1].appliedIndex
    /\ servedRev = _TETrace[1].servedRev
    /\ commitIndex = _TETrace[1].commitIndex
    /\ minCommitAtStart = _TETrace[1].minCommitAtStart
    /\ readStarted = _TETrace[1].readStarted
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ appliedIndex  = _TETrace[i].appliedIndex
        /\ appliedIndex' = _TETrace[j].appliedIndex
        /\ servedRev  = _TETrace[i].servedRev
        /\ servedRev' = _TETrace[j].servedRev
        /\ commitIndex  = _TETrace[i].commitIndex
        /\ commitIndex' = _TETrace[j].commitIndex
        /\ minCommitAtStart  = _TETrace[i].minCommitAtStart
        /\ minCommitAtStart' = _TETrace[j].minCommitAtStart
        /\ readStarted  = _TETrace[i].readStarted
        /\ readStarted' = _TETrace[j].readStarted

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("ReadIndexPause_TTrace_1796044622.json", _TETrace)

=============================================================================

 Note that you can extract this module `ReadIndexPause_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `ReadIndexPause_TEExpression.tla` file takes precedence 
  over the module `ReadIndexPause_TEExpression` below).

---- MODULE ReadIndexPause_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, ReadIndexPause

expression == 
    [
        \* To hide variables of the `ReadIndexPause` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        appliedIndex |-> appliedIndex
        ,servedRev |-> servedRev
        ,commitIndex |-> commitIndex
        ,minCommitAtStart |-> minCommitAtStart
        ,readStarted |-> readStarted
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_appliedIndexUnchanged |-> appliedIndex = appliedIndex'
        
        \* Format the `appliedIndex` variable as Json value.
        \* ,_appliedIndexJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(appliedIndex)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_appliedIndexModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].appliedIndex # _TETrace[s-1].appliedIndex
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE ReadIndexPause_TETrace ----
\*EXTENDS IOUtils, TLC, ReadIndexPause
\*
\*trace == IODeserialize("ReadIndexPause_TTrace_1796044622.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE ReadIndexPause_TETrace ----
EXTENDS TLC, ReadIndexPause

trace == 
    <<
    ([minCommitAtStart |-> 0,readStarted |-> FALSE,servedRev |-> 0,appliedIndex |-> 1,commitIndex |-> 1]),
    ([minCommitAtStart |-> 0,readStarted |-> FALSE,servedRev |-> 0,appliedIndex |-> 1,commitIndex |-> 2]),
    ([minCommitAtStart |-> 2,readStarted |-> TRUE,servedRev |-> 0,appliedIndex |-> 1,commitIndex |-> 2]),
    ([minCommitAtStart |-> 2,readStarted |-> TRUE,servedRev |-> 1,appliedIndex |-> 1,commitIndex |-> 2])
    >>
----


=============================================================================

---- CONFIG ReadIndexPause_TTrace_1796044622 ----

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
\* Generated on Mon Nov 30 18:47:03 IST 2026