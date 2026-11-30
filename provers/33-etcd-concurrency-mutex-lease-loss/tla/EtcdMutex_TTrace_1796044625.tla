---- MODULE EtcdMutex_TTrace_1796044625 ----
EXTENDS Sequences, TLCExt, EtcdMutex, Toolbox, Naturals, TLC

_expression ==
    LET EtcdMutex_TEExpression == INSTANCE EtcdMutex_TEExpression
    IN EtcdMutex_TEExpression!expression
----

_trace ==
    LET EtcdMutex_TETrace == INSTANCE EtcdMutex_TETrace
    IN EtcdMutex_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        rev = (2)
        /\
        leaseHolder = ("c2")
        /\
        inCriticalSection = ([c1 |-> TRUE, c2 |-> TRUE])
    )
----

_init ==
    /\ inCriticalSection = _TETrace[1].inCriticalSection
    /\ rev = _TETrace[1].rev
    /\ leaseHolder = _TETrace[1].leaseHolder
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ inCriticalSection  = _TETrace[i].inCriticalSection
        /\ inCriticalSection' = _TETrace[j].inCriticalSection
        /\ rev  = _TETrace[i].rev
        /\ rev' = _TETrace[j].rev
        /\ leaseHolder  = _TETrace[i].leaseHolder
        /\ leaseHolder' = _TETrace[j].leaseHolder

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("EtcdMutex_TTrace_1796044625.json", _TETrace)

=============================================================================

 Note that you can extract this module `EtcdMutex_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `EtcdMutex_TEExpression.tla` file takes precedence 
  over the module `EtcdMutex_TEExpression` below).

---- MODULE EtcdMutex_TEExpression ----
EXTENDS Sequences, TLCExt, EtcdMutex, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `EtcdMutex` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        inCriticalSection |-> inCriticalSection
        ,rev |-> rev
        ,leaseHolder |-> leaseHolder
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_inCriticalSectionUnchanged |-> inCriticalSection = inCriticalSection'
        
        \* Format the `inCriticalSection` variable as Json value.
        \* ,_inCriticalSectionJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(inCriticalSection)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_inCriticalSectionModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].inCriticalSection # _TETrace[s-1].inCriticalSection
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE EtcdMutex_TETrace ----
\*EXTENDS IOUtils, EtcdMutex, TLC
\*
\*trace == IODeserialize("EtcdMutex_TTrace_1796044625.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE EtcdMutex_TETrace ----
EXTENDS EtcdMutex, TLC

trace == 
    <<
    ([rev |-> 0,leaseHolder |-> "none",inCriticalSection |-> [c1 |-> FALSE, c2 |-> FALSE]]),
    ([rev |-> 1,leaseHolder |-> "c1",inCriticalSection |-> [c1 |-> TRUE, c2 |-> FALSE]]),
    ([rev |-> 1,leaseHolder |-> "none",inCriticalSection |-> [c1 |-> TRUE, c2 |-> FALSE]]),
    ([rev |-> 2,leaseHolder |-> "c2",inCriticalSection |-> [c1 |-> TRUE, c2 |-> TRUE]])
    >>
----


=============================================================================

---- CONFIG EtcdMutex_TTrace_1796044625 ----
CONSTANTS
    Clients = { "c1" , "c2" }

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
\* Generated on Mon Nov 30 18:47:05 IST 2026