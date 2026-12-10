---- MODULE InngestStepMemoRst_TTrace_1796899634 ----
EXTENDS InngestStepMemoRst, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET InngestStepMemoRst_TEExpression == INSTANCE InngestStepMemoRst_TEExpression
    IN InngestStepMemoRst_TEExpression!expression
----

_trace ==
    LET InngestStepMemoRst_TETrace == INSTANCE InngestStepMemoRst_TETrace
    IN InngestStepMemoRst_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        charges = (2)
        /\
        memoized = (TRUE)
        /\
        attempt = (1)
    )
----

_init ==
    /\ memoized = _TETrace[1].memoized
    /\ attempt = _TETrace[1].attempt
    /\ charges = _TETrace[1].charges
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ memoized  = _TETrace[i].memoized
        /\ memoized' = _TETrace[j].memoized
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ charges  = _TETrace[i].charges
        /\ charges' = _TETrace[j].charges

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("InngestStepMemoRst_TTrace_1796899634.json", _TETrace)

=============================================================================

 Note that you can extract this module `InngestStepMemoRst_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `InngestStepMemoRst_TEExpression.tla` file takes precedence 
  over the module `InngestStepMemoRst_TEExpression` below).

---- MODULE InngestStepMemoRst_TEExpression ----
EXTENDS InngestStepMemoRst, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `InngestStepMemoRst` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        memoized |-> memoized
        ,attempt |-> attempt
        ,charges |-> charges
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_memoizedUnchanged |-> memoized = memoized'
        
        \* Format the `memoized` variable as Json value.
        \* ,_memoizedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(memoized)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_memoizedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].memoized # _TETrace[s-1].memoized
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE InngestStepMemoRst_TETrace ----
\*EXTENDS InngestStepMemoRst, IOUtils, TLC
\*
\*trace == IODeserialize("InngestStepMemoRst_TTrace_1796899634.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE InngestStepMemoRst_TETrace ----
EXTENDS InngestStepMemoRst, TLC

trace == 
    <<
    ([charges |-> 0,memoized |-> FALSE,attempt |-> 0]),
    ([charges |-> 1,memoized |-> FALSE,attempt |-> 1]),
    ([charges |-> 2,memoized |-> TRUE,attempt |-> 1])
    >>
----


=============================================================================

---- CONFIG InngestStepMemoRst_TTrace_1796899634 ----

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
\* Generated on Thu Dec 10 16:17:17 IST 2026