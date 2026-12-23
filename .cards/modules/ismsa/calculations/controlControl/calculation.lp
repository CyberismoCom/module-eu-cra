transitionDenied(Card, "Not applicable", "Fill justification for not applying the control" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlJustification", _).

transitionDenied(Card, "Not applicable", "Set Status field to N/A" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlStatus","notApplicable").

transitionDenied(Card, "Complete plan", "Fix policy failures before completing plan" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    base_policyCheckFailure(Card, _, _, _).

editingContentDenied(Card, "You can't edit closed controls" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    field(Card, "workflowState", "Closed as not applicable").

transitionDenied(Card, "Not applicable", "Fill justification for not applying the control" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlJustification", _).

transitionDenied(Card, "Ready for verification", "Set Status field to Implemented" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlStatus","implemented").

transitionDenied(Card, "Ready for verification", "Fill in Justification field" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlJustification",_).

transitionDenied(Card, "Ready for verification", "Fill in 'Implementation summary' field" ):-
    base_projectCardType(Card, "ismsa/cardTypes/control"),
    not field(Card, "ismsa/fieldTypes/controlSummary",_).

% ismsa_overdueControl(Control): the target date of the control has passed, and the control is not
% implemented yet. A control that waits for its verification is implemented: its state "To be
% verified" is in the category "closed" (2026-12-22, review of Suvi). A control with the Status
% "Implemented" or "N/A" is not overdue in any state, because the user sets the Status before the
% transition.

ismsa_overdueControl(Control) :-
    base_projectCardType(Control, "ismsa/cardTypes/control"),
    not field(Control, "workflowStateCategory", "closed"),
    not field(Control, "ismsa/fieldTypes/controlStatus", "implemented"),
    not field(Control, "ismsa/fieldTypes/controlStatus", "notApplicable"),
    field(Control, "base/fieldTypes/dueDate", TargetDate),
    @daysSince(TargetDate) > 0.

policyCheckFailure(Control, "ISMS", "The target date has passed",
    "The control is not implemented, and its target date has passed. Implement the control, or agree on a new target date.",
    "base/fieldTypes/dueDate") :-
    ismsa_overdueControl(Control).
