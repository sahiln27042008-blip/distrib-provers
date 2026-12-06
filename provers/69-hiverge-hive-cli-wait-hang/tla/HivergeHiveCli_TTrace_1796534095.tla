---- MODULE HivergeHiveCli_TTrace_1796534095 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, HivergeHiveCli

_expression ==
    LET HivergeHiveCli_TEExpression == INSTANCE HivergeHiveCli_TEExpression
    IN HivergeHiveCli_TEExpression!expression
----

_trace ==
    LET HivergeHiveCli_TETrace == INSTANCE HivergeHiveCli_TETrace
    IN HivergeHiveCli_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        hungPastBudget = (TRUE)
    )
----

_init ==
    /\ hungPastBudget = _TETrace[1].hungPastBudget
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ hungPastBudget  = _TETrace[i].hungPastBudget
        /\ hungPastBudget' = _TETrace[j].hungPastBudget

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("HivergeHiveCli_TTrace_1796534095.json", _TETrace)

=============================================================================

 Note that you can extract this module `HivergeHiveCli_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `HivergeHiveCli_TEExpression.tla` file takes precedence 
  over the module `HivergeHiveCli_TEExpression` below).

---- MODULE HivergeHiveCli_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, HivergeHiveCli

expression == 
    [
        \* To hide variables of the `HivergeHiveCli` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        hungPastBudget |-> hungPastBudget
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_hungPastBudgetUnchanged |-> hungPastBudget = hungPastBudget'
        
        \* Format the `hungPastBudget` variable as Json value.
        \* ,_hungPastBudgetJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(hungPastBudget)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_hungPastBudgetModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].hungPastBudget # _TETrace[s-1].hungPastBudget
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE HivergeHiveCli_TETrace ----
\*EXTENDS IOUtils, TLC, HivergeHiveCli
\*
\*trace == IODeserialize("HivergeHiveCli_TTrace_1796534095.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE HivergeHiveCli_TETrace ----
EXTENDS TLC, HivergeHiveCli

trace == 
    <<
    ([hungPastBudget |-> FALSE]),
    ([hungPastBudget |-> TRUE])
    >>
----


=============================================================================

---- CONFIG HivergeHiveCli_TTrace_1796534095 ----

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
\* Generated on Sun Dec 06 10:44:56 IST 2026