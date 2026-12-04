---- MODULE AeroC2Lease_TTrace_1796407803 ----
EXTENDS Sequences, TLCExt, AeroC2Lease, Toolbox, Naturals, TLC

_expression ==
    LET AeroC2Lease_TEExpression == INSTANCE AeroC2Lease_TEExpression
    IN AeroC2Lease_TEExpression!expression
----

_trace ==
    LET AeroC2Lease_TETrace == INSTANCE AeroC2Lease_TETrace
    IN AeroC2Lease_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        groundActive = (TRUE)
        /\
        rfUp = (FALSE)
        /\
        onboardFailsafe = (TRUE)
    )
----

_init ==
    /\ rfUp = _TETrace[1].rfUp
    /\ groundActive = _TETrace[1].groundActive
    /\ onboardFailsafe = _TETrace[1].onboardFailsafe
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ rfUp  = _TETrace[i].rfUp
        /\ rfUp' = _TETrace[j].rfUp
        /\ groundActive  = _TETrace[i].groundActive
        /\ groundActive' = _TETrace[j].groundActive
        /\ onboardFailsafe  = _TETrace[i].onboardFailsafe
        /\ onboardFailsafe' = _TETrace[j].onboardFailsafe

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AeroC2Lease_TTrace_1796407803.json", _TETrace)

=============================================================================

 Note that you can extract this module `AeroC2Lease_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AeroC2Lease_TEExpression.tla` file takes precedence 
  over the module `AeroC2Lease_TEExpression` below).

---- MODULE AeroC2Lease_TEExpression ----
EXTENDS Sequences, TLCExt, AeroC2Lease, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AeroC2Lease` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        rfUp |-> rfUp
        ,groundActive |-> groundActive
        ,onboardFailsafe |-> onboardFailsafe
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_rfUpUnchanged |-> rfUp = rfUp'
        
        \* Format the `rfUp` variable as Json value.
        \* ,_rfUpJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(rfUp)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_rfUpModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].rfUp # _TETrace[s-1].rfUp
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AeroC2Lease_TETrace ----
\*EXTENDS IOUtils, AeroC2Lease, TLC
\*
\*trace == IODeserialize("AeroC2Lease_TTrace_1796407803.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AeroC2Lease_TETrace ----
EXTENDS AeroC2Lease, TLC

trace == 
    <<
    ([groundActive |-> TRUE,rfUp |-> TRUE,onboardFailsafe |-> FALSE]),
    ([groundActive |-> TRUE,rfUp |-> FALSE,onboardFailsafe |-> TRUE])
    >>
----


=============================================================================

---- CONFIG AeroC2Lease_TTrace_1796407803 ----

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
\* Generated on Fri Dec 04 23:40:04 IST 2026