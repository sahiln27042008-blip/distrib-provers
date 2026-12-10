---- MODULE MastraStepRetry_TTrace_1796904080 ----
EXTENDS Sequences, TLCExt, MastraStepRetry, Toolbox, Naturals, TLC

_expression ==
    LET MastraStepRetry_TEExpression == INSTANCE MastraStepRetry_TEExpression
    IN MastraStepRetry_TEExpression!expression
----

_trace ==
    LET MastraStepRetry_TETrace == INSTANCE MastraStepRetry_TETrace
    IN MastraStepRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        done = (TRUE)
        /\
        attempt = (1)
        /\
        refunds = (2)
    )
----

_init ==
    /\ refunds = _TETrace[1].refunds
    /\ done = _TETrace[1].done
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ refunds  = _TETrace[i].refunds
        /\ refunds' = _TETrace[j].refunds
        /\ done  = _TETrace[i].done
        /\ done' = _TETrace[j].done
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MastraStepRetry_TTrace_1796904080.json", _TETrace)

=============================================================================

 Note that you can extract this module `MastraStepRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MastraStepRetry_TEExpression.tla` file takes precedence 
  over the module `MastraStepRetry_TEExpression` below).

---- MODULE MastraStepRetry_TEExpression ----
EXTENDS Sequences, TLCExt, MastraStepRetry, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `MastraStepRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        refunds |-> refunds
        ,done |-> done
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_refundsUnchanged |-> refunds = refunds'
        
        \* Format the `refunds` variable as Json value.
        \* ,_refundsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(refunds)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_refundsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].refunds # _TETrace[s-1].refunds
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE MastraStepRetry_TETrace ----
\*EXTENDS IOUtils, MastraStepRetry, TLC
\*
\*trace == IODeserialize("MastraStepRetry_TTrace_1796904080.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MastraStepRetry_TETrace ----
EXTENDS MastraStepRetry, TLC

trace == 
    <<
    ([done |-> FALSE,attempt |-> 0,refunds |-> 0]),
    ([done |-> FALSE,attempt |-> 1,refunds |-> 1]),
    ([done |-> TRUE,attempt |-> 1,refunds |-> 2])
    >>
----


=============================================================================

---- CONFIG MastraStepRetry_TTrace_1796904080 ----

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
\* Generated on Thu Dec 10 17:31:23 IST 2026