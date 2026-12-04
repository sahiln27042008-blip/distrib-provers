---- MODULE CyrebroContainment_TTrace_1796390137 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, CyrebroContainment

_expression ==
    LET CyrebroContainment_TEExpression == INSTANCE CyrebroContainment_TEExpression
    IN CyrebroContainment_TEExpression!expression
----

_trace ==
    LET CyrebroContainment_TETrace == INSTANCE CyrebroContainment_TETrace
    IN CyrebroContainment_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        rotations = (2)
        /\
        attempt = (2)
    )
----

_init ==
    /\ rotations = _TETrace[1].rotations
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ rotations  = _TETrace[i].rotations
        /\ rotations' = _TETrace[j].rotations
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("CyrebroContainment_TTrace_1796390137.json", _TETrace)

=============================================================================

 Note that you can extract this module `CyrebroContainment_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `CyrebroContainment_TEExpression.tla` file takes precedence 
  over the module `CyrebroContainment_TEExpression` below).

---- MODULE CyrebroContainment_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, CyrebroContainment

expression == 
    [
        \* To hide variables of the `CyrebroContainment` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        rotations |-> rotations
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_rotationsUnchanged |-> rotations = rotations'
        
        \* Format the `rotations` variable as Json value.
        \* ,_rotationsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(rotations)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_rotationsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].rotations # _TETrace[s-1].rotations
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE CyrebroContainment_TETrace ----
\*EXTENDS IOUtils, TLC, CyrebroContainment
\*
\*trace == IODeserialize("CyrebroContainment_TTrace_1796390137.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE CyrebroContainment_TETrace ----
EXTENDS TLC, CyrebroContainment

trace == 
    <<
    ([rotations |-> 0,attempt |-> 0]),
    ([rotations |-> 1,attempt |-> 1]),
    ([rotations |-> 2,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG CyrebroContainment_TTrace_1796390137 ----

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
\* Generated on Fri Dec 04 18:45:39 IST 2026