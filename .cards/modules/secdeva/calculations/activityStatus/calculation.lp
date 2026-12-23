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
% secdeva_activityPendingEvidence(Control, Register): the project has the planned register
% Register of Control, but the register is not evidence yet, because it is empty
% (secdeva_emptyRegister in secdeva/calculations/registers). The status block shows it with
% its next action, and it is not missing.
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

secdeva_activityPendingEvidence(Control, Register) :-
  secdeva_activity(Control),
  secdeva_closestProject(Control, Project),
  field(Control, "base/fieldTypes/identifier", ControlIdentifier),
  secdeva_evidence(ControlIdentifier, EvidenceIdentifier, _),
  field(Register, "base/fieldTypes/identifier", EvidenceIdentifier),
  secdeva_emptyRegister(Register),
  secdeva_closestProject(Register, Project).

secdeva_activityEvidence(Control, Register, Assessment, Explanation) :-
  secdeva_activityPendingEvidence(Control, Register),
  field(Register, "base/fieldTypes/assessment", Assessment),
  field(Register, "base/fieldTypes/assessmentExplanation", Explanation).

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
% policy check Title with the message Message. The failures of a risk count only when the
% assessment of the risk is "notOk" (secdeva_registerItemNotOk in
% secdeva/calculations/registers), so an open risk is not a failed item.
%
% secdeva_activityFailedItem(Control, Register, Item, Failures) means that Item fails
% Failures policy checks.
%
% The reports list the failed items of each register in the order of their titles. The
% report templates show the first five and a link to the register with the number of
% the others. A rule that limits or orders the items here would ground a rule for each
% pair of failed items.
%

secdeva_activityItemFailure(Control, Register, Item, Title, Message) :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Register),
  secdeva_register(Register),
  secdeva_registerItemNotOk(Item, Register),
  base_policyCheckFailure(Item, _, Title, Message).

secdeva_activityFailedItem(Control, Register, Item, Failures) :-
  secdeva_activityItemFailure(Control, Register, Item, _, _),
  Failures = #count { Title, Message : secdeva_activityItemFailure(Control, Register, Item, Title, Message) }.

%
% Planned evidence that is missing
%
% secdeva_activityMissingEvidence(Control, EvidenceIdentifier, Title) means that the
% project has no counted card for the planned evidence EvidenceIdentifier of Control.
% Evidence that does not count, such as an archived document or a superseded review,
% does not fill the plan (secdeva_countedEvidence in secdeva/calculations/evidence).
% An empty register is not missing (secdeva_activityPendingEvidence).
%

secdeva_activityHasEvidence(Control, EvidenceIdentifier) :-
  secdeva_activity(Control),
  secdeva_countedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier).

secdeva_activityHasEvidence(Control, EvidenceIdentifier) :-
  secdeva_activityPendingEvidence(Control, Register),
  field(Register, "base/fieldTypes/identifier", EvidenceIdentifier).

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
  secdeva_emptyRegister(Register).

% A risk register without failed items can still need work (secdeva/calculations/registers).

secdeva_evidenceNextAction(Register, "Analyse the open risks, and complete the treatment of the analysed risks.") :-
  secdeva_registerAssessment(Register, "inProgress", _).

secdeva_evidenceNextAction(Register, "Open the list, and do the work on the risks that need attention.") :-
  secdeva_registerAssessment(Register, "notOk", _),
  not secdeva_registerHasFailedItem(Register).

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
% The tree shows the current documents, the lists, and the active work of the
% activities. It does not show the closed evidence of an activity of the same
% project, with its child cards, so that dated reviews do not fill the tree
% (decision E20-D14). The activity pages and the phase pages link to the closed
% evidence, and search finds it.
%
% secdeva_closedEvidence(Control, Evidence): Evidence is linked to Control, and
% its work is done:
% - a review that passed (base/workflows/review: "Passed"),
% - a review that a later review of the same activity replaces
%   (ismsa_supersededReview), for example an earlier review that failed,
% - an archived document, threat model, or role assignment ("Archived" in
%   base/workflows/controlledDocument and base/workflows/roleAssignment).
% A draft review, a review that failed and is not replaced, and a draft or
% approved document stay in the tree. Lists and pages have no closed state, so
% they stay too. Evidence is hidden only when it is closed for each activity that
% it is evidence of (secdeva_openEvidence). For example, a review that a later
% review replaces for one activity stays when it still counts for another
% activity.
%
% Closed evidence with open work under it, at any level, stays in the tree, for
% example a passed review with an open task under a review task
% (secdeva_evidenceHasWork). Open work is a card that is not in a closed state
% and that has a closed state in its workflow. These are not work:
% - closed cards, for example a task that is done,
% - cards with no closed state, for example the pages and lists of secdeva,
% - the items of the evidence (secdeva_evidenceItemWorkflow): review tasks,
%   checklist items, use cases, development tools, the elements of a threat
%   model, role assignments, and the cards with base/workflows/page, for
%   example base pages and the configuration items of secdevb. An extension
%   module can add the workflows of its own items as facts.
% So an archived threat model or document hides with its items, and a passed
% review of role assignments hides with its role assignments (decision E18-D18).
%
% Closed evidence that needs attention also stays in the tree:
% secdeva_closedEvidenceNeedsAttention(Evidence) means that Evidence still counts
% for the activity and fails a policy check, for example a passed review with no
% owner. Its assessment is then "notOk". The failures of a replaced review or an
% archived document need no attention, because these do not count.
%
% The counts and the progress figures do not change. In a security project,
% the rules that count cards and read "not hiddenInTreeView" count tasks,
% security targets, registers, risks, requirements, and controls, not evidence.
% These rules read hiddenInTreeView of the counted card only. The logic does not
% hide the cards under hidden evidence, only the tree does. Only
% base/reports/usageMetrics, which counts the cards that the tree shows, gives a
% larger number.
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

secdeva_evidenceItemWorkflow("base/workflows/reviewTask").
secdeva_evidenceItemWorkflow("base/workflows/checklistItem").
secdeva_evidenceItemWorkflow("secdeva/workflows/entity").
secdeva_evidenceItemWorkflow("base/workflows/roleAssignment").
secdeva_evidenceItemWorkflow("base/workflows/page").

secdeva_workflowWithClosedState(Workflow) :-
  workflowState(Workflow, _, "closed").

secdeva_evidenceHasWork(Evidence) :-
  secdeva_closedEvidence(_, Evidence),
  ancestor(Card, Evidence),
  base_projectCardType(Card, CardType),
  field(CardType, "workflow", Workflow),
  secdeva_workflowWithClosedState(Workflow),
  not secdeva_evidenceItemWorkflow(Workflow),
  not field(Card, "workflowStateCategory", "closed").

secdeva_closedEvidence(Control, Review) :-
  secdeva_activity(Control),
  link(Review, Control, "ismsa/linkTypes/evidences"),
  base_projectCardType(Review, "base/cardTypes/review"),
  field(Review, "workflowState", "Passed").

secdeva_closedEvidence(Control, Review) :-
  secdeva_activity(Control),
  ismsa_supersededReview(Control, Review).

secdeva_closedEvidence(Control, Document) :-
  secdeva_activity(Control),
  link(Document, Control, "ismsa/linkTypes/evidences"),
  field(Document, "workflowState", "Archived").

secdeva_closedEvidenceNeedsAttention(Evidence) :-
  secdeva_closedEvidence(Control, Evidence),
  secdeva_countedEvidence(Control, Evidence),
  base_policyCheckFailure(Evidence, _, _, _).

secdeva_openEvidence(Evidence) :-
  secdeva_activity(Control),
  link(Evidence, Control, "ismsa/linkTypes/evidences"),
  not secdeva_closedEvidence(Control, Evidence).

hiddenInTreeView(Evidence) :-
  secdeva_closedEvidence(Control, Evidence),
  secdeva_closestProject(Control, Project),
  secdeva_closestProject(Evidence, Project),
  not secdeva_openEvidence(Evidence),
  not secdeva_evidenceHasWork(Evidence),
  not secdeva_closedEvidenceNeedsAttention(Evidence).
