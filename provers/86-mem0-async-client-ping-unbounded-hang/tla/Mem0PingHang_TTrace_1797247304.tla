---- MODULE Mem0PingHang_TTrace_1797247304 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, Mem0PingHang

_expression ==
    LET Mem0PingHang_TEExpression == INSTANCE Mem0PingHang_TEExpression
    IN Mem0PingHang_TEExpression!expression
----

_trace ==
    LET Mem0PingHang_TETrace == INSTANCE Mem0PingHang_TETrace
    IN Mem0PingHang_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        socketStalled = (TRUE)
        /\
        hasTimeout = (FALSE)
        /\
        state = ("hung")
    )
----

_init ==
    /\ state = _TETrace[1].state
    /\ socketStalled = _TETrace[1].socketStalled
    /\ hasTimeout = _TETrace[1].hasTimeout
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ socketStalled  = _TETrace[i].socketStalled
        /\ socketStalled' = _TETrace[j].socketStalled
        /\ hasTimeout  = _TETrace[i].hasTimeout
        /\ hasTimeout' = _TETrace[j].hasTimeout

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("Mem0PingHang_TTrace_1797247304.json", _TETrace)

=============================================================================

 Note that you can extract this module `Mem0PingHang_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Mem0PingHang_TEExpression.tla` file takes precedence 
  over the module `Mem0PingHang_TEExpression` below).

---- MODULE Mem0PingHang_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, Mem0PingHang

expression == 
    [
        \* To hide variables of the `Mem0PingHang` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        state |-> state
        ,socketStalled |-> socketStalled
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
\*---- MODULE Mem0PingHang_TETrace ----
\*EXTENDS IOUtils, TLC, Mem0PingHang
\*
\*trace == IODeserialize("Mem0PingHang_TTrace_1797247304.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Mem0PingHang_TETrace ----
EXTENDS TLC, Mem0PingHang

trace == 
    <<
    ([socketStalled |-> TRUE,hasTimeout |-> FALSE,state |-> "init"]),
    ([socketStalled |-> TRUE,hasTimeout |-> FALSE,state |-> "waiting_ping"]),
    ([socketStalled |-> TRUE,hasTimeout |-> FALSE,state |-> "hung"])
    >>
----


=============================================================================

---- CONFIG Mem0PingHang_TTrace_1797247304 ----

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
\* Generated on Mon Dec 14 16:51:45 IST 2026