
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

field(Register, "base/fieldTypes/assessment", "open" ):-
  secdeva_emptyRegister(Register).

field(Register, "base/fieldTypes/assessmentExplanation", "The register has no items that apply yet" ):-
  secdeva_emptyRegister(Register).

% secdeva_registerItemNotOk(Item, Register) means that the item needs attention, and
% secdeva_registerItemNotReady(Item, Register) means that work on the item is not done.
%
% A risk has its own assessment (ismsa/calculations/riskStatus), and the register uses it.
% An open risk fails the checks of the required fields until somebody analyses it, so its
% failures do not count here, and its assessment is "notStarted". Other items need
% attention when they fail a policy check. The same applies to risks without an
% assessment, which come from an ismsa version before 1.17.0.

secdeva_assessedRisk(Risk, Assessment) :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  field(Risk, "base/fieldTypes/assessment", Assessment).

secdeva_registerItemNotOk(Item, Register) :-
  secdeva_registerItem(Item, Register),
  secdeva_assessedRisk(Item, "notOk").

secdeva_registerItemNotOk(Item, Register) :-
  secdeva_registerItem(Item, Register),
  not secdeva_assessedRisk(Item, _),
  base_policyCheckFailure(Item, _, _, _).

secdeva_notReadyAssessment("open").
secdeva_notReadyAssessment("notStarted").
secdeva_notReadyAssessment("inProgress").

secdeva_registerItemNotReady(Item, Register) :-
  secdeva_registerItem(Item, Register),
  secdeva_assessedRisk(Item, Assessment),
  secdeva_notReadyAssessment(Assessment).

secdeva_registerNotOk(Register) :- secdeva_registerItemNotOk(_, Register).
secdeva_registerNotReady(Register) :- secdeva_registerItemNotReady(_, Register).

secdeva_registerCheckFailure(Register) :-
  secdeva_registerItemNotOk(Item, Register),
  base_policyCheckFailure(Item, _, _, _).

secdeva_registerHasAssessedRisk(Register) :-
  secdeva_registerItem(Item, Register),
  secdeva_assessedRisk(Item, _).

% secdeva_registerAssessment(Register, Assessment, Explanation) pairs the assessment of a
% register that has items with its explanation. The bodies are mutually exclusive.

% Not OK, because an item needs attention. A user can also override the assessment of a
% risk to "notOk" when it fails no policy check.

secdeva_registerAssessment(Register, "notOk", "There are policy check failures in the items of this register. Fix the policy check failures.") :-
  secdeva_register(Register),
  secdeva_registerCheckFailure(Register).

secdeva_registerAssessment(Register, "notOk", "Some risks in this register need attention.") :-
  secdeva_register(Register),
  secdeva_registerNotOk(Register),
  not secdeva_registerCheckFailure(Register).

% In progress, because a risk is not analysed or its treatment is not complete

secdeva_registerAssessment(Register, "inProgress", "Some risks in this register are not analysed, or their treatment is not complete.") :-
  secdeva_register(Register),
  secdeva_registerNotReady(Register),
  not secdeva_registerNotOk(Register).

% OK, because no item needs attention or more work

secdeva_registerAssessment(Register, "ok", "No risk in this register needs more work.") :-
  secdeva_register(Register),
  secdeva_registerHasAssessedRisk(Register),
  not secdeva_registerNotOk(Register),
  not secdeva_registerNotReady(Register).

secdeva_registerAssessment(Register, "ok", "The register contains items and there are no policy check failures.") :-
  secdeva_register(Register),
  not secdeva_emptyRegister(Register),
  not secdeva_registerHasAssessedRisk(Register),
  not secdeva_registerNotOk(Register).

field(Register, "base/fieldTypes/assessment", Assessment) :-
  secdeva_registerAssessment(Register, Assessment, _).

field(Register, "base/fieldTypes/assessmentExplanation", Explanation) :-
  secdeva_registerAssessment(Register, _, Explanation).
