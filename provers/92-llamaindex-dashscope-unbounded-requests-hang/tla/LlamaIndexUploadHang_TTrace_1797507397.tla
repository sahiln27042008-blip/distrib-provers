---- MODULE LlamaIndexUploadHang_TTrace_1797507397 ----
EXTENDS LlamaIndexUploadHang, Sequences, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET LlamaIndexUploadHang_TEExpression == INSTANCE LlamaIndexUploadHang_TEExpression
    IN LlamaIndexUploadHang_TEExpression!expression
----

_trace ==
    LET LlamaIndexUploadHang_TETrace == INSTANCE LlamaIndexUploadHang_TETrace
    IN LlamaIndexUploadHang_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        hasTimeout = (FALSE)
        /\
        state = ("hung")
    )
----

_init ==
    /\ state = _TETrace[1].state
    /\ hasTimeout = _TETrace[1].hasTimeout
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ hasTimeout  = _TETrace[i].hasTimeout
        /\ hasTimeout' = _TETrace[j].hasTimeout

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LlamaIndexUploadHang_TTrace_1797507397.json", _TETrace)

=============================================================================

 Note that you can extract this module `LlamaIndexUploadHang_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LlamaIndexUploadHang_TEExpression.tla` file takes precedence 
  over the module `LlamaIndexUploadHang_TEExpression` below).

---- MODULE LlamaIndexUploadHang_TEExpression ----
EXTENDS LlamaIndexUploadHang, Sequences, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `LlamaIndexUploadHang` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        state |-> state
        ,hasTimeout |-> hasTimeout
        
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
\*---- MODULE LlamaIndexUploadHang_TETrace ----
\*EXTENDS LlamaIndexUploadHang, IOUtils, TLC
\*
\*trace == IODeserialize("LlamaIndexUploadHang_TTrace_1797507397.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LlamaIndexUploadHang_TETrace ----
EXTENDS LlamaIndexUploadHang, TLC

trace == 
    <<
    ([hasTimeout |-> FALSE,state |-> "idle"]),
    ([hasTimeout |-> FALSE,state |-> "waiting"]),
    ([hasTimeout |-> FALSE,state |-> "hung"])
    >>
----


=============================================================================

---- CONFIG LlamaIndexUploadHang_TTrace_1797507397 ----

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
\* Generated on Thu Dec 17 17:06:37 IST 2026