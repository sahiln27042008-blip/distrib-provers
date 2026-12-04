---- MODULE KonaHookGuard_TTrace_1796390146 ----
EXTENDS Sequences, TLCExt, KonaHookGuard, Toolbox, Naturals, TLC

_expression ==
    LET KonaHookGuard_TEExpression == INSTANCE KonaHookGuard_TEExpression
    IN KonaHookGuard_TEExpression!expression
----

_trace ==
    LET KonaHookGuard_TETrace == INSTANCE KonaHookGuard_TETrace
    IN KonaHookGuard_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        policyDecision = ("DENY")
        /\
        actuatorRan = (TRUE)
    )
----

_init ==
    /\ policyDecision = _TETrace[1].policyDecision
    /\ actuatorRan = _TETrace[1].actuatorRan
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ policyDecision  = _TETrace[i].policyDecision
        /\ policyDecision' = _TETrace[j].policyDecision
        /\ actuatorRan  = _TETrace[i].actuatorRan
        /\ actuatorRan' = _TETrace[j].actuatorRan

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("KonaHookGuard_TTrace_1796390146.json", _TETrace)

=============================================================================

 Note that you can extract this module `KonaHookGuard_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `KonaHookGuard_TEExpression.tla` file takes precedence 
  over the module `KonaHookGuard_TEExpression` below).

---- MODULE KonaHookGuard_TEExpression ----
EXTENDS Sequences, TLCExt, KonaHookGuard, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `KonaHookGuard` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        policyDecision |-> policyDecision
        ,actuatorRan |-> actuatorRan
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_policyDecisionUnchanged |-> policyDecision = policyDecision'
        
        \* Format the `policyDecision` variable as Json value.
        \* ,_policyDecisionJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(policyDecision)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_policyDecisionModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].policyDecision # _TETrace[s-1].policyDecision
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE KonaHookGuard_TETrace ----
\*EXTENDS IOUtils, KonaHookGuard, TLC
\*
\*trace == IODeserialize("KonaHookGuard_TTrace_1796390146.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE KonaHookGuard_TETrace ----
EXTENDS KonaHookGuard, TLC

trace == 
    <<
    ([policyDecision |-> "DENY",actuatorRan |-> FALSE]),
    ([policyDecision |-> "DENY",actuatorRan |-> TRUE])
    >>
----


=============================================================================

---- CONFIG KonaHookGuard_TTrace_1796390146 ----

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
\* Generated on Fri Dec 04 18:45:48 IST 2026