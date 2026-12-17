---- MODULE CoderHookRetry_TTrace_1797507390 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, CoderHookRetry

_expression ==
    LET CoderHookRetry_TEExpression == INSTANCE CoderHookRetry_TEExpression
    IN CoderHookRetry_TEExpression!expression
----

_trace ==
    LET CoderHookRetry_TETrace == INSTANCE CoderHookRetry_TETrace
    IN CoderHookRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        responseLost = (TRUE)
        /\
        deliveries = (2)
        /\
        attempts = (2)
    )
----

_init ==
    /\ deliveries = _TETrace[1].deliveries
    /\ responseLost = _TETrace[1].responseLost
    /\ attempts = _TETrace[1].attempts
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ deliveries  = _TETrace[i].deliveries
        /\ deliveries' = _TETrace[j].deliveries
        /\ responseLost  = _TETrace[i].responseLost
        /\ responseLost' = _TETrace[j].responseLost
        /\ attempts  = _TETrace[i].attempts
        /\ attempts' = _TETrace[j].attempts

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("CoderHookRetry_TTrace_1797507390.json", _TETrace)

=============================================================================

 Note that you can extract this module `CoderHookRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `CoderHookRetry_TEExpression.tla` file takes precedence 
  over the module `CoderHookRetry_TEExpression` below).

---- MODULE CoderHookRetry_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, CoderHookRetry

expression == 
    [
        \* To hide variables of the `CoderHookRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        deliveries |-> deliveries
        ,responseLost |-> responseLost
        ,attempts |-> attempts
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_deliveriesUnchanged |-> deliveries = deliveries'
        
        \* Format the `deliveries` variable as Json value.
        \* ,_deliveriesJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(deliveries)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_deliveriesModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].deliveries # _TETrace[s-1].deliveries
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE CoderHookRetry_TETrace ----
\*EXTENDS IOUtils, TLC, CoderHookRetry
\*
\*trace == IODeserialize("CoderHookRetry_TTrace_1797507390.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE CoderHookRetry_TETrace ----
EXTENDS TLC, CoderHookRetry

trace == 
    <<
    ([responseLost |-> FALSE,deliveries |-> 0,attempts |-> 0]),
    ([responseLost |-> TRUE,deliveries |-> 1,attempts |-> 1]),
    ([responseLost |-> TRUE,deliveries |-> 2,attempts |-> 2])
    >>
----


=============================================================================

---- CONFIG CoderHookRetry_TTrace_1797507390 ----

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
\* Generated on Thu Dec 17 17:06:31 IST 2026