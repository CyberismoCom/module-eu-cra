transitionDenied(Card, "Complete analysis", "Fix policy failures before completing analysis"):-
    base_projectCardType(Card, "ismsa/cardTypes/incident"),
    base_policyCheckFailure(Card, _, _, _).

% The incident management process records when the organisation became aware of the event
% (Detected at), and when it became aware that the incident is reportable (Reportable at). The
% reporting deadlines run from Reportable at, which is empty when the incident is not reportable.
% Start date and time is optional (2026-12-21, review of Suvi). A closed incident does not need Detected at: it
% cannot be edited without "Reopen", and incidents closed before version 1.17.0 have no value.

policyCheckFailure(Card, "ISMS", "Detected at is a required field",
    "Detected at has not been defined for this card. Set the Detected at field to the time when the organisation first became aware of the event.",
    "ismsa/fieldTypes/incidentDetectedDateTime") :-
    base_projectCardType(Card, "ismsa/cardTypes/incident"),
    not field(Card, "workflowStateCategory", "closed"),
    not field(Card, "ismsa/fieldTypes/incidentDetectedDateTime", _).

policyCheckFailure(Card, "ISMS", "Incident severity is a required field",
    "Incident severity has not been defined for this card. Set the Incident severity field.",
    "ismsa/fieldTypes/incidentSeverity") :-
    base_projectCardType(Card, "ismsa/cardTypes/incident"),
    not field(Card, "ismsa/fieldTypes/incidentSeverity", _).

editingContentDenied(Card, "You can't edit a closed incident" ):-
    base_projectCardType(Card, "ismsa/cardTypes/incident"),
    field(Card, "workflowState", "Closed").