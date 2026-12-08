---- MODULE raft_zt_TTrace_1796751195 ----
EXTENDS Sequences, TLCExt, Toolbox, raft_zt_TEConstants, Naturals, TLC, raft_zt

_expression ==
    LET raft_zt_TEExpression == INSTANCE raft_zt_TEExpression
    IN raft_zt_TEExpression!expression
----

_trace ==
    LET raft_zt_TETrace == INSTANCE raft_zt_TETrace
    IN raft_zt_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        votedFor = ((s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil))
        /\
        log = ((s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>))
        /\
        voterLog = ((s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>))
        /\
        nextIndex = ((s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)))
        /\
        elections = ({})
        /\
        allLogs = ({})
        /\
        notices = ({[nsrc |-> s1, ntarget |-> s3]})
        /\
        currentTerm = ((s1 :> 1 @@ s2 :> 1 @@ s3 :> 1))
        /\
        blocked = ((s1 :> {s3} @@ s2 :> {s3} @@ s3 :> {}))
        /\
        votesResponded = ((s1 :> {} @@ s2 :> {} @@ s3 :> {}))
        /\
        votesGranted = ((s1 :> {} @@ s2 :> {} @@ s3 :> {}))
        /\
        strikes = ((s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 3) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)))
        /\
        messages = (<<>>)
        /\
        matchIndex = ((s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)))
        /\
        badMsgs = ({})
        /\
        state = ((s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower))
        /\
        commitIndex = ((s1 :> 0 @@ s2 :> 0 @@ s3 :> 0))
    )
----

_init ==
    /\ elections = _TETrace[1].elections
    /\ strikes = _TETrace[1].strikes
    /\ blocked = _TETrace[1].blocked
    /\ messages = _TETrace[1].messages
    /\ matchIndex = _TETrace[1].matchIndex
    /\ log = _TETrace[1].log
    /\ state = _TETrace[1].state
    /\ allLogs = _TETrace[1].allLogs
    /\ commitIndex = _TETrace[1].commitIndex
    /\ notices = _TETrace[1].notices
    /\ currentTerm = _TETrace[1].currentTerm
    /\ votesResponded = _TETrace[1].votesResponded
    /\ nextIndex = _TETrace[1].nextIndex
    /\ votesGranted = _TETrace[1].votesGranted
    /\ voterLog = _TETrace[1].voterLog
    /\ votedFor = _TETrace[1].votedFor
    /\ badMsgs = _TETrace[1].badMsgs
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ elections  = _TETrace[i].elections
        /\ elections' = _TETrace[j].elections
        /\ strikes  = _TETrace[i].strikes
        /\ strikes' = _TETrace[j].strikes
        /\ blocked  = _TETrace[i].blocked
        /\ blocked' = _TETrace[j].blocked
        /\ messages  = _TETrace[i].messages
        /\ messages' = _TETrace[j].messages
        /\ matchIndex  = _TETrace[i].matchIndex
        /\ matchIndex' = _TETrace[j].matchIndex
        /\ log  = _TETrace[i].log
        /\ log' = _TETrace[j].log
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ allLogs  = _TETrace[i].allLogs
        /\ allLogs' = _TETrace[j].allLogs
        /\ commitIndex  = _TETrace[i].commitIndex
        /\ commitIndex' = _TETrace[j].commitIndex
        /\ notices  = _TETrace[i].notices
        /\ notices' = _TETrace[j].notices
        /\ currentTerm  = _TETrace[i].currentTerm
        /\ currentTerm' = _TETrace[j].currentTerm
        /\ votesResponded  = _TETrace[i].votesResponded
        /\ votesResponded' = _TETrace[j].votesResponded
        /\ nextIndex  = _TETrace[i].nextIndex
        /\ nextIndex' = _TETrace[j].nextIndex
        /\ votesGranted  = _TETrace[i].votesGranted
        /\ votesGranted' = _TETrace[j].votesGranted
        /\ voterLog  = _TETrace[i].voterLog
        /\ voterLog' = _TETrace[j].voterLog
        /\ votedFor  = _TETrace[i].votedFor
        /\ votedFor' = _TETrace[j].votedFor
        /\ badMsgs  = _TETrace[i].badMsgs
        /\ badMsgs' = _TETrace[j].badMsgs

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("raft_zt_TTrace_1796751195.json", _TETrace)

=============================================================================

 Note that you can extract this module `raft_zt_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `raft_zt_TEExpression.tla` file takes precedence 
  over the module `raft_zt_TEExpression` below).

---- MODULE raft_zt_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, raft_zt_TEConstants, Naturals, TLC, raft_zt

expression == 
    [
        \* To hide variables of the `raft_zt` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        elections |-> elections
        ,strikes |-> strikes
        ,blocked |-> blocked
        ,messages |-> messages
        ,matchIndex |-> matchIndex
        ,log |-> log
        ,state |-> state
        ,allLogs |-> allLogs
        ,commitIndex |-> commitIndex
        ,notices |-> notices
        ,currentTerm |-> currentTerm
        ,votesResponded |-> votesResponded
        ,nextIndex |-> nextIndex
        ,votesGranted |-> votesGranted
        ,voterLog |-> voterLog
        ,votedFor |-> votedFor
        ,badMsgs |-> badMsgs
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_electionsUnchanged |-> elections = elections'
        
        \* Format the `elections` variable as Json value.
        \* ,_electionsJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(elections)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_electionsModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].elections # _TETrace[s-1].elections
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE raft_zt_TETrace ----
\*EXTENDS IOUtils, raft_zt_TEConstants, TLC, raft_zt
\*
\*trace == IODeserialize("raft_zt_TTrace_1796751195.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE raft_zt_TETrace ----
EXTENDS raft_zt_TEConstants, TLC, raft_zt

trace == 
    <<
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {[msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 1]},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {[msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 1], [msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 2]},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {[msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 1], [msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 2], [msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 3]},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 1) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {[msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 2], [msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 3]},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 2) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {[msource |-> s3, mdest |-> s1, mterm |-> 4, mseq |-> 2]},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 3) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {[nsrc |-> s1, ntarget |-> s3]},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {s3} @@ s2 :> {} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 3) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)]),
    ([votedFor |-> (s1 :> Nil @@ s2 :> Nil @@ s3 :> Nil),log |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),voterLog |-> (s1 :> <<>> @@ s2 :> <<>> @@ s3 :> <<>>),nextIndex |-> (s1 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s2 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1) @@ s3 :> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1)),elections |-> {},allLogs |-> {},notices |-> {[nsrc |-> s1, ntarget |-> s3]},currentTerm |-> (s1 :> 1 @@ s2 :> 1 @@ s3 :> 1),blocked |-> (s1 :> {s3} @@ s2 :> {s3} @@ s3 :> {}),votesResponded |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),votesGranted |-> (s1 :> {} @@ s2 :> {} @@ s3 :> {}),strikes |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 3) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),messages |-> <<>>,matchIndex |-> (s1 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s2 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0) @@ s3 :> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)),badMsgs |-> {},state |-> (s1 :> Follower @@ s2 :> Follower @@ s3 :> Follower),commitIndex |-> (s1 :> 0 @@ s2 :> 0 @@ s3 :> 0)])
    >>
----


=============================================================================

---- MODULE raft_zt_TEConstants ----
EXTENDS raft_zt

CONSTANTS s1, s2, s3, v1

=============================================================================

---- CONFIG raft_zt_TTrace_1796751195 ----
CONSTANTS
    Server = { s1 , s2 , s3 }
    Compromised = { s3 }
    Value = { v1 }
    Follower = Follower
    Candidate = Candidate
    Leader = Leader
    Nil = Nil
    RequestVoteRequest = RequestVoteRequest
    RequestVoteResponse = RequestVoteResponse
    AppendEntriesRequest = AppendEntriesRequest
    AppendEntriesResponse = AppendEntriesResponse
    MaxStrikes = 3
    BadTerm = 4
    GuardOn = TRUE
    AppendEntriesRequest = AppendEntriesRequest
    Leader = Leader
    s1 = s1
    AppendEntriesResponse = AppendEntriesResponse
    RequestVoteResponse = RequestVoteResponse
    Candidate = Candidate
    Nil = Nil
    v1 = v1
    s2 = s2
    RequestVoteRequest = RequestVoteRequest
    s3 = s3
    Follower = Follower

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
\* Generated on Tue Dec 08 17:33:21 GMT 2026