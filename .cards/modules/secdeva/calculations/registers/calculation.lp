
% secdeva_register(Register) means that Register is a register in a development project
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/register").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/assetRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/riskRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/securityIssueRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/securityRequirementRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/periodicReviewRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/complianceControlRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/internalControlRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/solutionStructureRegister").
secdeva_register(Register) :- base_projectCardType(Register, "secdeva/cardTypes/technologyAssessmentRegister").


% secdeva_registerMember(Item, Register) means that Item belongs to the register Register

% members of the asset register

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_assets"),
  secdeva_closestProject(Asset, Project),
  ismsa_asset(Asset).

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_assets"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "secdeva/cardTypes/dataStore").

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_assets"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "secdeva/cardTypes/process").

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_assets"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "secdeva/cardTypes/interface").

% members of the solution structure register

secdeva_registerMember(Product, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_solution-structure"),
  secdeva_closestProject(Product, Project),
  base_projectCardType(Product, "secdeva/cardTypes/product").

% members of the own and third-party product groups
%
% These are grouping cards inside the solution structure register. Membership follows
% the origin of the product rather than the position of the card, so a product filed
% under the wrong group still counts towards the right one.

secdeva_registerMember(Product, Group) :-
  secdeva_closestProject(Group, Project),
  field(Group, "base/fieldTypes/identifier", GroupIdentifier),
  secdeva_closestProject(Product, Project),
  secdeva_productGroup(Product, GroupIdentifier).

% members of the risk register

secdeva_registerMember(Risk, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_risks"),
  secdeva_closestProject(Risk, Project),
  base_projectCardType(Risk, "ismsa/cardTypes/risk").

% members of the security requirement register

secdeva_registerMember(Requirement, Register) :-
  ancestor(Requirement, Register),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_security-requirements"),
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement").

secdeva_registerMember(Requirement, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_security-requirements"),
  secdeva_closestProject(Requirement, Project),
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement").

secdeva_registerMember(Requirement, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_security-requirements"),
  secdeva_closestProject(Requirement, Project),
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedSecurityRequirement").

% members of the technology assessments register

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_technology-assessments"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "secdeva/cardTypes/technology").

% members of the security issue register

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_security-issues"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "secdeva/cardTypes/securityIssue").

% members of the decision register

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_decisions"),
  secdeva_closestProject(Asset, Project),
  base_projectCardType(Asset, "base/cardTypes/decision").

% members of the compliance control register
%
% Compliance requirements are installed under this register from framework modules,
% such as the EU CRA module, so membership follows the card type rather than a fixed
% set of identifiers.

secdeva_registerMember(Requirement, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_compliance-controls"),
  secdeva_closestProject(Requirement, Project),
  secdeva_complianceRequirement(Requirement).

% members of the periodic review register

secdeva_registerMember(Asset, Register) :-
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_periodic-reviews"),
  secdeva_closestProject(Asset, Project),
  field(Asset, "base/fieldTypes/identifier", "secdeva_review_periodic").

%
% Assessment
%

% secdeva_registerItem(Item, Register) means that Item is a member of Register that still
% applies. An item in a state of secdeva_registerItemNotCountedState does not count in the
% assessment of the register. Approved, accepted, and other closed records still count.

secdeva_registerItemNotCountedState("Archived").
secdeva_registerItemNotCountedState("Closed as duplicate").
secdeva_registerItemNotCountedState("Closed as not applicable").
secdeva_registerItemNotCountedState("Closed as rejected").
secdeva_registerItemNotCountedState("Not needed").

secdeva_registerItem(Item, Register) :-
  secdeva_registerMember(Item, Register),
  not field(Item, "workflowState", State) : secdeva_registerItemNotCountedState(State).

% secdeva_emptyRegister(Register) means that Register has no items. An empty register
% has the assessment "open". It is not evidence of an activity yet (the link rule in
% secdeva/calculations/evidence), so a new project does not show the activity as
% "In progress" before anything is recorded.

secdeva_emptyRegister(Register) :-
  secdeva_register(Register),
  not secdeva_registerItem(_, Register).

% secdeva_registerItemAssessment(Item, Register, Assessment) means that the assessment of
% Register uses the Assessment field of Item. Only risks have such an assessment here
% (ismsa/calculations/riskStatus, since ismsa 1.17.0). A risk from an earlier version of
% ismsa has no assessment, and the policy checks decide, as for the other items.

secdeva_registerItemAssessment(Item, Register, Assessment) :-
  secdeva_registerItem(Item, Register),
  base_projectCardType(Item, "ismsa/cardTypes/risk"),
  field(Item, "base/fieldTypes/assessment", Assessment).

% secdeva_registerItemNotOk(Item, Register) means that Item needs attention: its
% assessment is "notOk", or it has no assessment here and fails a policy check. An open
% risk fails the checks of the required fields until somebody analyses it. Its assessment
% is "notStarted", so these failures do not count.

secdeva_registerItemNotOk(Item, Register) :-
  secdeva_registerItemAssessment(Item, Register, "notOk").

secdeva_registerItemNotOk(Item, Register) :-
  secdeva_registerItem(Item, Register),
  not secdeva_registerItemAssessment(Item, Register, _),
  base_policyCheckFailure(Item, _, _, _).

% secdeva_registerItemNotReady(Item, Register) means that the work on Item is not done:
% its assessment is "open", "notStarted", or "inProgress". This is not the same as an item
% in an open workflow state (secdeva_phasePageRegisterOpenItems): a treated risk is
% ready, and its workflow state is not closed.
% secdeva_passingAssessment is in secdeva/calculations/securityCheck.

secdeva_registerItemNotReady(Item, Register) :-
  secdeva_registerItemAssessment(Item, Register, Assessment),
  Assessment != "notOk",
  not secdeva_passingAssessment(Assessment).

% secdeva_registerHasFailedItem(Register) means that an item of Register needs attention
% and fails a policy check. The activity pages and the phase pages list these items.

secdeva_registerHasFailedItem(Register) :-
  secdeva_registerItemNotOk(Item, Register),
  base_policyCheckFailure(Item, _, _, _).

% secdeva_registerAssessment(Register, Assessment, Explanation) pairs the assessment of a
% register with the explanation that belongs to it. The bodies are mutually exclusive, so
% that each register gets exactly one assessment.

% Open, because there are no items

secdeva_registerAssessment(Register, "open", "The register has no items that apply yet") :-
  secdeva_emptyRegister(Register).

% Not OK, because an item needs attention. A user can also override the assessment of a
% risk to "notOk" when it fails no policy check.

secdeva_registerAssessment(Register, "notOk", "There are policy check failures in the items of this register. Fix the policy check failures.") :-
  secdeva_register(Register),
  secdeva_registerHasFailedItem(Register).

secdeva_registerAssessment(Register, "notOk", "Some risks in this register need attention.") :-
  secdeva_register(Register),
  secdeva_registerItemNotOk(_, Register),
  not secdeva_registerHasFailedItem(Register).

% In progress, because a risk is not analysed or its treatment is not complete

secdeva_registerAssessment(Register, "inProgress", "Some risks in this register are not analysed, or their treatment is not complete.") :-
  secdeva_register(Register),
  secdeva_registerItemNotReady(_, Register),
  not secdeva_registerItemNotOk(_, Register).

% OK, because no item needs attention or more work

secdeva_registerAssessment(Register, "ok", "No risk in this register needs more work.") :-
  secdeva_register(Register),
  secdeva_registerItemAssessment(_, Register, _),
  not secdeva_registerItemNotOk(_, Register),
  not secdeva_registerItemNotReady(_, Register).

secdeva_registerAssessment(Register, "ok", "The register contains items and there are no policy check failures.") :-
  secdeva_register(Register),
  not secdeva_emptyRegister(Register),
  not secdeva_registerItemAssessment(_, Register, _),
  not secdeva_registerItemNotOk(_, Register).

field(Register, "base/fieldTypes/assessment", Assessment) :-
  secdeva_registerAssessment(Register, Assessment, _).

field(Register, "base/fieldTypes/assessmentExplanation", Explanation) :-
  secdeva_registerAssessment(Register, _, Explanation).
