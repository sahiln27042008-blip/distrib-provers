---- MODULE AugmentLoadLease_TTrace_1796407830 ----
EXTENDS Sequences, TLCExt, Toolbox, AugmentLoadLease, Naturals, TLC

_expression ==
    LET AugmentLoadLease_TEExpression == INSTANCE AugmentLoadLease_TEExpression
    IN AugmentLoadLease_TEExpression!expression
----

_trace ==
    LET AugmentLoadLease_TETrace == INSTANCE AugmentLoadLease_TETrace
    IN AugmentLoadLease_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        bookings = (2)
    )
----

_init ==
    /\ bookings = _TETrace[1].bookings
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ bookings  = _TETrace[i].bookings
        /\ bookings' = _TETrace[j].bookings

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("AugmentLoadLease_TTrace_1796407830.json", _TETrace)

=============================================================================

 Note that you can extract this module `AugmentLoadLease_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `AugmentLoadLease_TEExpression.tla` file takes precedence 
  over the module `AugmentLoadLease_TEExpression` below).

---- MODULE AugmentLoadLease_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, AugmentLoadLease, Naturals, TLC

expression == 
    [
        \* To hide variables of the `AugmentLoadLease` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        bookings |-> bookings
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_bookingsUnchanged |-> bookings = bookings'
        
        \* Format the `bookings` variable as Json value.
        \* ,_bookingsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(bookings)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_bookingsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].bookings # _TETrace[s-1].bookings
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE AugmentLoadLease_TETrace ----
\*EXTENDS IOUtils, AugmentLoadLease, TLC
\*
\*trace == IODeserialize("AugmentLoadLease_TTrace_1796407830.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE AugmentLoadLease_TETrace ----
EXTENDS AugmentLoadLease, TLC

trace == 
    <<
    ([bookings |-> 0]),
    ([bookings |-> 2])
    >>
----


=============================================================================

---- CONFIG AugmentLoadLease_TTrace_1796407830 ----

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
\* Generated on Fri Dec 04 23:40:31 IST 2026