---- MODULE PangramMediaIdempotency_TTrace_1796390007 ----
EXTENDS Sequences, TLCExt, Toolbox, PangramMediaIdempotency, Naturals, TLC

_expression ==
    LET PangramMediaIdempotency_TEExpression == INSTANCE PangramMediaIdempotency_TEExpression
    IN PangramMediaIdempotency_TEExpression!expression
----

_trace ==
    LET PangramMediaIdempotency_TETrace == INSTANCE PangramMediaIdempotency_TETrace
    IN PangramMediaIdempotency_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        clientKnowsTaskId = (FALSE)
        /\
        tasksCreated = (2)
        /\
        attempt = (2)
        /\
        creditsCharged = (2)
    )
----

_init ==
    /\ creditsCharged = _TETrace[1].creditsCharged
    /\ clientKnowsTaskId = _TETrace[1].clientKnowsTaskId
    /\ tasksCreated = _TETrace[1].tasksCreated
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ creditsCharged  = _TETrace[i].creditsCharged
        /\ creditsCharged' = _TETrace[j].creditsCharged
        /\ clientKnowsTaskId  = _TETrace[i].clientKnowsTaskId
        /\ clientKnowsTaskId' = _TETrace[j].clientKnowsTaskId
        /\ tasksCreated  = _TETrace[i].tasksCreated
        /\ tasksCreated' = _TETrace[j].tasksCreated
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("PangramMediaIdempotency_TTrace_1796390007.json", _TETrace)

=============================================================================

 Note that you can extract this module `PangramMediaIdempotency_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `PangramMediaIdempotency_TEExpression.tla` file takes precedence 
  over the module `PangramMediaIdempotency_TEExpression` below).

---- MODULE PangramMediaIdempotency_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, PangramMediaIdempotency, Naturals, TLC

expression == 
    [
        \* To hide variables of the `PangramMediaIdempotency` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        creditsCharged |-> creditsCharged
        ,clientKnowsTaskId |-> clientKnowsTaskId
        ,tasksCreated |-> tasksCreated
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_creditsChargedUnchanged |-> creditsCharged = creditsCharged'
        
        \* Format the `creditsCharged` variable as Json value.
        \* ,_creditsChargedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(creditsCharged)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_creditsChargedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].creditsCharged # _TETrace[s-1].creditsCharged
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE PangramMediaIdempotency_TETrace ----
\*EXTENDS IOUtils, PangramMediaIdempotency, TLC
\*
\*trace == IODeserialize("PangramMediaIdempotency_TTrace_1796390007.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE PangramMediaIdempotency_TETrace ----
EXTENDS PangramMediaIdempotency, TLC

trace == 
    <<
    ([clientKnowsTaskId |-> FALSE,tasksCreated |-> 0,attempt |-> 0,creditsCharged |-> 0]),
    ([clientKnowsTaskId |-> FALSE,tasksCreated |-> 1,attempt |-> 1,creditsCharged |-> 1]),
    ([clientKnowsTaskId |-> FALSE,tasksCreated |-> 2,attempt |-> 2,creditsCharged |-> 2])
    >>
----


=============================================================================

---- CONFIG PangramMediaIdempotency_TTrace_1796390007 ----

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
\* Generated on Fri Dec 04 18:43:29 IST 2026