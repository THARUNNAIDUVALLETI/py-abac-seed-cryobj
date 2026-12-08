--------------------------- MODULE raft_zt_auth ---------------------------
\* Extension of the Raft specification (raft.tla, Ongaro 2014) with the
\* zero-trust guard described in the project: a compromised member forges
\* messages, the guard denies them and records strikes, a node isolates a
\* sender at MaxStrikes, and a signed notice tells the other nodes.
\*
\* Abstractions (stated, not hidden):
\*  - A forged message is a RequestVote-style message with an inflated term.
\*    Without a guard, Raft would obey it (UpdateTerm) and step down.
\*  - The policy decision is abstracted to "deny any forged message".
\*  - Notices are authenticated (HMAC): only honest nodes issue them and they
\*    cannot be forged by a compromised node.
\*  - Time and the 120 s freshness window are not modelled.
EXTENDS raft

CONSTANTS Compromised,   \* set of compromised servers
          MaxStrikes,    \* strikes that trigger isolation (3 in the project)
          BadTerm,       \* term carried by a forged message
          GuardOn,       \* TRUE: guard enabled; FALSE: no guard (baseline)
          KeyLeaked,     \* TRUE: the attacker holds the HMAC key
          VerifySig      \* TRUE: nodes check the signature on notices

VARIABLES strikes,       \* strikes[i][j]: strikes node i holds against sender j
          blocked,       \* blocked[i]: senders node i drops
          notices,       \* set of signed notices sent
          badMsgs        \* forged messages in flight

ztVars  == <<strikes, blocked, notices, badMsgs>>
allVars == <<vars, ztVars>>
Honest  == Server \ Compromised

ZInit == /\ strikes = [i \in Server |-> [j \in Server |-> 0]]
         /\ blocked = [i \in Server |-> {}]
         /\ notices = {}
         /\ badMsgs = {}

ZTInit == Init /\ ZInit

\* Normal Raft behaviour, except that a node drops messages from a sender
\* it has blocked (the network-level isolation).
RaftStep ==
    /\ \/ \E i \in Server : Restart(i)
       \/ \E i \in Server : Timeout(i)
       \/ \E i,j \in Server : RequestVote(i, j)
       \/ \E i \in Server : BecomeLeader(i)
       \/ \E i \in Server, v \in Value : ClientRequest(i, v)
       \/ \E i \in Server : AdvanceCommitIndex(i)
       \/ \E i,j \in Server : AppendEntries(i, j)
       \/ \E m \in DOMAIN messages :
             /\ m.msource \notin blocked[m.mdest]
             /\ Receive(m)
       \/ \E m \in DOMAIN messages : DropMessage(m)
    /\ allLogs' = allLogs \cup {log[i] : i \in Server}
    /\ UNCHANGED ztVars

\* A compromised member sends a forged message to an honest node.
Forge(c, j, k) ==
    /\ c \in Compromised
    /\ j \in Honest
    /\ LET m == [msource |-> c, mdest |-> j, mterm |-> BadTerm, mseq |-> k]
       IN /\ m \notin badMsgs
          /\ badMsgs' = badMsgs \cup {m}
    /\ UNCHANGED <<vars, strikes, blocked, notices>>

\* Guard on: the forged message is denied and the sender gets a strike.
GuardDeny(m) ==
    /\ GuardOn
    /\ m \in badMsgs
    /\ badMsgs' = badMsgs \ {m}
    /\ strikes' = [strikes EXCEPT ![m.mdest][m.msource] =
                      IF m.msource \in blocked[m.mdest] THEN @
                      ELSE Min({@ + 1, MaxStrikes})]
    /\ UNCHANGED <<vars, blocked, notices>>

\* Guard off (baseline): the forged message reaches Raft and is obeyed.
ProcessBad(m) ==
    /\ ~GuardOn
    /\ m \in badMsgs
    /\ LET i == m.mdest IN
       /\ \/ /\ m.mterm > currentTerm[i]
             /\ currentTerm' = [currentTerm EXCEPT ![i] = m.mterm]
             /\ state'       = [state       EXCEPT ![i] = Follower]
             /\ votedFor'    = [votedFor    EXCEPT ![i] = Nil]
          \/ /\ m.mterm <= currentTerm[i]
             /\ UNCHANGED serverVars
    /\ badMsgs' = badMsgs \ {m}
    /\ UNCHANGED <<messages, allLogs, candidateVars, leaderVars, logVars,
                   strikes, blocked, notices>>

\* Node i isolates j at MaxStrikes and sends a signed notice.
Isolate(i, j) ==
    /\ i \in Honest
    /\ strikes[i][j] >= MaxStrikes
    /\ j \notin blocked[i]
    /\ blocked' = [blocked EXCEPT ![i] = @ \cup {j}]
    /\ notices' = notices \cup {[nsrc |-> i, ntarget |-> j, sig |-> TRUE]}
    /\ UNCHANGED <<vars, strikes, badMsgs>>

\* An honest node accepts an authenticated notice and blocks the target.
ReceiveNotice(n, k) ==
    /\ n \in notices
    /\ (VerifySig => n.sig)
    /\ k \in Honest
    /\ n.ntarget \notin blocked[k]
    /\ blocked' = [blocked EXCEPT ![k] = @ \cup {n.ntarget}]
    /\ UNCHANGED <<vars, strikes, notices, badMsgs>>

\* The attacker injects a notice naming an honest node. The signature is valid
\* only if the attacker holds the key (ideal MAC: a valid tag cannot be built
\* without the key).
ForgeNotice(s, t) ==
    /\ t \in Honest
    /\ LET n == [nsrc |-> s, ntarget |-> t, sig |-> KeyLeaked]
       IN /\ n \notin notices
          /\ notices' = notices \cup {n}
    /\ UNCHANGED <<vars, strikes, blocked, badMsgs>>

ZTNext ==
    \/ RaftStep
    \/ \E c \in Compromised, j \in Honest, k \in 1..MaxStrikes : Forge(c, j, k)
    \/ \E m \in badMsgs : GuardDeny(m)
    \/ \E m \in badMsgs : ProcessBad(m)
    \/ \E i \in Honest, j \in Server : Isolate(i, j)
    \/ \E n \in notices, k \in Honest : ReceiveNotice(n, k)
    \/ \E s \in Compromised, t \in Honest : ForgeNotice(s, t)

ZTSpec == ZTInit /\ [][ZTNext]_allVars

-----------------------------------------------------------------------------
\* Properties

\* No honest node is ever blocked by another honest node.
HonestNeverBlocked == \A i \in Server : blocked[i] \subseteq Compromised

\* A forged message must never push an honest node past the honest terms.
NoTermInflation == \A i \in Honest : currentTerm[i] < BadTerm

\* Raft's election safety still holds with the guard in place.
ElectionSafety ==
    \A i, j \in Server :
        (state[i] = Leader /\ state[j] = Leader /\ currentTerm[i] = currentTerm[j])
            => i = j

\* Deliberately falsifiable: TLC reports a trace in which every honest node
\* has blocked every compromised node, showing that full isolation is reachable.
NotFullyIsolated == ~(\A i \in Honest : Compromised \subseteq blocked[i])

\* Keeps the model finite.
Bound == /\ \A i \in Server : currentTerm[i] <= 2 \/ currentTerm[i] = BadTerm
         /\ Cardinality(DOMAIN messages) <= 1
         /\ \A i \in Server : Len(log[i]) <= 0

\* Smaller bound for a complete check of the guard itself: Raft messages are
\* switched off, so only elections timeouts, forged messages, strikes,
\* isolation and notices remain.
BoundGuard == Bound /\ Cardinality(DOMAIN messages) = 0
=============================================================================
