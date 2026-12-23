%
% Improvements (E20-D20)
%
% The list "Improvements" (identifier "ismsa_register_improvements") holds the nonconformities,
% the observations, and the improvement ideas of a governance programme
% (ismsa/cardTypes/improvement). They come from audits, incidents, reviews, tests, and other
% sources. A nonconformity also has the steps of ISO/IEC 27001 clause 10.2: the immediate
% correction, the root cause, the corrective action, and the effectiveness review.
%
% The list is the planned evidence of the activity "Handle nonconformities and improvements"
% (ismsa/calculations/homeLibraries), when it has at least one improvement with a kind and its own
% title (E20-D34). The list has
% an assessment, so that the activity can read it as it reads the assessment of a document or a
% review.
%

% ismsa_improvementList(List): the card is a list "Improvements".

ismsa_improvementList(List) :-
    base_projectCardType(List, "ismsa/cardTypes/register"),
    field(List, "base/fieldTypes/identifier", "ismsa_register_improvements").

% ismsa_improvementListItem(List, Card): the improvement Card is in the list List.

ismsa_improvementListItem(List, Card) :-
    ismsa_improvementList(List),
    parent(Card, List),
    base_projectCardType(Card, "ismsa/cardTypes/improvement").

% ismsa_improvementDefaultTitle(Title): the title of a new improvement from the template
% ismsa/templates/improvement.

ismsa_improvementDefaultTitle("Untitled improvement").

% ismsa_namedImprovement(Card): the improvement has a title other than the default title.

ismsa_namedImprovement(Card) :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "title", Title),
    not ismsa_improvementDefaultTitle(Title).

% ismsa_recordedImprovement(List, Card): the improvement Card in the list List has a kind and its
% own title (E20-D34). Only such an improvement counts in the assessment of the list, so that an
% empty improvement, or one that has only a kind, does not make the activity OK.

ismsa_recordedImprovement(List, Card) :-
    ismsa_improvementListItem(List, Card),
    field(Card, "ismsa/fieldTypes/improvementKind", _),
    ismsa_namedImprovement(Card).

% ismsa_improvementListWithoutRecord(List): the list has no recorded improvement, that is, no
% improvement with a kind and its own title (ismsa_recordedImprovement). The list can be empty, or
% have only improvements without a kind or with the default title. Such a list is not evidence of the activity yet (the link rule in ismsa/calculations/centralControls), so a new list
% leaves the activity as it is without the list. The status block of the activity shows the list
% with its next action (ismsa_activityPendingEvidence in ismsa/calculations/activityStatus).

ismsa_improvementListWithoutRecord(List) :-
    ismsa_improvementList(List),
    not ismsa_recordedImprovement(List, _).

policyCheckFailure(
    Card,
    "Improvement",
    "'Kind' is a required field",
    "Select the kind of the improvement. Until it has a kind, the improvement does not count in the list.",
    "ismsa/fieldTypes/improvementKind"
) :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    not field(Card, "ismsa/fieldTypes/improvementKind", _).

% An improvement with the default title does not count either. The notification tells why.

notification(Card, "Improvement", "The improvement has no title",
    "Give the improvement a title that tells what it is about. Until it has its own title, the improvement does not count in the list.") :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    not ismsa_namedImprovement(Card).

% A nonconformity needs a due date until it is closed. Without a due date, it is never overdue
% (2026-12-22, review of Suvi).

policyCheckFailure(
    Card,
    "Improvement",
    "'Due date' is a required field",
    "Set the due date of the nonconformity. Without a due date, the nonconformity never becomes overdue.",
    "base/fieldTypes/dueDate"
) :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity"),
    not field(Card, "workflowState", "Closed"),
    not field(Card, "base/fieldTypes/dueDate", _).

% ismsa_overdueNonconformity(Card): the nonconformity is not closed, and its due date has passed.

ismsa_overdueNonconformity(Card) :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity"),
    not field(Card, "workflowState", "Closed"),
    field(Card, "base/fieldTypes/dueDate", DueDate),
    @daysSince(DueDate) > 0.

policyCheckFailure(
    Card,
    "Improvement",
    "Nonconformity open after its due date",
    "The nonconformity is not closed, and its due date has passed. Complete the actions, or agree on a new due date.",
    "base/fieldTypes/dueDate"
) :-
    ismsa_overdueNonconformity(Card).

% A nonconformity is closed only after the review of the effectiveness of its corrective action
% (ISO/IEC 27001 clause 10.2 d).

transitionDenied(Card, "Close", "To close a nonconformity, record the effectiveness review first. Fill in the field 'Effectiveness review'.") :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity"),
    not field(Card, "ismsa/fieldTypes/effectivenessReview", _).

%
% The assessment of the list
%
% ismsa_improvementListAssessment(List, Assessment, Explanation): the list is "notOk" when a
% nonconformity in it is open after its due date, "ok" when it has recorded improvements and none
% of them is overdue, and "open" when it has no recorded improvements yet. An overdue
% nonconformity wins: a list has only one assessment.
%

ismsa_improvementListAssessment(List, "notOk", "A nonconformity in the list is open after its due date") :-
    ismsa_improvementListItem(List, Card),
    ismsa_overdueNonconformity(Card).

ismsa_improvementListAssessment(List, "ok", "The list has improvements, and no nonconformity is open after its due date") :-
    ismsa_recordedImprovement(List, _),
    not ismsa_overdueNonconformity(Card) : ismsa_improvementListItem(List, Card).

ismsa_improvementListAssessment(List, "open", "The list has no improvements with a kind and their own title yet") :-
    ismsa_improvementListWithoutRecord(List),
    not ismsa_overdueNonconformity(Card) : ismsa_improvementListItem(List, Card).

field(List, "base/fieldTypes/assessment", Assessment) :-
    ismsa_improvementListAssessment(List, Assessment, _).

field(List, "base/fieldTypes/assessmentExplanation", Explanation) :-
    ismsa_improvementListAssessment(List, _, Explanation).

% The status block of the activity tells what to do next (ismsa/calculations/activityStatus).

ismsa_evidenceNextAction(List, "Record the nonconformities, the observations, and the improvement ideas in the list. Give each one a kind and its own title.") :-
    ismsa_improvementListAssessment(List, "open", _).

ismsa_evidenceNextAction(List, "Complete the actions of the nonconformities that are open after their due date.") :-
    ismsa_improvementListAssessment(List, "notOk", _).
