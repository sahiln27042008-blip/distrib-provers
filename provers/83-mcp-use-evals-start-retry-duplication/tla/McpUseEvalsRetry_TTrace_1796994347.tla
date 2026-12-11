---- MODULE McpUseEvalsRetry_TTrace_1796994347 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, McpUseEvalsRetry

_expression ==
    LET McpUseEvalsRetry_TEExpression == INSTANCE McpUseEvalsRetry_TEExpression
    IN McpUseEvalsRetry_TEExpression!expression
----

_trace ==
    LET McpUseEvalsRetry_TETrace == INSTANCE McpUseEvalsRetry_TETrace
    IN McpUseEvalsRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        responseLost = (TRUE)
        /\
        startedRuns = (2)
        /\
        attempts = (2)
    )
----

_init ==
    /\ responseLost = _TETrace[1].responseLost
    /\ startedRuns = _TETrace[1].startedRuns
    /\ attempts = _TETrace[1].attempts
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ responseLost  = _TETrace[i].responseLost
        /\ responseLost' = _TETrace[j].responseLost
        /\ startedRuns  = _TETrace[i].startedRuns
        /\ startedRuns' = _TETrace[j].startedRuns
        /\ attempts  = _TETrace[i].attempts
        /\ attempts' = _TETrace[j].attempts

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("McpUseEvalsRetry_TTrace_1796994347.json", _TETrace)

=============================================================================

 Note that you can extract this module `McpUseEvalsRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `McpUseEvalsRetry_TEExpression.tla` file takes precedence 
  over the module `McpUseEvalsRetry_TEExpression` below).

---- MODULE McpUseEvalsRetry_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, McpUseEvalsRetry

expression == 
    [
        \* To hide variables of the `McpUseEvalsRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        responseLost |-> responseLost
        ,startedRuns |-> startedRuns
        ,attempts |-> attempts
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_responseLostUnchanged |-> responseLost = responseLost'
        
        \* Format the `responseLost` variable as Json value.
        \* ,_responseLostJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(responseLost)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_responseLostModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].responseLost # _TETrace[s-1].responseLost
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE McpUseEvalsRetry_TETrace ----
\*EXTENDS IOUtils, TLC, McpUseEvalsRetry
\*
\*trace == IODeserialize("McpUseEvalsRetry_TTrace_1796994347.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE McpUseEvalsRetry_TETrace ----
EXTENDS TLC, McpUseEvalsRetry

trace == 
    <<
    ([responseLost |-> FALSE,startedRuns |-> 0,attempts |-> 0]),
    ([responseLost |-> TRUE,startedRuns |-> 1,attempts |-> 1]),
    ([responseLost |-> TRUE,startedRuns |-> 2,attempts |-> 2])
    >>
----


=============================================================================

---- CONFIG McpUseEvalsRetry_TTrace_1796994347 ----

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
\* Generated on Fri Dec 11 18:35:49 IST 2026