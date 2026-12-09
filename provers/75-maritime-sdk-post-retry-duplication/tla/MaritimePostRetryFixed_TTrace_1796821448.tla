---- MODULE MaritimePostRetryFixed_TTrace_1796821448 ----
EXTENDS Sequences, TLCExt, Toolbox, MaritimePostRetryFixed, Naturals, TLC

_expression ==
    LET MaritimePostRetryFixed_TEExpression == INSTANCE MaritimePostRetryFixed_TEExpression
    IN MaritimePostRetryFixed_TEExpression!expression
----

_trace ==
    LET MaritimePostRetryFixed_TETrace == INSTANCE MaritimePostRetryFixed_TETrace
    IN MaritimePostRetryFixed_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        created = (1)
        /\
        seenKey = (TRUE)
        /\
        done = (TRUE)
        /\
        attempt = (2)
    )
----

_init ==
    /\ done = _TETrace[1].done
    /\ seenKey = _TETrace[1].seenKey
    /\ attempt = _TETrace[1].attempt
    /\ created = _TETrace[1].created
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ done  = _TETrace[i].done
        /\ done' = _TETrace[j].done
        /\ seenKey  = _TETrace[i].seenKey
        /\ seenKey' = _TETrace[j].seenKey
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ created  = _TETrace[i].created
        /\ created' = _TETrace[j].created

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MaritimePostRetryFixed_TTrace_1796821448.json", _TETrace)

=============================================================================

 Note that you can extract this module `MaritimePostRetryFixed_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MaritimePostRetryFixed_TEExpression.tla` file takes precedence 
  over the module `MaritimePostRetryFixed_TEExpression` below).

---- MODULE MaritimePostRetryFixed_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, MaritimePostRetryFixed, Naturals, TLC

expression == 
    [
        \* To hide variables of the `MaritimePostRetryFixed` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        done |-> done
        ,seenKey |-> seenKey
        ,attempt |-> attempt
        ,created |-> created
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_doneUnchanged |-> done = done'
        
        \* Format the `done` variable as Json value.
        \* ,_doneJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(done)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_doneModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].done # _TETrace[s-1].done
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE MaritimePostRetryFixed_TETrace ----
\*EXTENDS IOUtils, MaritimePostRetryFixed, TLC
\*
\*trace == IODeserialize("MaritimePostRetryFixed_TTrace_1796821448.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MaritimePostRetryFixed_TETrace ----
EXTENDS MaritimePostRetryFixed, TLC

trace == 
    <<
    ([created |-> 0,seenKey |-> FALSE,done |-> FALSE,attempt |-> 0]),
    ([created |-> 1,seenKey |-> TRUE,done |-> FALSE,attempt |-> 1]),
    ([created |-> 1,seenKey |-> TRUE,done |-> TRUE,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG MaritimePostRetryFixed_TTrace_1796821448 ----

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
\* Generated on Wed Dec 09 18:34:09 IST 2026