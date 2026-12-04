---- MODULE VuonRetryBound_TTrace_1796407824 ----
EXTENDS VuonRetryBound, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET VuonRetryBound_TEExpression == INSTANCE VuonRetryBound_TEExpression
    IN VuonRetryBound_TEExpression!expression
----

_trace ==
    LET VuonRetryBound_TETrace == INSTANCE VuonRetryBound_TETrace
    IN VuonRetryBound_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        retries = (4)
    )
----

_init ==
    /\ retries = _TETrace[1].retries
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ retries  = _TETrace[i].retries
        /\ retries' = _TETrace[j].retries

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("VuonRetryBound_TTrace_1796407824.json", _TETrace)

=============================================================================

 Note that you can extract this module `VuonRetryBound_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `VuonRetryBound_TEExpression.tla` file takes precedence 
  over the module `VuonRetryBound_TEExpression` below).

---- MODULE VuonRetryBound_TEExpression ----
EXTENDS VuonRetryBound, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `VuonRetryBound` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        retries |-> retries
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_retriesUnchanged |-> retries = retries'
        
        \* Format the `retries` variable as Json value.
        \* ,_retriesJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(retries)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_retriesModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].retries # _TETrace[s-1].retries
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE VuonRetryBound_TETrace ----
\*EXTENDS VuonRetryBound, IOUtils, TLC
\*
\*trace == IODeserialize("VuonRetryBound_TTrace_1796407824.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE VuonRetryBound_TETrace ----
EXTENDS VuonRetryBound, TLC

trace == 
    <<
    ([retries |-> 0]),
    ([retries |-> 1]),
    ([retries |-> 2]),
    ([retries |-> 3]),
    ([retries |-> 4])
    >>
----


=============================================================================

---- CONFIG VuonRetryBound_TTrace_1796407824 ----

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
\* Generated on Fri Dec 04 23:40:26 IST 2026