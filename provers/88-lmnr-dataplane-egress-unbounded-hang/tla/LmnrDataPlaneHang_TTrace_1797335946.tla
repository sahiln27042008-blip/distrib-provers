---- MODULE LmnrDataPlaneHang_TTrace_1797335946 ----
EXTENDS Sequences, TLCExt, LmnrDataPlaneHang, Toolbox, Naturals, TLC

_expression ==
    LET LmnrDataPlaneHang_TEExpression == INSTANCE LmnrDataPlaneHang_TEExpression
    IN LmnrDataPlaneHang_TEExpression!expression
----

_trace ==
    LET LmnrDataPlaneHang_TETrace == INSTANCE LmnrDataPlaneHang_TETrace
    IN LmnrDataPlaneHang_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        status = ("BLOCKED_FOREVER")
    )
----

_init ==
    /\ status = _TETrace[1].status
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ status  = _TETrace[i].status
        /\ status' = _TETrace[j].status

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("LmnrDataPlaneHang_TTrace_1797335946.json", _TETrace)

=============================================================================

 Note that you can extract this module `LmnrDataPlaneHang_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `LmnrDataPlaneHang_TEExpression.tla` file takes precedence 
  over the module `LmnrDataPlaneHang_TEExpression` below).

---- MODULE LmnrDataPlaneHang_TEExpression ----
EXTENDS Sequences, TLCExt, LmnrDataPlaneHang, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `LmnrDataPlaneHang` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        status |-> status
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_statusUnchanged |-> status = status'
        
        \* Format the `status` variable as Json value.
        \* ,_statusJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(status)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_statusModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].status # _TETrace[s-1].status
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE LmnrDataPlaneHang_TETrace ----
\*EXTENDS IOUtils, LmnrDataPlaneHang, TLC
\*
\*trace == IODeserialize("LmnrDataPlaneHang_TTrace_1797335946.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE LmnrDataPlaneHang_TETrace ----
EXTENDS LmnrDataPlaneHang, TLC

trace == 
    <<
    ([status |-> "IDLE"]),
    ([status |-> "BLOCKED_FOREVER"])
    >>
----


=============================================================================

---- CONFIG LmnrDataPlaneHang_TTrace_1797335946 ----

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
\* Generated on Tue Dec 15 17:29:07 IST 2026