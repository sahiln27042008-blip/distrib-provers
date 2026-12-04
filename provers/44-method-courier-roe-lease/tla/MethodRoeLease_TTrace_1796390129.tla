---- MODULE MethodRoeLease_TTrace_1796390129 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MethodRoeLease

_expression ==
    LET MethodRoeLease_TEExpression == INSTANCE MethodRoeLease_TEExpression
    IN MethodRoeLease_TEExpression!expression
----

_trace ==
    LET MethodRoeLease_TETrace == INSTANCE MethodRoeLease_TETrace
    IN MethodRoeLease_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        noStrikeUpdated = (TRUE)
        /\
        jackalRunning = (TRUE)
        /\
        roeAllowed = (FALSE)
    )
----

_init ==
    /\ noStrikeUpdated = _TETrace[1].noStrikeUpdated
    /\ jackalRunning = _TETrace[1].jackalRunning
    /\ roeAllowed = _TETrace[1].roeAllowed
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ noStrikeUpdated  = _TETrace[i].noStrikeUpdated
        /\ noStrikeUpdated' = _TETrace[j].noStrikeUpdated
        /\ jackalRunning  = _TETrace[i].jackalRunning
        /\ jackalRunning' = _TETrace[j].jackalRunning
        /\ roeAllowed  = _TETrace[i].roeAllowed
        /\ roeAllowed' = _TETrace[j].roeAllowed

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MethodRoeLease_TTrace_1796390129.json", _TETrace)

=============================================================================

 Note that you can extract this module `MethodRoeLease_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MethodRoeLease_TEExpression.tla` file takes precedence 
  over the module `MethodRoeLease_TEExpression` below).

---- MODULE MethodRoeLease_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, MethodRoeLease

expression == 
    [
        \* To hide variables of the `MethodRoeLease` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        noStrikeUpdated |-> noStrikeUpdated
        ,jackalRunning |-> jackalRunning
        ,roeAllowed |-> roeAllowed
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_noStrikeUpdatedUnchanged |-> noStrikeUpdated = noStrikeUpdated'
        
        \* Format the `noStrikeUpdated` variable as Json value.
        \* ,_noStrikeUpdatedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(noStrikeUpdated)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_noStrikeUpdatedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].noStrikeUpdated # _TETrace[s-1].noStrikeUpdated
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE MethodRoeLease_TETrace ----
\*EXTENDS IOUtils, TLC, MethodRoeLease
\*
\*trace == IODeserialize("MethodRoeLease_TTrace_1796390129.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MethodRoeLease_TETrace ----
EXTENDS TLC, MethodRoeLease

trace == 
    <<
    ([noStrikeUpdated |-> FALSE,jackalRunning |-> FALSE,roeAllowed |-> TRUE]),
    ([noStrikeUpdated |-> FALSE,jackalRunning |-> TRUE,roeAllowed |-> TRUE]),
    ([noStrikeUpdated |-> TRUE,jackalRunning |-> TRUE,roeAllowed |-> FALSE])
    >>
----


=============================================================================

---- CONFIG MethodRoeLease_TTrace_1796390129 ----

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
\* Generated on Fri Dec 04 18:45:31 IST 2026