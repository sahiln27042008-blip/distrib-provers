---- MODULE MastraResumeRetry_TTrace_1796904088 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MastraResumeRetry

_expression ==
    LET MastraResumeRetry_TEExpression == INSTANCE MastraResumeRetry_TEExpression
    IN MastraResumeRetry_TEExpression!expression
----

_trace ==
    LET MastraResumeRetry_TETrace == INSTANCE MastraResumeRetry_TETrace
    IN MastraResumeRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        retryStatus = (500)
        /\
        runStatus = ("SUCCESS")
    )
----

_init ==
    /\ runStatus = _TETrace[1].runStatus
    /\ retryStatus = _TETrace[1].retryStatus
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ runStatus  = _TETrace[i].runStatus
        /\ runStatus' = _TETrace[j].runStatus
        /\ retryStatus  = _TETrace[i].retryStatus
        /\ retryStatus' = _TETrace[j].retryStatus

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MastraResumeRetry_TTrace_1796904088.json", _TETrace)

=============================================================================

 Note that you can extract this module `MastraResumeRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MastraResumeRetry_TEExpression.tla` file takes precedence 
  over the module `MastraResumeRetry_TEExpression` below).

---- MODULE MastraResumeRetry_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MastraResumeRetry

expression == 
    [
        \* To hide variables of the `MastraResumeRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        runStatus |-> runStatus
        ,retryStatus |-> retryStatus
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_runStatusUnchanged |-> runStatus = runStatus'
        
        \* Format the `runStatus` variable as Json value.
        \* ,_runStatusJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(runStatus)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_runStatusModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].runStatus # _TETrace[s-1].runStatus
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE MastraResumeRetry_TETrace ----
\*EXTENDS IOUtils, TLC, MastraResumeRetry
\*
\*trace == IODeserialize("MastraResumeRetry_TTrace_1796904088.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MastraResumeRetry_TETrace ----
EXTENDS TLC, MastraResumeRetry

trace == 
    <<
    ([retryStatus |-> 0,runStatus |-> "SUSPENDED"]),
    ([retryStatus |-> 0,runStatus |-> "SUCCESS"]),
    ([retryStatus |-> 500,runStatus |-> "SUCCESS"])
    >>
----


=============================================================================

---- CONFIG MastraResumeRetry_TTrace_1796904088 ----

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
\* Generated on Thu Dec 10 17:31:30 IST 2026