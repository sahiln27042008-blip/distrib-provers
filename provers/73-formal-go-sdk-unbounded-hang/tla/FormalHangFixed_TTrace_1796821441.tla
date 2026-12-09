---- MODULE FormalHangFixed_TTrace_1796821441 ----
EXTENDS Sequences, TLCExt, FormalHangFixed, Toolbox, Naturals, TLC

_expression ==
    LET FormalHangFixed_TEExpression == INSTANCE FormalHangFixed_TEExpression
    IN FormalHangFixed_TEExpression!expression
----

_trace ==
    LET FormalHangFixed_TETrace == INSTANCE FormalHangFixed_TETrace
    IN FormalHangFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        dropped = (TRUE)
        /\
        state = ("TIMED_OUT")
        /\
        waited = (3)
    )
----

_init ==
    /\ state = _TETrace[1].state
    /\ dropped = _TETrace[1].dropped
    /\ waited = _TETrace[1].waited
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ dropped  = _TETrace[i].dropped
        /\ dropped' = _TETrace[j].dropped
        /\ waited  = _TETrace[i].waited
        /\ waited' = _TETrace[j].waited

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("FormalHangFixed_TTrace_1796821441.json", _TETrace)

=============================================================================

 Note that you can extract this module `FormalHangFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `FormalHangFixed_TEExpression.tla` file takes precedence 
  over the module `FormalHangFixed_TEExpression` below).

---- MODULE FormalHangFixed_TEExpression ----
EXTENDS Sequences, TLCExt, FormalHangFixed, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `FormalHangFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        state |-> state
        ,dropped |-> dropped
        ,waited |-> waited
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_stateUnchanged |-> state = state'
        
        \* Format the `state` variable as Json value.
        \* ,_stateJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(state)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_stateModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].state # _TETrace[s-1].state
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE FormalHangFixed_TETrace ----
\*EXTENDS IOUtils, FormalHangFixed, TLC
\*
\*trace == IODeserialize("FormalHangFixed_TTrace_1796821441.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE FormalHangFixed_TETrace ----
EXTENDS FormalHangFixed, TLC

trace == 
    <<
    ([dropped |-> FALSE,state |-> "IDLE",waited |-> 0]),
    ([dropped |-> FALSE,state |-> "IN_FLIGHT",waited |-> 0]),
    ([dropped |-> TRUE,state |-> "WAITING",waited |-> 0]),
    ([dropped |-> TRUE,state |-> "WAITING",waited |-> 1]),
    ([dropped |-> TRUE,state |-> "WAITING",waited |-> 2]),
    ([dropped |-> TRUE,state |-> "TIMED_OUT",waited |-> 3])
    >>
----


=============================================================================

---- CONFIG FormalHangFixed_TTrace_1796821441 ----
CONSTANTS
    MaxTimeoutTicks = 3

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
\* Generated on Wed Dec 09 18:34:02 IST 2026