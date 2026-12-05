---- MODULE InSpaceNovaBridge_TTrace_1796478367 ----
EXTENDS InSpaceNovaBridge, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET InSpaceNovaBridge_TEExpression == INSTANCE InSpaceNovaBridge_TEExpression
    IN InSpaceNovaBridge_TEExpression!expression
----

_trace ==
    LET InSpaceNovaBridge_TETrace == INSTANCE InSpaceNovaBridge_TETrace
    IN InSpaceNovaBridge_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        pagesCreated = (2)
        /\
        lostUpdates = (0)
    )
----

_init ==
    /\ lostUpdates = _TETrace[1].lostUpdates
    /\ pagesCreated = _TETrace[1].pagesCreated
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ lostUpdates  = _TETrace[i].lostUpdates
        /\ lostUpdates' = _TETrace[j].lostUpdates
        /\ pagesCreated  = _TETrace[i].pagesCreated
        /\ pagesCreated' = _TETrace[j].pagesCreated

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("InSpaceNovaBridge_TTrace_1796478367.json", _TETrace)

=============================================================================

 Note that you can extract this module `InSpaceNovaBridge_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `InSpaceNovaBridge_TEExpression.tla` file takes precedence 
  over the module `InSpaceNovaBridge_TEExpression` below).

---- MODULE InSpaceNovaBridge_TEExpression ----
EXTENDS InSpaceNovaBridge, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `InSpaceNovaBridge` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        lostUpdates |-> lostUpdates
        ,pagesCreated |-> pagesCreated
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_lostUpdatesUnchanged |-> lostUpdates = lostUpdates'
        
        \* Format the `lostUpdates` variable as Json value.
        \* ,_lostUpdatesJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(lostUpdates)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_lostUpdatesModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].lostUpdates # _TETrace[s-1].lostUpdates
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE InSpaceNovaBridge_TETrace ----
\*EXTENDS InSpaceNovaBridge, IOUtils, TLC
\*
\*trace == IODeserialize("InSpaceNovaBridge_TTrace_1796478367.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE InSpaceNovaBridge_TETrace ----
EXTENDS InSpaceNovaBridge, TLC

trace == 
    <<
    ([pagesCreated |-> 0,lostUpdates |-> 0]),
    ([pagesCreated |-> 2,lostUpdates |-> 0])
    >>
----


=============================================================================

---- CONFIG InSpaceNovaBridge_TTrace_1796478367 ----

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
\* Generated on Sat Dec 05 19:16:08 IST 2026