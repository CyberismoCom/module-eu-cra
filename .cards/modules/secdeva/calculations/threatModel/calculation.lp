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

% Threat model is similar to a controlled document, but it is a separate card type,
% so we need to include similar rules for it as there are for controlled documents in the base module:

transitionDenied(Document, "Approve", "Fix policy failures before approving") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    policyCheckFailure(Document, _, _, _).

transitionDenied(Document, "Approve", "Fix policy failures in at least one of the review subtask(s) before approving" ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    policyCheckFailure(ReviewTask, _, _, _) :
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    parent(ReviewTask, Document).

transitionDenied(Document, "Approve", "Fill in the owner field before approving") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "base/fieldTypes/owner", _).

transitionDenied(Document, "Approve", "Fill in the approver field before approving") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "base/fieldTypes/approver", _).

transitionDenied(Document, "Approve", "Fill in the information classification field before approving") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "base/fieldTypes/informationClassification", _).

onTransitionSetField(Document, "Approve", Document, "base/fieldTypes/approvalDate", @today) :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel").

transitionDenied(Document, "Approve", "Complete the review task(s) before approving") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    not field(ReviewTask, "workflowState", "Closed as done").

policyCheckFailure(Document, "Document control", "Failing policy checks in all review tasks", "Fix policy failures in at least one of the review subtask(s)" ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    field(Document, "workflowState", "Approved"),
    policyCheckFailure(ReviewTask, _, _, _) :
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    parent(ReviewTask, Document).

editingContentDenied(Document, "You cannot edit approved threat models" ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    field(Document, "workflowState", "Approved").

editingContentDenied(Document, "You cannot edit archived threat models" ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    field(Document, "workflowState", "Archived").

policyCheckFailure(Document, "Threat model control", "Owner is a required field", "Fill in the owner field." ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "base/fieldTypes/owner", _).

policyCheckFailure(Document, "Threat model control", "Approver is a required field", "Fill in the approver field." ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "base/fieldTypes/approver", _).

policyCheckFailure(Document, "Threat model control", "Approval date is a mandatory field", "Fill in the approval date field." ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "base/fieldTypes/approvalDate", _).

policyCheckFailure(Document, "Threat model control", "The review subtasks of approved documents must be closed", "Complete review task(s)" ):-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    field(Document, "workflowState", "Approved"),
    not field(ReviewTask, "workflowState", "Closed as done").

policyCheckFailure(Document, "Threat model control", "Reviewer cannot be the same as document owner", "The owner of a review task is also the owner of this threat model. Change the owner of the review task.") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    field(Document, "base/fieldTypes/owner", DocumentOwner),
    field(ReviewTask, "base/fieldTypes/owner", Reviewer),
    DocumentOwner = Reviewer.

policyCheckFailure(ReviewTask, "Threat model control", "Reviewer cannot be the same as threat model owner", "The owner of a review task is also the owner of this threat model. Change the owner of the review task.") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    field(Document, "base/fieldTypes/owner", DocumentOwner),
    field(ReviewTask, "base/fieldTypes/owner", Reviewer),
    DocumentOwner = Reviewer.

policyCheckFailure(Document, "Document control", "Review has expired", "Complete a new review of this document.") :-
    base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
    field(Document, "workflowState", "Approved"),
    field(Document, "base/fieldTypes/reviewPeriod", ReviewPeriod),
    @daysSince(LastReviewed) > ReviewPeriod :
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    field(ReviewTask, "workflowState", "Closed as done"),
    field(ReviewTask, "base/fieldTypes/lastReviewed", LastReviewed).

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
% control "Manage threat models" "notOk". The failures still show on the threat
% model. The "notOk" rules above leave archived threat models out.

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