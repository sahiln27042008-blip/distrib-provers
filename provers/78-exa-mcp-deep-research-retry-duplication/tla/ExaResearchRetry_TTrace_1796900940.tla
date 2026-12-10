---- MODULE ExaResearchRetry_TTrace_1796900940 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, ExaResearchRetry

_expression ==
    LET ExaResearchRetry_TEExpression == INSTANCE ExaResearchRetry_TEExpression
    IN ExaResearchRetry_TEExpression!expression
----

_trace ==
    LET ExaResearchRetry_TETrace == INSTANCE ExaResearchRetry_TETrace
    IN ExaResearchRetry_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        jobs = (2)
        /\
        done = (TRUE)
        /\
        attempt = (1)
    )
----

_init ==
    /\ jobs = _TETrace[1].jobs
    /\ done = _TETrace[1].done
    /\ attempt = _TETrace[1].attempt
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ jobs  = _TETrace[i].jobs
        /\ jobs' = _TETrace[j].jobs
        /\ done  = _TETrace[i].done
        /\ done' = _TETrace[j].done
        /\ attempt  = _TETrace[i].attempt
        /\ attempt' = _TETrace[j].attempt

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("ExaResearchRetry_TTrace_1796900940.json", _TETrace)

=============================================================================

 Note that you can extract this module `ExaResearchRetry_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `ExaResearchRetry_TEExpression.tla` file takes precedence 
  over the module `ExaResearchRetry_TEExpression` below).

---- MODULE ExaResearchRetry_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, ExaResearchRetry

expression == 
    [
        \* To hide variables of the `ExaResearchRetry` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        jobs |-> jobs
        ,done |-> done
        ,attempt |-> attempt
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_jobsUnchanged |-> jobs = jobs'
        
        \* Format the `jobs` variable as Json value.
        \* ,_jobsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(jobs)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_jobsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].jobs # _TETrace[s-1].jobs
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE ExaResearchRetry_TETrace ----
\*EXTENDS IOUtils, TLC, ExaResearchRetry
\*
\*trace == IODeserialize("ExaResearchRetry_TTrace_1796900940.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE ExaResearchRetry_TETrace ----
EXTENDS TLC, ExaResearchRetry

trace == 
    <<
    ([jobs |-> 0,done |-> FALSE,attempt |-> 0]),
    ([jobs |-> 1,done |-> FALSE,attempt |-> 1]),
    ([jobs |-> 2,done |-> TRUE,attempt |-> 1])
    >>
----


=============================================================================

---- CONFIG ExaResearchRetry_TTrace_1796900940 ----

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
\* Generated on Thu Dec 10 16:39:06 IST 2026