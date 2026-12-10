---- MODULE InngestPartialCommit_TTrace_1796899642 ----
EXTENDS Sequences, TLCExt, Toolbox, InngestPartialCommit, Naturals, TLC

_expression ==
    LET InngestPartialCommit_TEExpression == INSTANCE InngestPartialCommit_TEExpression
    IN InngestPartialCommit_TEExpression!expression
----

_trace ==
    LET InngestPartialCommit_TETrace == INSTANCE InngestPartialCommit_TETrace
    IN InngestPartialCommit_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        stepDone = (TRUE)
        /\
        charges = (2)
        /\
        attempt = (1)
        /\
        logs = (1)
    )
----

_init ==
    /\ stepDone = _TETrace[1].stepDone
    /\ attempt = _TETrace[1].attempt
    /\ logs = _TETrace[1].logs
    /\ charges = _TETrace[1].charges
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ stepDone  = _TETrace[i].stepDone
        /\ stepDone' = _TETrace[j].stepDone
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ logs  = _TETrace[i].logs
        /\ logs' = _TETrace[j].logs
        /\ charges  = _TETrace[i].charges
        /\ charges' = _TETrace[j].charges

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("InngestPartialCommit_TTrace_1796899642.json", _TETrace)

=============================================================================

 Note that you can extract this module `InngestPartialCommit_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `InngestPartialCommit_TEExpression.tla` file takes precedence 
  over the module `InngestPartialCommit_TEExpression` below).

---- MODULE InngestPartialCommit_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, InngestPartialCommit, Naturals, TLC

expression == 
    [
        \* To hide variables of the `InngestPartialCommit` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        stepDone |-> stepDone
        ,attempt |-> attempt
        ,logs |-> logs
        ,charges |-> charges
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_stepDoneUnchanged |-> stepDone = stepDone'
        
        \* Format the `stepDone` variable as Json value.
        \* ,_stepDoneJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(stepDone)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_stepDoneModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].stepDone # _TETrace[s-1].stepDone
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE InngestPartialCommit_TETrace ----
\*EXTENDS IOUtils, InngestPartialCommit, TLC
\*
\*trace == IODeserialize("InngestPartialCommit_TTrace_1796899642.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE InngestPartialCommit_TETrace ----
EXTENDS InngestPartialCommit, TLC

trace == 
    <<
    ([stepDone |-> FALSE,charges |-> 0,attempt |-> 0,logs |-> 0]),
    ([stepDone |-> FALSE,charges |-> 1,attempt |-> 1,logs |-> 0]),
    ([stepDone |-> TRUE,charges |-> 2,attempt |-> 1,logs |-> 1])
    >>
----


=============================================================================

---- CONFIG InngestPartialCommit_TTrace_1796899642 ----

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
\* Generated on Thu Dec 10 16:17:24 IST 2026