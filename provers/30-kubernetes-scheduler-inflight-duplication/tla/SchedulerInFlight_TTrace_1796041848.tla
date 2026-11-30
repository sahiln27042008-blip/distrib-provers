---- MODULE SchedulerInFlight_TTrace_1796041848 ----
EXTENDS Sequences, TLCExt, SchedulerInFlight, Toolbox, Naturals, TLC

_expression ==
    LET SchedulerInFlight_TEExpression == INSTANCE SchedulerInFlight_TEExpression
    IN SchedulerInFlight_TEExpression!expression
----

_trace ==
    LET SchedulerInFlight_TETrace == INSTANCE SchedulerInFlight_TETrace
    IN SchedulerInFlight_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        bindingCount = (2)
        /\
        inBinding = (TRUE)
        /\
        inActiveQ = (FALSE)
    )
----

_init ==
    /\ inActiveQ = _TETrace[1].inActiveQ
    /\ bindingCount = _TETrace[1].bindingCount
    /\ inBinding = _TETrace[1].inBinding
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ inActiveQ  = _TETrace[i].inActiveQ
        /\ inActiveQ' = _TETrace[j].inActiveQ
        /\ bindingCount  = _TETrace[i].bindingCount
        /\ bindingCount' = _TETrace[j].bindingCount
        /\ inBinding  = _TETrace[i].inBinding
        /\ inBinding' = _TETrace[j].inBinding

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SchedulerInFlight_TTrace_1796041848.json", _TETrace)

=============================================================================

 Note that you can extract this module `SchedulerInFlight_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SchedulerInFlight_TEExpression.tla` file takes precedence 
  over the module `SchedulerInFlight_TEExpression` below).

---- MODULE SchedulerInFlight_TEExpression ----
EXTENDS Sequences, TLCExt, SchedulerInFlight, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `SchedulerInFlight` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        inActiveQ |-> inActiveQ
        ,bindingCount |-> bindingCount
        ,inBinding |-> inBinding
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_inActiveQUnchanged |-> inActiveQ = inActiveQ'
        
        \* Format the `inActiveQ` variable as Json value.
        \* ,_inActiveQJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(inActiveQ)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_inActiveQModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].inActiveQ # _TETrace[s-1].inActiveQ
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE SchedulerInFlight_TETrace ----
\*EXTENDS IOUtils, SchedulerInFlight, TLC
\*
\*trace == IODeserialize("SchedulerInFlight_TTrace_1796041848.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SchedulerInFlight_TETrace ----
EXTENDS SchedulerInFlight, TLC

trace == 
    <<
    ([bindingCount |-> 0,inBinding |-> FALSE,inActiveQ |-> TRUE]),
    ([bindingCount |-> 1,inBinding |-> TRUE,inActiveQ |-> FALSE]),
    ([bindingCount |-> 1,inBinding |-> TRUE,inActiveQ |-> TRUE]),
    ([bindingCount |-> 2,inBinding |-> TRUE,inActiveQ |-> FALSE])
    >>
----


=============================================================================

---- CONFIG SchedulerInFlight_TTrace_1796041848 ----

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
\* Generated on Mon Nov 30 18:00:48 IST 2026