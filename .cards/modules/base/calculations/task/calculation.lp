% Shared predicates: base_task/1 and base_recurringTask/1. Each one has a
% predicate card in the base documentation, under "For module authors" >
% "Shared predicates".

base_task(Task) :-
    base_projectCardType(Task, "base/cardTypes/task").

base_task(Task) :- base_recurringTask(Task).

base_recurringTask(Task) :-
    base_projectCardType(Task, "base/cardTypes/monthlyTask").

base_recurringTask(Task) :-
    base_projectCardType(Task, "base/cardTypes/quarterlyTask").

base_recurringTask(Task) :-
    base_projectCardType(Task, "base/cardTypes/annualTask").

% closedNotApplicable/1 is a predicate of Cyberismo: the card or external item
% is closed, but its work was not done. Base derives it for its cards in the
% state "Closed as not applicable". Connectors generate it for external items.
closedNotApplicable(Card) :-
    card(Card),
    field(Card, "workflowState", "Closed as not applicable").

transitionDenied(
    Task,
    "Review as not applicable",
    "To close this task as not applicable, you must first provide a justification. Fill in the justification field. Click 'Show more' to find this field."
    ) :-
        base_task(Task),
        not field(Task, "base/fieldTypes/justification", _).

policyCheckFailure(
    Task,
    "Task",
    "Date of latest review missing",
    "The Last reviewed field is mandatory for closed recurring review tasks. Set this field"
    ) :-
        base_recurringTask(Task),
        not field(Task, "base/fieldTypes/lastReviewed", _),
        field(Task, "workflowStateCategory", "closed").

policyCheckFailure(
    Task,
    "Task",
    "Review expired",
    @concatenate(
        "The review of this task has expired ",
        @daysSince(LastReviewed) - ReviewPeriod,
        " day(s) ago. Set the Last reviewed date.")
    ) :-
        base_task(Task),
        field(Task, "base/fieldTypes/lastReviewed", LastReviewed),
        field(Task, "base/fieldTypes/reviewPeriod", ReviewPeriod),
        field(Task, "workflowStateCategory", "closed"),
        @daysSince(LastReviewed) > ReviewPeriod.

policyCheckFailure(
    Task,
    "Task",
    "Due date passed",
    @concatenate(
        "The due date of this task has passed ",
        @daysSince(DueDate),
        " day(s) ago. Complete and close the task.")
    ) :-
        base_task(Task),
        field(Task, "base/fieldTypes/dueDate", DueDate),
        not field(Task, "workflowStateCategory", "closed"),
        DueDate < @today().
