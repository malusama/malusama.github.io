-------------------------- MODULE ArchiveSearch --------------------------

(* The archive contains the person index. One article-index fetch can be active;
   its completion renders the current controls, including any intervening
   edits, clears or filter changes. Loading failures can be retried. Query
   classes represent matching both, either, or neither kind of result. *)

VARIABLE state

Queries == {"empty", "person", "article", "both", "miss"}
Stages == {"idle", "loading", "ready", "failed"}
Matches(q, filtered) ==
    (IF q \in {"person", "both"} /\ ~filtered THEN {"person"} ELSE {})
    \cup (IF q \in {"empty", "article", "both"} THEN {"article"} ELSE {})

Render(q, filtered, stage) ==
    [query |-> q, filtered |-> filtered, stage |-> stage,
     display |-> IF q = "empty" /\ ~filtered THEN "archive"
                 ELSE IF stage = "ready" THEN "results" ELSE stage,
     results |-> IF stage = "ready" /\ (q # "empty" \/ filtered)
                 THEN Matches(q, filtered) ELSE {}]

Start(stage) == IF stage \in {"idle", "failed"} THEN "loading" ELSE stage

Init == state = Render("empty", FALSE, "idle")
Edit(q) == state' = Render(q, state.filtered, Start(state.stage))
ToggleFilter == state' = Render(state.query, ~state.filtered, Start(state.stage))
Focus == state' = Render(state.query, state.filtered, Start(state.stage))
Clear == state' = Render("empty", FALSE, Start(state.stage))

Finish(stage) == /\ state.stage = "loading"
                 /\ state' = Render(state.query, state.filtered, stage)

Next == (\E q \in Queries : Edit(q)) \/ ToggleFilter \/ Focus \/ Clear
        \/ Finish("ready") \/ Finish("failed")

Spec == Init /\ [][Next]_state

Typed == state \in [query : Queries, filtered : BOOLEAN, stage : Stages,
                    display : Stages \cup {"archive", "results"},
                    results : SUBSET {"person", "article"}]
ControlsMatchResults ==
    /\ (state.display = "archive") <=> (state.query = "empty" /\ ~state.filtered)
    /\ state.display = "results" => state.results = Matches(state.query, state.filtered)
    /\ state.display # "results" => state.results = {}
    /\ "person" \in state.results => ~state.filtered /\ state.query \in {"person", "both"}
NoLoadingLockout == state.stage = "failed" => ENABLED (Focus /\ state'.stage = "loading")
OnlyActiveAttemptSettles ==
    [][((state.stage # state'.stage /\ state'.stage \in {"ready", "failed"})
        => state.stage = "loading")]_state
ReadyIndexIsReused == [][(state.stage = "ready" => state'.stage = "ready")]_state
===========================================================================
