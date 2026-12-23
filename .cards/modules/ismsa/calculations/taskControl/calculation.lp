policyCheckFailure(Card, "ISMS", "Due date is a required field", "Due date has not been defined for this target. Set this field.") :-
    base_projectCardType(Card, "ismsa/cardTypes/securityTarget"),
    not field(Card, "base/fieldTypes/dueDate", _).

transitionDenied(Card, "Approve target", "Fix policy failures before approving target" ):-
    base_projectCardType(Card, "ismsa/cardTypes/securityTarget"),
    base_policyCheckFailure(Card, _, _, _).

%
% The checklist of the task "Incident communication" (2026-12-22, review of Suvi)
%
% The groups to inform about an incident are checklist items under the task. The tree hides them, so
% the task cannot be closed as done before each item has a result, and a comment when the result
% needs one. The rule is the same as for a review with a checklist in base/calculations/checklist. An
% incident made before version 1.17.0 has tasks and no items, so the rule does not apply to it.
%

ismsa_incidentChecklistTask(Task) :-
    base_checklist(Task),
    base_projectCardType(Task, "base/cardTypes/task"),
    ancestor(Task, Incident),
    base_projectCardType(Incident, "ismsa/cardTypes/incident").

transitionDenied(Task, ("Done"; "Mark as done"),
    @concatenate(
        "Complete the checklist before closing the task: ",
        Open, " open, ", Missing, " comment(s) missing.")
    ) :-
    ismsa_incidentChecklistTask(Task),
    not base_checklistComplete(Task),
    base_checklistItemCount(Task, "open", Open),
    Missing = #count {
        Item : base_checklistItem(Item, Task),
               base_checklistItemCommentMissing(Item)
    }.
