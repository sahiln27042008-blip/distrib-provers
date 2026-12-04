---- MODULE SonesVaultWebhook_TTrace_1796407848 ----
EXTENDS Sequences, TLCExt, SonesVaultWebhook, Toolbox, Naturals, TLC

_expression ==
    LET SonesVaultWebhook_TEExpression == INSTANCE SonesVaultWebhook_TEExpression
    IN SonesVaultWebhook_TEExpression!expression
----

_trace ==
    LET SonesVaultWebhook_TETrace == INSTANCE SonesVaultWebhook_TETrace
    IN SonesVaultWebhook_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        charges = (2)
        /\
        attempt = (2)
    )
----

_init ==
    /\ attempt = _TETrace[1].attempt
    /\ charges = _TETrace[1].charges
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ charges  = _TETrace[i].charges
        /\ charges' = _TETrace[j].charges

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SonesVaultWebhook_TTrace_1796407848.json", _TETrace)

=============================================================================

 Note that you can extract this module `SonesVaultWebhook_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SonesVaultWebhook_TEExpression.tla` file takes precedence 
  over the module `SonesVaultWebhook_TEExpression` below).

---- MODULE SonesVaultWebhook_TEExpression ----
EXTENDS Sequences, TLCExt, SonesVaultWebhook, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `SonesVaultWebhook` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        attempt |-> attempt
        ,charges |-> charges
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_attemptUnchanged |-> attempt = attempt'
        
        \* Format the `attempt` variable as Json value.
        \* ,_attemptJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(attempt)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_attemptModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].attempt # _TETrace[s-1].attempt
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE SonesVaultWebhook_TETrace ----
\*EXTENDS IOUtils, SonesVaultWebhook, TLC
\*
\*trace == IODeserialize("SonesVaultWebhook_TTrace_1796407848.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SonesVaultWebhook_TETrace ----
EXTENDS SonesVaultWebhook, TLC

trace == 
    <<
    ([charges |-> 0,attempt |-> 0]),
    ([charges |-> 1,attempt |-> 1]),
    ([charges |-> 2,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG SonesVaultWebhook_TTrace_1796407848 ----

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
\* Generated on Fri Dec 04 23:40:49 IST 2026