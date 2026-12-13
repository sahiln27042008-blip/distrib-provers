---- MODULE SiglakeBulkHang_TTrace_1797157576 ----
EXTENDS Sequences, SiglakeBulkHang, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET SiglakeBulkHang_TEExpression == INSTANCE SiglakeBulkHang_TEExpression
    IN SiglakeBulkHang_TEExpression!expression
----

_trace ==
    LET SiglakeBulkHang_TETrace == INSTANCE SiglakeBulkHang_TETrace
    IN SiglakeBulkHang_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        socketStalled = (TRUE)
        /\
        state = ("hung")
        /\
        clientHasTimeout = (FALSE)
    )
----

_init ==
    /\ state = _TETrace[1].state
    /\ socketStalled = _TETrace[1].socketStalled
    /\ clientHasTimeout = _TETrace[1].clientHasTimeout
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ socketStalled  = _TETrace[i].socketStalled
        /\ socketStalled' = _TETrace[j].socketStalled
        /\ clientHasTimeout  = _TETrace[i].clientHasTimeout
        /\ clientHasTimeout' = _TETrace[j].clientHasTimeout

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("SiglakeBulkHang_TTrace_1797157576.json", _TETrace)

=============================================================================

 Note that you can extract this module `SiglakeBulkHang_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `SiglakeBulkHang_TEExpression.tla` file takes precedence 
  over the module `SiglakeBulkHang_TEExpression` below).

---- MODULE SiglakeBulkHang_TEExpression ----
EXTENDS Sequences, SiglakeBulkHang, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `SiglakeBulkHang` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        state |-> state
        ,socketStalled |-> socketStalled
        ,clientHasTimeout |-> clientHasTimeout
        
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
\*---- MODULE SiglakeBulkHang_TETrace ----
\*EXTENDS IOUtils, SiglakeBulkHang, TLC
\*
\*trace == IODeserialize("SiglakeBulkHang_TTrace_1797157576.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE SiglakeBulkHang_TETrace ----
EXTENDS SiglakeBulkHang, TLC

trace == 
    <<
    ([socketStalled |-> TRUE,state |-> "idle",clientHasTimeout |-> FALSE]),
    ([socketStalled |-> TRUE,state |-> "uploading",clientHasTimeout |-> FALSE]),
    ([socketStalled |-> TRUE,state |-> "hung",clientHasTimeout |-> FALSE])
    >>
----


=============================================================================

---- CONFIG SiglakeBulkHang_TTrace_1797157576 ----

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
\* Generated on Sun Dec 13 15:56:18 IST 2026