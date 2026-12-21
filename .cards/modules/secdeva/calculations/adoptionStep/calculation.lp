
% TODO: this rule supports legacy content
hiddenInTreeView(Card) :-
    card(Card),
    secdeva_closestProject(Card, Project),
    base_greaterAdoptionStep(Card, Project),
    base_projectCardType(Project, "secdeva/cardTypes/project").

policyCheckFailure(
    Project,
    "Secure development",
    "Adoption step justification missing",
    "The target adoption step has been set to None, which indicates that secure development is not applicable. Enter a justification in the Adoption step justification field.") :-
        base_projectCardType(Project, "secdeva/cardTypes/project"),
        not field(Project, "base/fieldTypes/adoptionStep", _),
        not field(Project, "secdeva/fieldTypes/adoptionStepJustification", _).

% A development project (project2) needs an adoption step. Without one, the
% project has no activities that have a step. During the set-up, step 4 of
% the checklist asks for it.

policyCheckFailure(
    Project,
    "Secure development",
    "Target adoption step is a required field",
    "The project has no target adoption step. Set the target adoption step. Step 1 has the essential activities.",
    "base/fieldTypes/adoptionStep") :-
        base_projectCardType(Project, "secdeva/cardTypes/project2"),
        not field(Project, "workflowStateCategory", "initial"),
        not field(Project, "base/fieldTypes/adoptionStep", _).
