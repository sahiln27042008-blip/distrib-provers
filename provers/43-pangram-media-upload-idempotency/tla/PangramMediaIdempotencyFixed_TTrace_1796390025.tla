---- MODULE PangramMediaIdempotencyFixed_TTrace_1796390025 ----
EXTENDS Sequences, TLCExt, PangramMediaIdempotencyFixed, Toolbox, Naturals, TLC

_expression ==
    LET PangramMediaIdempotencyFixed_TEExpression == INSTANCE PangramMediaIdempotencyFixed_TEExpression
    IN PangramMediaIdempotencyFixed_TEExpression!expression
----

_trace ==
    LET PangramMediaIdempotencyFixed_TETrace == INSTANCE PangramMediaIdempotencyFixed_TETrace
    IN PangramMediaIdempotencyFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        tasksCreated = (1)
        /\
        seenKey = (TRUE)
        /\
        attempt = (2)
        /\
        creditsCharged = (1)
    )
----

_init ==
    /\ seenKey = _TETrace[1].seenKey
    /\ creditsCharged = _TETrace[1].creditsCharged
    /\ tasksCreated = _TETrace[1].tasksCreated
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ seenKey  = _TETrace[i].seenKey
        /\ seenKey' = _TETrace[j].seenKey
        /\ creditsCharged  = _TETrace[i].creditsCharged
        /\ creditsCharged' = _TETrace[j].creditsCharged
        /\ tasksCreated  = _TETrace[i].tasksCreated
        /\ tasksCreated' = _TETrace[j].tasksCreated
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("PangramMediaIdempotencyFixed_TTrace_1796390025.json", _TETrace)

=============================================================================

 Note that you can extract this module `PangramMediaIdempotencyFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `PangramMediaIdempotencyFixed_TEExpression.tla` file takes precedence 
  over the module `PangramMediaIdempotencyFixed_TEExpression` below).

---- MODULE PangramMediaIdempotencyFixed_TEExpression ----
EXTENDS Sequences, TLCExt, PangramMediaIdempotencyFixed, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `PangramMediaIdempotencyFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        seenKey |-> seenKey
        ,creditsCharged |-> creditsCharged
        ,tasksCreated |-> tasksCreated
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_seenKeyUnchanged |-> seenKey = seenKey'
        
        \* Format the `seenKey` variable as Json value.
        \* ,_seenKeyJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(seenKey)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_seenKeyModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].seenKey # _TETrace[s-1].seenKey
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE PangramMediaIdempotencyFixed_TETrace ----
\*EXTENDS IOUtils, PangramMediaIdempotencyFixed, TLC
\*
\*trace == IODeserialize("PangramMediaIdempotencyFixed_TTrace_1796390025.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE PangramMediaIdempotencyFixed_TETrace ----
EXTENDS PangramMediaIdempotencyFixed, TLC

trace == 
    <<
    ([tasksCreated |-> 0,seenKey |-> FALSE,attempt |-> 0,creditsCharged |-> 0]),
    ([tasksCreated |-> 1,seenKey |-> TRUE,attempt |-> 1,creditsCharged |-> 1]),
    ([tasksCreated |-> 1,seenKey |-> TRUE,attempt |-> 2,creditsCharged |-> 1])
    >>
----


=============================================================================

---- CONFIG PangramMediaIdempotencyFixed_TTrace_1796390025 ----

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
\* Generated on Fri Dec 04 18:43:48 IST 2026