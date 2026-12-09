---- MODULE MaritimePostRetry_TTrace_1796821447 ----
EXTENDS Sequences, TLCExt, MaritimePostRetry, Toolbox, Naturals, TLC

_expression ==
    LET MaritimePostRetry_TEExpression == INSTANCE MaritimePostRetry_TEExpression
    IN MaritimePostRetry_TEExpression!expression
----

_trace ==
    LET MaritimePostRetry_TETrace == INSTANCE MaritimePostRetry_TETrace
    IN MaritimePostRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        created = (2)
        /\
        done = (FALSE)
        /\
        attempt = (2)
    )
----

_init ==
    /\ done = _TETrace[1].done
    /\ attempt = _TETrace[1].attempt
    /\ created = _TETrace[1].created
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ done  = _TETrace[i].done
        /\ done' = _TETrace[j].done
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt
        /\ created  = _TETrace[i].created
        /\ created' = _TETrace[j].created

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("MaritimePostRetry_TTrace_1796821447.json", _TETrace)

=============================================================================

 Note that you can extract this module `MaritimePostRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `MaritimePostRetry_TEExpression.tla` file takes precedence 
  over the module `MaritimePostRetry_TEExpression` below).

---- MODULE MaritimePostRetry_TEExpression ----
EXTENDS Sequences, TLCExt, MaritimePostRetry, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `MaritimePostRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        done |-> done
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
\*---- MODULE MaritimePostRetry_TETrace ----
\*EXTENDS IOUtils, MaritimePostRetry, TLC
\*
\*trace == IODeserialize("MaritimePostRetry_TTrace_1796821447.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE MaritimePostRetry_TETrace ----
EXTENDS MaritimePostRetry, TLC

trace == 
    <<
    ([created |-> 0,done |-> FALSE,attempt |-> 0]),
    ([created |-> 1,done |-> FALSE,attempt |-> 1]),
    ([created |-> 2,done |-> FALSE,attempt |-> 2])
    >>
----


=============================================================================

---- CONFIG MaritimePostRetry_TTrace_1796821447 ----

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
\* Generated on Wed Dec 09 18:34:08 IST 2026