% Threat model components are assets that may be affected by security issues

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/process").

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/dataStore").

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/person").

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/trustBoundary").

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/external").

secdeva_threatModelComponent(Card) :-
    base_projectCardType(Card, "secdeva/cardTypes/interface").

link(Asset, SecurityIssue, "ismsa/linkTypes/presentsRisk") :-
    parent(SecurityIssue, Asset),
    base_projectCardType(SecurityIssue, "secdeva/cardTypes/securityIssue"),
    secdeva_threatModelComponent(Asset).

% secdeva_threatModelAsset(ThreatModel, Asset): Asset is an element of the
% threat model ThreatModel. A project can have more than one threat model, so
% the threat model page uses this predicate and not the whole asset register.

secdeva_threatModelAsset(ThreatModel, Asset) :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    secdeva_threatModelComponent(Asset),
    secdeva_modelOf(Asset, ThreatModel).

% secdeva_threatModelRisk(ThreatModel, Risk): Risk affects an element of the
% threat model ThreatModel, the threat model itself, or the project of the
% threat model. A risk of the project affects all threat models of the project.

secdeva_threatModelRisk(ThreatModel, Risk) :-
    secdeva_threatModelAsset(ThreatModel, Asset),
    link(Asset, Risk, "ismsa/linkTypes/presentsRisk"),
    base_projectCardType(Risk, "ismsa/cardTypes/risk").

secdeva_threatModelRisk(ThreatModel, Risk) :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    link(ThreatModel, Risk, "ismsa/linkTypes/presentsRisk"),
    base_projectCardType(Risk, "ismsa/cardTypes/risk").

secdeva_threatModelRisk(ThreatModel, Risk) :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    secdeva_closestProject(ThreatModel, Project),
    link(Project, Risk, "ismsa/linkTypes/presentsRisk"),
    base_projectCardType(Risk, "ismsa/cardTypes/risk").

% Each threat model of a project should name its scope in the title, so that
% users can tell the threat models apart. An archived threat model does not
% count, because a new version of a threat model often keeps the old title.

notification(
    ThreatModel,
    "Threat model control",
    "Another threat model has the same title",
    "This project has more than one threat model with this title. Change the title so that it names the scope of this threat model."
    ) :-
        base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
        base_projectCardType(Other, "secdeva/cardTypes/threatModel"),
        ThreatModel != Other,
        not field(ThreatModel, "workflowState", "Archived"),
        not field(Other, "workflowState", "Archived"),
        field(ThreatModel, "title", Title),
        field(Other, "title", Title),
        secdeva_closestProject(ThreatModel, Project),
        secdeva_closestProject(Other, Project).

% Defining ismsa_asset for threat model components makes them work correctly in assets-risks-controls diagrams

ismsa_asset(Card, "Process") :-
    base_projectCardType(Card, "secdeva/cardTypes/process").

ismsa_asset(Card, "Data store") :-
    base_projectCardType(Card, "secdeva/cardTypes/dataStore").

ismsa_asset(Card, "Person") :-
    base_projectCardType(Card, "secdeva/cardTypes/person").

ismsa_asset(Card, "Trust boundary") :-
    base_projectCardType(Card, "secdeva/cardTypes/trustBoundary").

ismsa_asset(Card, "External entity") :-
    base_projectCardType(Card, "secdeva/cardTypes/external").

ismsa_asset(Card, "Interface") :-
    base_projectCardType(Card, "secdeva/cardTypes/interface").

% Disable ISMS essentials asset control for threat model elements

ismsa_disableAssetControl(Card) :- secdeva_threatModelComponent(Card).

% Base applies its document control rules to threat models: approval,
% review tasks, field locks, and the related policy checks.
base_controlledDocumentCardType("secdeva/cardTypes/threatModel").

% Individual attack vector cards are not shown in the navigation

hiddenInTreeView(AttackVector) :-
    field(AttackVector, "base/fieldTypes/identifier", "secdeva_attack-vector").


%
% Threat model assessment
%

% Helper: true when a threat model has an open review task with policy check failures
ismsa_reviewTaskPolicyFailure(ThreatModel) :-
    parent(ReviewTask, ThreatModel),
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    base_policyCheckFailure(ReviewTask, _, _, _).

% Assessment: "open" when the threat model is in initial state or not yet approved without policy failures

field(ThreatModel, "base/fieldTypes/assessment", "open") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowStateCategory", "initial").

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "The threat model has not yet been submitted for approval") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowStateCategory", "initial").

field(ThreatModel, "base/fieldTypes/assessment", "open") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Approved"),
    not field(ThreatModel, "workflowState", "Archived"),
    not base_policyCheckFailure(ThreatModel, _, _, _),
    not ismsa_reviewTaskPolicyFailure(ThreatModel).

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "The threat model is being prepared or reviewed") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Approved"),
    not field(ThreatModel, "workflowState", "Archived"),
    not base_policyCheckFailure(ThreatModel, _, _, _),
    not ismsa_reviewTaskPolicyFailure(ThreatModel).

% Assessment: "notOk" when the document has policy check failures

field(ThreatModel, "base/fieldTypes/assessment", "notOk") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Archived"),
    base_policyCheckFailure(ThreatModel, _, _, _).

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "The threat model has policy check failures") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Archived"),
    base_policyCheckFailure(ThreatModel, _, _, _).

field(ThreatModel, "base/fieldTypes/assessment", "notOk") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Approved"),
    not field(ThreatModel, "workflowState", "Archived"),
    not base_policyCheckFailure(ThreatModel, _, _, _),
    ismsa_reviewTaskPolicyFailure(ThreatModel).

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "One or more review tasks have policy check failures") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    not field(ThreatModel, "workflowStateCategory", "initial"),
    not field(ThreatModel, "workflowState", "Approved"),
    not field(ThreatModel, "workflowState", "Archived"),
    not base_policyCheckFailure(ThreatModel, _, _, _),
    ismsa_reviewTaskPolicyFailure(ThreatModel).

% Assessment: "notApplicable" when the threat model is archived, like an archived
% controlled document in ismsa/calculations/documentAssessment. Without this rule
% an archived threat model has no assessment at all. An archived threat model is
% "notApplicable" also when it fails policy checks, so that it does not make the
% control "Manage threat models" "notOk". The document control of base does not
% check archived documents, but other policy checks can still fail. The "notOk"
% rules above leave archived threat models out.

field(ThreatModel, "base/fieldTypes/assessment", "notApplicable") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowState", "Archived").

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "The threat model has been archived") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowState", "Archived").

% Assessment: "ok" when the document is approved and has no policy check failures

field(ThreatModel, "base/fieldTypes/assessment", "ok") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowState", "Approved"),
    not base_policyCheckFailure(ThreatModel, _, _, _).

field(ThreatModel, "base/fieldTypes/assessmentExplanation", "The threat model is approved and has no policy check failures") :-
    base_projectCardType(ThreatModel, "secdeva/cardTypes/threatModel"),
    field(ThreatModel, "workflowState", "Approved"),
    not base_policyCheckFailure(ThreatModel, _, _, _).