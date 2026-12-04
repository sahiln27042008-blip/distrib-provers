---- MODULE VlaiDexmoRetry_TTrace_1796407839 ----
EXTENDS Sequences, TLCExt, VlaiDexmoRetry, Toolbox, Naturals, TLC

_expression ==
    LET VlaiDexmoRetry_TEExpression == INSTANCE VlaiDexmoRetry_TEExpression
    IN VlaiDexmoRetry_TEExpression!expression
----

_trace ==
    LET VlaiDexmoRetry_TETrace == INSTANCE VlaiDexmoRetry_TETrace
    IN VlaiDexmoRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        executions = (2)
        /\
        attempt = (2)
    )
----

_init ==
    /\ attempt = _TETrace[1].attempt
    /\ executions = _TETrace[1].executions
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ executions  = _TETrace[i].executions
        /\ executions' = _TETrace[j].executions

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("VlaiDexmoRetry_TTrace_1796407839.json", _TETrace)

=============================================================================

 Note that you can extract this module `VlaiDexmoRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `VlaiDexmoRetry_TEExpression.tla` file takes precedence 
  over the module `VlaiDexmoRetry_TEExpression` below).

---- MODULE VlaiDexmoRetry_TEExpression ----
EXTENDS Sequences, TLCExt, VlaiDexmoRetry, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `VlaiDexmoRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        attempt |-> attempt
        ,executions |-> executions
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_attemptUnchanged |-> attempt = attempt'
        
        \* Format the `attempt` variable as Json value.
        \* ,_attemptJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(attempt)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_attemptModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].attempt # _TETrace[s-1].attempt
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE VlaiDexmoRetry_TETrace ----
\*EXTENDS IOUtils, VlaiDexmoRetry, TLC
\*
\*trace == IODeserialize("VlaiDexmoRetry_TTrace_1796407839.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE VlaiDexmoRetry_TETrace ----
EXTENDS VlaiDexmoRetry, TLC

trace == 
    <<
    ([executions |-> 0,attempt |-> 0]),
    ([executions |-> 1,attempt |-> 1]),
    ([executions |-> 2,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG VlaiDexmoRetry_TTrace_1796407839 ----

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
\* Generated on Fri Dec 04 23:40:40 IST 2026