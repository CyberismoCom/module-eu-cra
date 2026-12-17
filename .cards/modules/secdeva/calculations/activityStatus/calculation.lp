%
% Activity status
%
% These rules explain why an activity (an ismsa internal control card) of a security project
% has its assessment. The phase pages and the activity reports use them to show what
% needs attention, without a visit to each evidence card.
%
% Only activities of a security project (secdeva/cardTypes/project2) are covered.
%

% secdeva_activity(Control) means that Control is an activity in a security project

secdeva_activity(Control) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  secdeva_closestProject(Control, Project),
  base_projectCardType(Project, "secdeva/cardTypes/project2").

%
% The status of the evidence
%
% secdeva_activityEvidence(Control, Evidence, Assessment, Explanation): Evidence counts
% for Control, and has the assessment Assessment with the explanation Explanation.
% Assessment and Explanation are "" when the evidence has no assessment.
% Evidence counts when it applies and no later review replaces it
% (secdeva_countedEvidence in secdeva/calculations/evidence).
%
% secdeva_activityEarlierEvidence(Control, Evidence): Evidence is linked to Control, but
% it does not count, for example a superseded review or an archived document. The
% activity page lists it, because the tree does not show it.
%

secdeva_activityEvidence(Control, Evidence, Assessment, Explanation) :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/assessment", Assessment),
  field(Evidence, "base/fieldTypes/assessmentExplanation", Explanation).

secdeva_activityEvidence(Control, Evidence, Assessment, "") :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/assessment", Assessment),
  not field(Evidence, "base/fieldTypes/assessmentExplanation", _).

% Evidence without an assessment, such as a page, has the assessment "".

secdeva_activityEvidence(Control, Evidence, "", "") :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Evidence),
  not field(Evidence, "base/fieldTypes/assessment", _).

secdeva_activityEarlierEvidence(Control, Evidence) :-
  secdeva_activity(Control),
  link(Evidence, Control, "ismsa/linkTypes/evidences"),
  not secdeva_countedEvidence(Control, Evidence).

%
% Register items that fail policy checks
%
% secdeva_activityItemFailure(Control, Register, Item, Title, Message) means that the
% register Register is counted evidence of Control, and that its member Item fails the
% policy check Title with the message Message.
%
% secdeva_activityFailedItem(Control, Register, Item, Failures) means that Item fails
% Failures policy checks.
%
% The reports list at most five failed items of each register, in the order of their
% titles: secdeva_activityListedFailedItem(Control, Register, Item). A link to the
% register gives the number of the others: secdeva_activityMoreFailedItems(Control,
% Register, Count).
%

secdeva_activityItemFailure(Control, Register, Item, Title, Message) :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Register),
  secdeva_register(Register),
  secdeva_registerMember(Item, Register),
  base_policyCheckFailure(Item, _, Title, Message).

secdeva_activityFailedItem(Control, Register, Item, Failures) :-
  secdeva_activityItemFailure(Control, Register, Item, _, _),
  Failures = #count { Title, Message : secdeva_activityItemFailure(Control, Register, Item, Title, Message) }.

secdeva_activityListedFailedItem(Control, Register, Item) :-
  secdeva_activityFailedItem(Control, Register, Item, _),
  field(Item, "title", Title),
  #count { Other :
    secdeva_activityFailedItem(Control, Register, Other, _),
    field(Other, "title", OtherTitle),
    (OtherTitle, Other) < (Title, Item) } < 5.

secdeva_activityMoreFailedItems(Control, Register, Count) :-
  secdeva_activityFailedItem(Control, Register, _, _),
  Count = #count { Item :
    secdeva_activityFailedItem(Control, Register, Item, _),
    not secdeva_activityListedFailedItem(Control, Register, Item) },
  Count > 0.

%
% Planned evidence that is missing
%
% secdeva_activityMissingEvidence(Control, EvidenceIdentifier, Title) means that the
% project has no counted card for the planned evidence EvidenceIdentifier of Control.
% Evidence that does not count, such as an archived document or a superseded review,
% does not fill the plan (secdeva_countedEvidence in secdeva/calculations/evidence).
%

secdeva_activityHasEvidence(Control, EvidenceIdentifier) :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier).

secdeva_activityMissingEvidence(Control, EvidenceIdentifier, Title) :-
  secdeva_activity(Control),
  field(Control, "base/fieldTypes/identifier", ControlIdentifier),
  secdeva_evidence(ControlIdentifier, EvidenceIdentifier, Title),
  not secdeva_activityHasEvidence(Control, EvidenceIdentifier).

%
% Templates for creating planned evidence
%
% secdeva_evidenceTemplate(EvidenceIdentifier, Template, ButtonLabel, PhaseIdentifier)
% means that the evidence EvidenceIdentifier is created from Template under the phase
% PhaseIdentifier, with a button labelled ButtonLabel. Registers are part of the project
% template, so they have no row here.
%

secdeva_evidenceTemplate("secdeva_review_attack-surface", "secdeva/templates/attackSurfaceAnalysis", "Create an attack surface analysis document", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_review_project-role-assignments", "secdeva/templates/roleAssignments", "Create role assignments", "secdeva_phase_foundation").
secdeva_evidenceTemplate("secdeva_document_attack-surface", "secdeva/templates/attackSurfaceSpecification", "Create an attack surface specification", "secdeva_phase_implementation").
secdeva_evidenceTemplate("secdeva_document_security-context", "secdeva/templates/securityContext", "Create a security context document", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_competence", "secdeva/templates/competenceReview", "Create a competence review", "secdeva_phase_foundation").
secdeva_evidenceTemplate("secdeva_review_project-structure", "secdeva/templates/projectStructureReview", "Create a project structure review", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_software-update-management", "secdeva/templates/softwareUpdateManagement", "Create a review of software update management", "secdeva_phase_operations").
secdeva_evidenceTemplate("secdeva_review_3rd-party-technologies", "secdeva/templates/reviewOf3rdPartyTechnologies", "Create a review of third-party technologies", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_vulnerability-management", "secdeva/templates/vulnerabilityManagement", "Create a review of vulnerability management", "secdeva_phase_operations").
secdeva_evidenceTemplate("secdeva_document_development-tools", "secdeva/templates/developmentTools", "Create a document about the development tools", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_risk-management", "secdeva/templates/riskManagementReview", "Create a review of risk management", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_manage-defects", "secdeva/templates/defectManagementReview", "Create a review of security issue management", "secdeva_phase_implementation").
secdeva_evidenceTemplate("secdeva_document_threat-model", "secdeva/templates/threatModel2", "Create a threat model", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_test_penetration", "secdeva/templates/penetrationTest", "Create a penetration test", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_review_protect-environments", "secdeva/templates/environmentProtectionReview", "Create a review of protecting environments", "secdeva_phase_operations").
secdeva_evidenceTemplate("secdeva_review_integrity-protection-of-release", "secdeva/templates/releaseIntegrityProtectionReview", "Create a review of release integrity protection", "secdeva_phase_releases").
secdeva_evidenceTemplate("secdeva_review_manual-code-review", "secdeva/templates/reviewOfManualCodeReview", "Create a review of manual code review practices", "secdeva_phase_implementation").
secdeva_evidenceTemplate("secdeva_review_privacy-by-design", "secdeva/templates/privacyByDesignReview", "Create a privacy by design review", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_product-documentation", "secdeva/templates/productDocumentationReview", "Create a product documentation review", "secdeva_phase_implementation").
secdeva_evidenceTemplate("secdeva_review_security-design", "secdeva/templates/securityDesignReview", "Create a security design review", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_test_known-vulnerability", "secdeva/templates/knownVulnerabilityScan", "Create a review of known vulnerability scanning", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_review_process-scoping", "secdeva/templates/scopingReview", "Create a review of the choice of activities", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_test_error-handling", "secdeva/templates/errorHandlingTest", "Create a review of error handling testing", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_test_basic-input-validation", "secdeva/templates/basicInputValidationTest", "Create a review of basic input validation testing", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_review_risk-mitigation-testing", "secdeva/templates/riskMitigationTestingReview", "Create a review of risk mitigation testing", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_review_security-requirement-testing", "secdeva/templates/securityRequirementTestingReview", "Create a review of security requirement testing", "secdeva_phase_verification").
secdeva_evidenceTemplate("secdeva_document_use-of-cryptography", "secdeva/templates/useOfCryptography", "Create a document about the use of cryptography", "secdeva_phase_design").
secdeva_evidenceTemplate("secdeva_review_static-code-analysis", "secdeva/templates/reviewOfStaticCodeAnalysis", "Create a review of static code analysis", "secdeva_phase_implementation").
secdeva_evidenceTemplate("secdeva_review_requirement-management", "secdeva/templates/requirementManagementReview", "Create a review of security requirement management", "secdeva_phase_design").

% secdeva_activityCreate(Control, EvidenceIdentifier, Template, ButtonLabel, Phase) means
% that a button labelled ButtonLabel creates the planned evidence EvidenceIdentifier of
% Control from Template, under the phase card Phase of the same project.

secdeva_activityCreate(Control, EvidenceIdentifier, Template, ButtonLabel, Phase) :-
  secdeva_activity(Control),
  field(Control, "base/fieldTypes/identifier", ControlIdentifier),
  secdeva_evidence(ControlIdentifier, EvidenceIdentifier, _),
  secdeva_evidenceTemplate(EvidenceIdentifier, Template, ButtonLabel, PhaseIdentifier),
  secdeva_closestProject(Control, Project),
  secdeva_closestProject(Phase, Project),
  field(Phase, "base/fieldTypes/identifier", PhaseIdentifier).

%
% The next action for evidence
%
% secdeva_evidenceNextAction(Evidence, Text) tells the user what to do next with a
% piece of evidence that is not OK yet. The activity page and the phase pages show it
% below the explanation of the assessment. A register with failed items has no next
% action: its explanation says what to do, and the reports list the items.
%

secdeva_evidenceNextAction(Review, "Do the review, and then mark it as passed or failed.") :-
  base_projectCardType(Review, "base/cardTypes/review"),
  field(Review, "workflowState", "Draft").

secdeva_evidenceNextAction(Review, "Fix what the review found, and then create a new review.") :-
  base_projectCardType(Review, "base/cardTypes/review"),
  field(Review, "workflowState", "Failed").

secdeva_evidenceNextAction(Review, "Open the review and fix its policy check failures.") :-
  base_projectCardType(Review, "base/cardTypes/review"),
  field(Review, "workflowState", "Passed"),
  base_policyCheckFailure(Review, _, _, _).

secdeva_evidenceNextAction(Document, "Write the document, and then approve it.") :-
  base_projectCardType(Document, "base/cardTypes/controlledDocument"),
  field(Document, "workflowState", "Draft").

secdeva_evidenceNextAction(Document, "Model the threats, and then approve the threat model.") :-
  base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
  field(Document, "workflowState", "Draft").

secdeva_evidenceNextAction(Document, "Open the document and fix its policy check failures.") :-
  base_projectCardType(Document, "base/cardTypes/controlledDocument"),
  field(Document, "workflowState", "Approved"),
  base_policyCheckFailure(Document, _, _, _).

secdeva_evidenceNextAction(Document, "Open the threat model and fix its policy check failures.") :-
  base_projectCardType(Document, "secdeva/cardTypes/threatModel"),
  field(Document, "workflowState", "Approved"),
  base_policyCheckFailure(Document, _, _, _).

secdeva_evidenceNextAction(Register, "Add items to the list.") :-
  secdeva_register(Register),
  not secdeva_registerMember(_, Register).

%
% Tones for the content styles
%
% secdeva_assessmentTone(Assessment, Tone) maps an assessment value to the role that
% the reports use to show it.
%

secdeva_assessmentTone("notOk", "danger").
secdeva_assessmentTone("inProgress", "warning").
secdeva_assessmentTone("notStarted", "neutral").
secdeva_assessmentTone("open", "neutral").
secdeva_assessmentTone("ok", "success").
secdeva_assessmentTone("notApplicable", "neutral").

% secdeva_assessmentOrder(Assessment, Order) gives the order in which the reports
% list assessment values: the ones that need attention come first.

secdeva_assessmentOrder("notOk", 1).
secdeva_assessmentOrder("inProgress", 2).
secdeva_assessmentOrder("notStarted", 3).
secdeva_assessmentOrder("open", 4).
secdeva_assessmentOrder("ok", 5).
secdeva_assessmentOrder("notApplicable", 6).

%
% The tree
%
% The phase pages are the way to the activities, so the tree does not show the
% phase registers, nor the activities in them. In a new project, each phase
% register is under its phase, with the title "Activities". When a user opens
% an activity, the tree then keeps its phase selected. In a project that was
% created from an earlier version of the template, the phase registers are
% under the Activities register. The Activities register stays:
% users decide on it which activities are needed. A phase register that contains a
% subproject stays, so that the tree shows the subproject.
%
% The tree also does not show the evidence of the activities: reviews and
% documents of the same project, with their child cards. Dated reviews would
% otherwise fill the tree. The activity pages and the phase pages link to the
% evidence, and search finds it. These stay in the tree, because users work in
% them: registers, threat models, and evidence with child cards other than
% review tasks and checklist items, such as the development tools document.
%
% The progress of the phases does not change, because it is calculated from
% the activities in the phase registers, whether the tree shows them or not.
%

secdeva_phaseRegisterHasSubproject(PhaseRegister) :-
  secdeva_closestProject(Subproject, Subproject),
  ancestor(Subproject, PhaseRegister).

hiddenInTreeView(PhaseRegister) :-
  base_projectCardType(ControlRegister, "secdeva/cardTypes/internalControlRegister"),
  parent(PhaseRegister, ControlRegister),
  field(PhaseRegister, "base/fieldTypes/identifier", Identifier),
  secdeva_copyProgressMetric(Identifier, _),
  secdeva_closestProject(PhaseRegister, Project),
  base_projectCardType(Project, "secdeva/cardTypes/project2"),
  not secdeva_phaseRegisterHasSubproject(PhaseRegister).

hiddenInTreeView(PhaseRegister) :-
  parent(PhaseRegister, Phase),
  field(PhaseRegister, "base/fieldTypes/identifier", Identifier),
  field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
  secdeva_copyProgressMetric(Identifier, PhaseIdentifier),
  secdeva_closestProject(PhaseRegister, Project),
  base_projectCardType(Project, "secdeva/cardTypes/project2"),
  not secdeva_phaseRegisterHasSubproject(PhaseRegister).

secdeva_evidenceHasWork(Evidence) :-
  parent(Child, Evidence),
  not base_projectCardType(Child, "base/cardTypes/reviewTask"),
  not base_projectCardType(Child, "base/cardTypes/checklistItem").

hiddenInTreeView(Evidence) :-
  secdeva_activity(Control),
  link(Evidence, Control, "ismsa/linkTypes/evidences"),
  secdeva_closestProject(Control, Project),
  secdeva_closestProject(Evidence, Project),
  not secdeva_register(Evidence),
  not base_projectCardType(Evidence, "secdeva/cardTypes/threatModel"),
  not secdeva_evidenceHasWork(Evidence).
