---- MODULE EonSdkGo_TTrace_1796532547 ----
EXTENDS Sequences, TLCExt, EonSdkGo, Toolbox, Naturals, TLC

_expression ==
    LET EonSdkGo_TEExpression == INSTANCE EonSdkGo_TEExpression
    IN EonSdkGo_TEExpression!expression
----

_trace ==
    LET EonSdkGo_TETrace == INSTANCE EonSdkGo_TETrace
    IN EonSdkGo_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        restoreCalls = (2)
        /\
        unclosedBodies = (1)
    )
----

_init ==
    /\ restoreCalls = _TETrace[1].restoreCalls
    /\ unclosedBodies = _TETrace[1].unclosedBodies
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ restoreCalls  = _TETrace[i].restoreCalls
        /\ restoreCalls' = _TETrace[j].restoreCalls
        /\ unclosedBodies  = _TETrace[i].unclosedBodies
        /\ unclosedBodies' = _TETrace[j].unclosedBodies

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("EonSdkGo_TTrace_1796532547.json", _TETrace)

=============================================================================

 Note that you can extract this module `EonSdkGo_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `EonSdkGo_TEExpression.tla` file takes precedence 
  over the module `EonSdkGo_TEExpression` below).

---- MODULE EonSdkGo_TEExpression ----
EXTENDS Sequences, TLCExt, EonSdkGo, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `EonSdkGo` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        restoreCalls |-> restoreCalls
        ,unclosedBodies |-> unclosedBodies
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_restoreCallsUnchanged |-> restoreCalls = restoreCalls'
        
        \* Format the `restoreCalls` variable as Json value.
        \* ,_restoreCallsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(restoreCalls)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_restoreCallsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].restoreCalls # _TETrace[s-1].restoreCalls
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE EonSdkGo_TETrace ----
\*EXTENDS IOUtils, EonSdkGo, TLC
\*
\*trace == IODeserialize("EonSdkGo_TTrace_1796532547.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE EonSdkGo_TETrace ----
EXTENDS EonSdkGo, TLC

trace == 
    <<
    ([restoreCalls |-> 0,unclosedBodies |-> 0]),
    ([restoreCalls |-> 2,unclosedBodies |-> 1])
    >>
----


=============================================================================

---- CONFIG EonSdkGo_TTrace_1796532547 ----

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
\* Generated on Sun Dec 06 10:19:08 IST 2026