---------------------------- MODULE RelationshipMap ----------------------------
EXTENDS Naturals, FiniteSets

(* Four people, five drawn edges including a parallel pair for distinct events,
   one archived co-occurrence, and one superseded account of a drawn relation.
   The model has three camera positions. Pointer coordinates, zoom interpolation,
   geometry, and DOM rendering are derived in the HTML. Each transition
   corresponds to one synchronous input handler, except BrowserNavigate, which
   changes the browser fragment before its hashchange handler runs. History
   traversal is abstracted as delivery of any address in this finite set. *)

CONSTANT None
VARIABLES state, address
vars == <<state, address>>

People == {"a", "b", "c", "d"}
Edges == {"ab", "ab2", "ac", "bc", "cd", "ad", "acOld"}
Archived == {"ad"}
Superseded == {"acOld"}
HiddenRecords == Archived \cup Superseded
PointerIds == {1, 2}
Cameras == {"home", "panned", "zoomed"}
From == [e \in Edges |-> CASE e \in {"ab", "ab2", "ac", "ad", "acOld"} -> "a"
                         [] e = "bc" -> "b"
                         [] OTHER -> "c"]
To == [e \in Edges |-> CASE e \in {"ab", "ab2"} -> "b"
                       [] e \in {"ac", "bc", "acOld"} -> "c"
                       [] OTHER -> "d"]
Endpoints(e) == {From[e], To[e]}
ShownEdges == Edges \ HiddenRecords
ShownPeople == People
HighlightedEdges == IF state.person = None THEN {}
                    ELSE {e \in ShownEdges : state.person \in Endpoints(e)}
HighlightedPeople == IF state.person = None THEN {}
                     ELSE {state.person} \cup UNION {Endpoints(e) : e \in HighlightedEdges}
DimmedPeople == IF state.person = None THEN {} ELSE ShownPeople \ HighlightedPeople
DimmedEdges == IF state.person = None THEN {} ELSE ShownEdges \ HighlightedEdges
PairEdges(p) == IF p = state.person THEN {}
                ELSE {e \in HighlightedEdges : p \in Endpoints(e)}
Card == IF state.edge # None THEN state.edge ELSE state.person
Other(e, p) == IF p = From[e] THEN To[e] ELSE From[e]
TimelinePerson == IF state.edge = None THEN state.person
                  ELSE Other(state.edge, state.person)
MayClick == state.held = {} /\ ~state.blocked /\ ~state.native
Overview == <<None, None>>
Route(s) == <<s.person, s.edge>>
Routes == {Overview} \cup {<<p, None>> : p \in ShownPeople}
          \cup UNION {{<<p, e>> : p \in Endpoints(e)} : e \in ShownEdges}
BrowserAddresses == Routes \cup {<<None, "invalid">>}
Target == IF address \in Routes THEN address ELSE Overview

Init == /\ state = [person |-> None, edge |-> None, camera |-> "home",
                     held |-> {}, blocked |-> FALSE, native |-> FALSE]
        /\ address = Overview

CancelInputs(s) ==
    [s EXCEPT !.held = {}, !.native = FALSE,
              !.blocked = @ \/ s.held # {} \/ s.native]

Open(p, e, positioning) ==
    /\ p \in ShownPeople
    /\ e = None \/ (e \in ShownEdges /\ p \in Endpoints(e))
    /\ LET adjusted == CASE positioning = "center" -> {"zoomed"}
                          [] positioning = "reveal" -> {state.camera, "panned"}
                          [] OTHER -> {state.camera}
       IN \E camera \in adjusted :
           LET next == [state EXCEPT !.person = p, !.edge = e,
                                      !.camera = camera]
           IN state' = IF p = state.person THEN next ELSE CancelInputs(next)

SelectPerson(p) == Open(p, None, "reveal")
SearchPick(p) == Open(p, None, "center")

SelectEdge(e) ==
    /\ state.person # None
    /\ e \in HighlightedEdges
    /\ state' = [state EXCEPT !.edge = e]

FirstPair(edges) == IF "ab" \in edges THEN "ab"
                    ELSE CHOOSE e \in edges : TRUE

MarkerPick(p) ==
    LET edges == PairEdges(p)
    IN IF edges = {} THEN SelectPerson(p)
       ELSE SelectEdge(IF state.edge \in edges THEN state.edge ELSE FirstPair(edges))

DetailPerson(p) ==
    /\ state.edge # None
    /\ p \in Endpoints(state.edge)
    /\ SelectPerson(p)

CloseRelation ==
    /\ state.edge # None
    /\ state' = [state EXCEPT !.edge = None]

CloseFocus ==
    /\ state.person # None
    /\ state' = CancelInputs([state EXCEPT !.person = None, !.edge = None])

PointerDown(p) ==
    /\ p \notin state.held
    /\ LET next == state.held \cup {p}
           reset == state.held = {} /\ ~state.native
       IN state' = [state EXCEPT !.held = next,
                     !.native = IF Cardinality(next) = 2 THEN FALSE ELSE @,
                     !.blocked = IF Cardinality(next) = 2 THEN TRUE
                                 ELSE IF reset THEN FALSE ELSE @]

PointerMove(p, crossedThreshold) ==
    /\ p \in state.held
    /\ IF Cardinality(state.held) = 2
          THEN state' = [state EXCEPT !.camera = "zoomed"]
          ELSE IF ~state.native /\ (state.blocked \/ crossedThreshold)
                  THEN state' = [state EXCEPT !.camera = "panned", !.blocked = TRUE]
                  ELSE UNCHANGED state

PointerEnd(p, cancelled) ==
    /\ p \in state.held
    /\ state' = [state EXCEPT !.held = @ \ {p}, !.blocked = @ \/ cancelled]

NativeStart == /\ Cardinality(state.held) < 2
               /\ state' = [state EXCEPT !.native = TRUE, !.blocked = TRUE]
NativeChange == /\ state.native
                /\ state' = [state EXCEPT !.camera = "zoomed"]
NativeEnd == /\ state.native
             /\ state' = [state EXCEPT !.native = FALSE]

CameraEvent(c) == state' = [state EXCEPT !.camera = c]
Wheel(c) == /\ ~state.native
            /\ CameraEvent(c)
Blur == state' = CancelInputs(state)
BlockedClick == /\ ~MayClick
                /\ UNCHANGED state

LocalSelection ==
    \/ MayClick /\ (\E p \in People : MarkerPick(p))
    \/ MayClick /\ (\E e \in Edges : SelectEdge(e))
    \/ MayClick /\ CloseFocus
    \/ \E p \in People : DetailPerson(p)
    \/ \E p \in People : SearchPick(p)
    \/ \E e \in Edges : SelectEdge(e)
    \/ CloseRelation
    \/ CloseFocus

LocalNavigation == /\ LocalSelection /\ address' = Route(state')

BrowserNavigate ==
    /\ address' \in BrowserAddresses \ {address}
    /\ UNCHANGED state

FollowHash ==
    /\ UNCHANGED address
    /\ IF Target # Overview THEN
           Open(Target[1], Target[2], IF Target[1] = state.person THEN "keep" ELSE "center")
       ELSE IF state.person # None THEN CloseFocus ELSE UNCHANGED state

GestureOrCamera ==
    \/ \E p \in PointerIds : PointerDown(p)
    \/ \E p \in PointerIds, crossed \in BOOLEAN : PointerMove(p, crossed)
    \/ \E p \in PointerIds, cancelled \in BOOLEAN : PointerEnd(p, cancelled)
    \/ NativeStart \/ NativeChange \/ NativeEnd
    \/ \E c \in Cameras : CameraEvent(c) \/ Wheel(c)
    \/ Blur \/ BlockedClick

Next == LocalNavigation \/ BrowserNavigate \/ FollowHash \/ (GestureOrCamera /\ UNCHANGED address)
Spec == Init /\ [][Next]_vars /\ WF_vars(FollowHash)

Typed == state \in [person : People \cup {None}, edge : Edges \cup {None},
                    camera : Cameras,
                    held : SUBSET PointerIds, blocked : BOOLEAN, native : BOOLEAN]
AddressTyped == address \in BrowserAddresses /\ Route(state) \in Routes
CanFollowAddress == Target # Route(state) => ENABLED FollowHash
SelectionIsVisible ==
    /\ state.edge # None => /\ state.person # None
                            /\ state.edge \in HighlightedEdges
    /\ state.person # None => state.person \in HighlightedPeople
AllElementsRemain ==
    /\ ShownPeople = People
    /\ ShownEdges \cup HiddenRecords = Edges
    /\ ShownEdges \cap HiddenRecords = {}
HiddenRecordsStayHidden ==
    /\ HighlightedEdges \cap HiddenRecords = {}
    /\ state.edge \notin HiddenRecords
    /\ state.person = "a" => "d" \notin HighlightedPeople
SingleCardForCombinedAccounts ==
    /\ state.person = "a" => PairEdges("c") = {"ac"}
    /\ state.person = "c" => PairEdges("a") = {"ac"}
    /\ ~ENABLED SelectEdge("acOld")
OnlyNeighborsHighlighted ==
    /\ state.person = None => HighlightedPeople = {} /\ HighlightedEdges = {}
    /\ state.person # None =>
          /\ HighlightedPeople \cup DimmedPeople = ShownPeople
          /\ HighlightedPeople \cap DimmedPeople = {}
          /\ HighlightedEdges \cup DimmedEdges = ShownEdges
          /\ HighlightedEdges \cap DimmedEdges = {}
          /\ \A p \in ShownPeople \ {state.person} :
              (p \in HighlightedPeople) <=>
                 \E e \in ShownEdges : Endpoints(e) = {state.person, p}
NoCardBeforeSelection == (Card = None) <=> (state.person = None)
TimelineMatchesCard ==
    /\ (TimelinePerson = None) <=> (state.person = None)
    /\ state.edge = None => TimelinePerson = state.person
    /\ state.edge # None =>
          /\ TimelinePerson \in HighlightedPeople \ {state.person}
          /\ Endpoints(state.edge) = {state.person, TimelinePerson}

GestureExclusion == /\ state.native => /\ Cardinality(state.held) < 2
                                        /\ state.blocked
                    /\ Cardinality(state.held) = 2 => state.blocked
CanLeaveFocus == state.person # None => ENABLED CloseFocus
CanGoUpOneLevel == state.edge # None => ENABLED CloseRelation

ClosingFocusKeepsCamera ==
    [][(state.person # None /\ state'.person = None)
         => state'.camera = state.camera]_state
GoingUpKeepsPersonAndCamera ==
    [][CloseRelation => /\ state'.person = state.person
                        /\ state'.edge = None
                        /\ state'.camera = state.camera]_state
SamePersonHistoryKeepsCamera ==
    [][(FollowHash /\ state.person # None /\ Target[1] = state.person)
         => state'.camera = state.camera]_vars
ContextualPickKeepsFocus ==
    [][\A p \in People :
         (MayClick /\ PairEdges(p) # {} /\ MarkerPick(p)) =>
            /\ state'.person = state.person
            /\ state'.edge \in PairEdges(p)
            /\ TimelinePerson' = p
            /\ (state.edge \in PairEdges(p) => state'.edge = state.edge)]_state

InputKeepsSelection ==
    [][(Blur \/ BlockedClick \/ NativeStart \/ NativeChange \/ NativeEnd \/
         (\E p \in PointerIds : PointerDown(p)) \/
         (\E p \in PointerIds, t \in BOOLEAN : PointerMove(p,t) \/ PointerEnd(p,t)))
        => /\ state.person = state'.person /\ state.edge = state'.edge]_state
LocalAddressMatches == [][LocalNavigation => address' = Route(state')]_vars
HashSelectsLatestTarget == [][FollowHash => Route(state') = Target]_vars
StableAddressEventuallyOpens ==
    \A target \in Routes : (<>[](Target = target)) => (<>[](Route(state) = target))
=============================================================================
