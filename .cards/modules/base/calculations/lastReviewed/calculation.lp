
% base/workflows/review
onTransitionSetField(Card, "Mark as passed", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/review").

onTransitionSetField(Card, "Mark as failed", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/review").

% base/workflows/reviewTask
% "Changes implemented" keeps the date of "Require changes", the day when the
% reviewer reviewed the document.

onTransitionSetField(Card, "Require changes", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/reviewTask").

onTransitionSetField(Card, "Done", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/reviewTask").

onTransitionSetField(Card, "Mark as done", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/reviewTask").

onTransitionSetField(Card, "Review as OK", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/reviewTask").

onTransitionSetField(Card, "Review as not applicable", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/reviewTask").

% base/workflows/recurringTask

onTransitionSetField(Card, "Review as applicable", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/recurringTask").

onTransitionSetField(Card, "Review as not applicable", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/recurringTask").

onTransitionSetField(Card, "Done", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/recurringTask").

onTransitionSetField(Card, "Review as OK", Card, "base/fieldTypes/lastReviewed", @today()) :-
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/lastReviewed"),
    field(CardType, "workflow", "base/workflows/recurringTask").
