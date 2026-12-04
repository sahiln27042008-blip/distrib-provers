---- MODULE AikidoFalcoSync_TTrace_1796388271 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, AikidoFalcoSync

_expression ==
    LET AikidoFalcoSync_TEExpression == INSTANCE AikidoFalcoSync_TEExpression
    IN AikidoFalcoSync_TEExpression!expression
----

_trace ==
    LET AikidoFalcoSync_TETrace == INSTANCE AikidoFalcoSync_TETrace
    IN AikidoFalcoSync_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        memRules = (1)
        /\
        serverRules = (1)
        /\
        falcoRules = (0)
        /\
        cmRules = (0)
        /\
        k8sUp = (FALSE)
    )
----

_init ==
    /\ falcoRules = _TETrace[1].falcoRules
    /\ cmRules = _TETrace[1].cmRules
    /\ serverRules = _TETrace[1].serverRules
    /\ k8sUp = _TETrace[1].k8sUp
    /\ memRules = _TETrace[1].memRules
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ falcoRules  = _TETrace[i].falcoRules
        /\ falcoRules' = _TETrace[j].falcoRules
        /\ cmRules  = _TETrace[i].cmRules
        /\ cmRules' = _TETrace[j].cmRules
        /\ serverRules  = _TETrace[i].serverRules
        /\ serverRules' = _TETrace[j].serverRules
        /\ k8sUp  = _TETrace[i].k8sUp
        /\ k8sUp' = _TETrace[j].k8sUp
        /\ memRules  = _TETrace[i].memRules
        /\ memRules' = _TETrace[j].memRules

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AikidoFalcoSync_TTrace_1796388271.json", _TETrace)

=============================================================================

 Note that you can extract this module `AikidoFalcoSync_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AikidoFalcoSync_TEExpression.tla` file takes precedence 
  over the module `AikidoFalcoSync_TEExpression` below).

---- MODULE AikidoFalcoSync_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, AikidoFalcoSync

expression == 
    [
        \* To hide variables of the `AikidoFalcoSync` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        falcoRules |-> falcoRules
        ,cmRules |-> cmRules
        ,serverRules |-> serverRules
        ,k8sUp |-> k8sUp
        ,memRules |-> memRules
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_falcoRulesUnchanged |-> falcoRules = falcoRules'
        
        \* Format the `falcoRules` variable as Json value.
        \* ,_falcoRulesJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(falcoRules)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_falcoRulesModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].falcoRules # _TETrace[s-1].falcoRules
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AikidoFalcoSync_TETrace ----
\*EXTENDS IOUtils, TLC, AikidoFalcoSync
\*
\*trace == IODeserialize("AikidoFalcoSync_TTrace_1796388271.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AikidoFalcoSync_TETrace ----
EXTENDS TLC, AikidoFalcoSync

trace == 
    <<
    ([memRules |-> 0,serverRules |-> 1,falcoRules |-> 0,cmRules |-> 0,k8sUp |-> TRUE]),
    ([memRules |-> 0,serverRules |-> 1,falcoRules |-> 0,cmRules |-> 0,k8sUp |-> FALSE]),
    ([memRules |-> 1,serverRules |-> 1,falcoRules |-> 0,cmRules |-> 0,k8sUp |-> FALSE])
    >>
----


=============================================================================

---- CONFIG AikidoFalcoSync_TTrace_1796388271 ----
CONSTANTS
    Rules = { 1 , 2 }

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
\* Generated on Fri Dec 04 18:14:33 IST 2026