---- MODULE InExCollateral_TTrace_1796390154 ----
EXTENDS Sequences, InExCollateral, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET InExCollateral_TEExpression == INSTANCE InExCollateral_TEExpression
    IN InExCollateral_TEExpression!expression
----

_trace ==
    LET InExCollateral_TETrace == INSTANCE InExCollateral_TETrace
    IN InExCollateral_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        ccpSettled = (200)
        /\
        ledgerBalance = (-100)
        /\
        attempt = (2)
    )
----

_init ==
    /\ ccpSettled = _TETrace[1].ccpSettled
    /\ ledgerBalance = _TETrace[1].ledgerBalance
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ ccpSettled  = _TETrace[i].ccpSettled
        /\ ccpSettled' = _TETrace[j].ccpSettled
        /\ ledgerBalance  = _TETrace[i].ledgerBalance
        /\ ledgerBalance' = _TETrace[j].ledgerBalance
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("InExCollateral_TTrace_1796390154.json", _TETrace)

=============================================================================

 Note that you can extract this module `InExCollateral_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `InExCollateral_TEExpression.tla` file takes precedence 
  over the module `InExCollateral_TEExpression` below).

---- MODULE InExCollateral_TEExpression ----
EXTENDS Sequences, InExCollateral, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `InExCollateral` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        ccpSettled |-> ccpSettled
        ,ledgerBalance |-> ledgerBalance
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_ccpSettledUnchanged |-> ccpSettled = ccpSettled'
        
        \* Format the `ccpSettled` variable as Json value.
        \* ,_ccpSettledJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(ccpSettled)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_ccpSettledModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].ccpSettled # _TETrace[s-1].ccpSettled
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE InExCollateral_TETrace ----
\*EXTENDS IOUtils, InExCollateral, TLC
\*
\*trace == IODeserialize("InExCollateral_TTrace_1796390154.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE InExCollateral_TETrace ----
EXTENDS InExCollateral, TLC

trace == 
    <<
    ([ccpSettled |-> 0,ledgerBalance |-> 100,attempt |-> 0]),
    ([ccpSettled |-> 100,ledgerBalance |-> 0,attempt |-> 1]),
    ([ccpSettled |-> 200,ledgerBalance |-> -100,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG InExCollateral_TTrace_1796390154 ----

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
\* Generated on Fri Dec 04 18:45:56 IST 2026