%
% Activity status
%
% These rules explain why an activity (ismsa/cardTypes/internalControl) of a governance
% programme has its assessment. The status block of the activity page
% (ismsa/reports/activityStatus) uses them to show what needs attention, without a visit
% to each evidence card. The rules follow secdeva/calculations/activityStatus.
%
% Only activities in a governance programme (ismsa_closestHome) are covered.
%

% ismsa_activity(Control) means that Control is an activity in a governance programme

ismsa_activity(Control) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    ismsa_closestHome(Control, _).

%
% The status of the evidence
%
% ismsa_activityEvidence(Control, Evidence, Assessment, Explanation): Evidence counts for
% Control (ismsa_internalControlCountedEvidence in ismsa/calculations/internalControl), and
% has the assessment Assessment with the explanation Explanation. Assessment and
% Explanation are "" when the evidence has none. An Improvements list that is not evidence yet is
% shown too (ismsa_activityPendingEvidence below).
%
% ismsa_activityEarlierEvidence(Control, Evidence): Evidence is linked to Control, but it
% does not count, for example a superseded review or an archived document.
%

ismsa_activityEvidence(Control, Evidence, Assessment, Explanation) :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Evidence),
    field(Evidence, "base/fieldTypes/assessment", Assessment),
    field(Evidence, "base/fieldTypes/assessmentExplanation", Explanation).

ismsa_activityEvidence(Control, Evidence, Assessment, "") :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Evidence),
    field(Evidence, "base/fieldTypes/assessment", Assessment),
    not field(Evidence, "base/fieldTypes/assessmentExplanation", _).

ismsa_activityEvidence(Control, Evidence, "", "") :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Evidence),
    not field(Evidence, "base/fieldTypes/assessment", _).

% ismsa_activityPendingEvidence(Control, List): the programme has the planned Improvements list of
% Control, but the list is not evidence yet, because it has no improvement with a kind and its own title
% (ismsa_improvementListWithoutRecord in ismsa/calculations/improvement). The status block shows
% the list with its next action, and the activity offers no button for a second list.

ismsa_activityPendingEvidence(Control, List) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    field(List, "base/fieldTypes/identifier", EvidenceIdentifier),
    ismsa_improvementListWithoutRecord(List),
    ismsa_closestHome(List, Home).

ismsa_activityEvidence(Control, List, Assessment, Explanation) :-
    ismsa_activityPendingEvidence(Control, List),
    field(List, "base/fieldTypes/assessment", Assessment),
    field(List, "base/fieldTypes/assessmentExplanation", Explanation).

ismsa_activityEarlierEvidence(Control, Evidence) :-
    ismsa_activity(Control),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    not ismsa_internalControlCountedEvidence(Control, Evidence).

%
% Planned evidence that is missing
%
% ismsa_activityMissingEvidence(Control, EvidenceIdentifier, Title) means that the
% programme has no counted card for the planned evidence EvidenceIdentifier of Control
% (ismsa_plannedEvidenceInHome in ismsa/calculations/centralControls). Evidence that does not
% count does not fill the plan. An Improvements list that is not evidence yet is not missing.
%

ismsa_activityHasEvidence(Control, EvidenceIdentifier) :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Evidence),
    field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier).

ismsa_activityHasEvidence(Control, EvidenceIdentifier) :-
    ismsa_activityPendingEvidence(Control, List),
    field(List, "base/fieldTypes/identifier", EvidenceIdentifier).

ismsa_activityMissingEvidence(Control, EvidenceIdentifier, Title) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, _),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier),
    ismsa_centralEvidence(ControlIdentifier, EvidenceIdentifier, Title),
    not ismsa_activityHasEvidence(Control, EvidenceIdentifier).

%
% Planned evidence without its identifier
%
% A document made from the template of a piece of planned evidence before the template had its
% identifier, for example a Statement of Applicability (E20-D35), is not the evidence. While the
% activity misses the evidence, the card shows a notification that tells how to set the identifier,
% and the status block of the activity points to the card in place of the button, so that nobody
% creates a second card (E20-D34). Other documents made from the same template get the
% notification too, so it says that they need no identifier.
%
% ismsa_documentWithoutTemplateIdentifier(Document, Identifier): the document (ismsa_assessedDocument)
% is made from a template card that has the identifier Identifier, but the document does not have
% it. An archived document is left out. Reviews are left out, because a closed review is a record.

ismsa_documentWithoutTemplateIdentifier(Card, Identifier) :-
    ismsa_assessedDocument(Card),
    field(Card, "templateCardKey", TemplateCard),
    field(TemplateCard, "base/fieldTypes/identifier", Identifier),
    not field(Card, "base/fieldTypes/identifier", Identifier),
    not field(Card, "workflowState", "Archived").

% ismsa_activityUnidentifiedEvidence(Control, EvidenceIdentifier, Card): the activity is needed and
% misses the planned evidence, and the document Card of the same programme is made from its template
% without the identifier. The status block shows missing evidence only while the activity is
% needed, so the notification does the same.

ismsa_activityUnidentifiedEvidence(Control, EvidenceIdentifier, Card) :-
    ismsa_activityMissingEvidence(Control, EvidenceIdentifier, _),
    field(Control, "workflowState", "Needed"),
    ismsa_closestHome(Control, Home),
    ismsa_documentWithoutTemplateIdentifier(Card, EvidenceIdentifier),
    ismsa_closestHome(Card, Home).

notification(Card, "ISMS", "This card is not the evidence of its activity",
    @concatenate("This card is made from the template of the evidence of the activity \"", Title,
        "\", but it has no identifier, so the activity does not count it. If this card is the evidence, click Show more, and set the field Identifier to \"",
        EvidenceIdentifier, "\". If this card is another document made from the same template, it needs no identifier.")) :-
    ismsa_activityUnidentifiedEvidence(Control, EvidenceIdentifier, Card),
    field(Control, "title", Title).

%
% Planned reviews that have expired
%
% ismsa_activityReviewExpired(Control, EvidenceIdentifier): the activity is needed, and the review
% period has passed for each counted review with the identifier. The status block shows the button for
% a new review directly (E20-D62). A draft review has no review date yet, so the button is not shown
% while the new review is a draft.
%

ismsa_activityReviewExpired(Control, EvidenceIdentifier) :-
    ismsa_activityHasEvidence(Control, EvidenceIdentifier),
    field(Control, "workflowState", "Needed"),
    ismsa_expiredReview(Control, _, EvidenceIdentifier),
    not ismsa_activityCurrentEvidence(Control, EvidenceIdentifier).

ismsa_expiredReview(Control, Review, EvidenceIdentifier) :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Review),
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "base/fieldTypes/identifier", EvidenceIdentifier),
    not field(Review, "workflowState", "Draft"),
    field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
    field(Review, "base/fieldTypes/reviewPeriod", ReviewPeriod),
    @daysSince(LastReviewed) > ReviewPeriod.

ismsa_activityCurrentEvidence(Control, EvidenceIdentifier) :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Evidence),
    field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier),
    not ismsa_expiredReview(Control, Evidence, EvidenceIdentifier).

%
% Templates for creating planned evidence
%
% ismsa_evidenceTemplate(EvidenceIdentifier, Template, ButtonLabel) means that the planned
% evidence EvidenceIdentifier is created from Template with a button labelled ButtonLabel.
% The card goes to the place that ismsa_evidenceTarget gives (ismsa/calculations/centralControls):
% the list "Documents" or the area card of the activity, under the activity on an area
% page of a development version before 1.17.0, and otherwise the register that owns the evidence.
% Other modules can add facts for their own planned evidence.
%

ismsa_evidenceTemplate("ismsa_document_business-context-analysis", "ismsa/templates/businessContextAnalysis", "Create the business context analysis").
ismsa_evidenceTemplate("ismsa_document_information-security-policy", "ismsa/templates/informationSecurityPolicy", "Create the information security policy").
ismsa_evidenceTemplate("ismsa_document_cryptography-rules", "ismsa/templates/cryptographyRules", "Create the cryptography rules").
ismsa_evidenceTemplate("ismsa_document_training-and-awareness-plan", "ismsa/templates/trainingAndAwarenessPlan", "Create the training and awareness plan").
ismsa_evidenceTemplate("ismsa_review_management-review", "ismsa/templates/managementReview", "Create an annual security review").
ismsa_evidenceTemplate("ismsa_register_improvements", "ismsa/templates/improvementList", "Create the Improvements list").
ismsa_evidenceTemplate("ismsa_review_human-resources-security", "ismsa/templates/humanResourcesSecurityReview", "Create a human resources security review").
ismsa_evidenceTemplate("ismsa_review_security-metrics", "ismsa/templates/securityMetricsReport", "Create a security metrics report").
ismsa_evidenceTemplate("ismsa_document_asset-management-process", "ismsa/templates/assetManagementProcess", "Create the asset management process").
ismsa_evidenceTemplate("ismsa_review_asset-register", "ismsa/templates/assetRegisterReview", "Create a review of the Assets list").
ismsa_evidenceTemplate("ismsa_document_risk-management-process", "ismsa/templates/riskManagementProcess", "Create the risk management process").
ismsa_evidenceTemplate("ismsa_review_risk-register", "ismsa/templates/riskRegisterReview", "Create a review of the Risks list").
ismsa_evidenceTemplate("ismsa_review_supplier-security", "ismsa/templates/supplierSecurityReview", "Create a supplier security review").
ismsa_evidenceTemplate("ismsa_document_security-monitoring-plan", "ismsa/templates/securityMonitoringPlan", "Create the security monitoring plan").
ismsa_evidenceTemplate("ismsa_review_incident-response-exercise", "ismsa/templates/incidentResponseExercise", "Create an incident response exercise").
ismsa_evidenceTemplate("ismsa_document_continuity-and-recovery-plan", "ismsa/templates/continuityAndRecoveryPlan", "Create the business continuity and recovery plan").
ismsa_evidenceTemplate("ismsa_review_recovery-test", "ismsa/templates/recoveryTest", "Create a recovery test").
ismsa_evidenceTemplate("ismsa_document_access-control-policy", "ismsa/templates/accessControlPolicy", "Create the access control and acceptable use policy").
ismsa_evidenceTemplate("ismsa_review_access-rights", "ismsa/templates/accessRightsReview", "Create an access rights review").
ismsa_evidenceTemplate("ismsa_review_basic-security-practices", "ismsa/templates/basicSecurityPracticesReview", "Create a basic security practices review").
ismsa_evidenceTemplate("ismsa_document_vulnerability-and-update-management-process", "ismsa/templates/vulnerabilityAndUpdateManagementProcess", "Create the process for managing vulnerabilities and updates").
ismsa_evidenceTemplate("ismsa_document_ai-policy", "ismsa/templates/aiPolicy", "Create the AI policy").
ismsa_evidenceTemplate("ismsa_review_ai-tools", "ismsa/templates/aiToolReview", "Create a review of the AI tools").
ismsa_evidenceTemplate("ismsa_document_cvd-policy", "ismsa/templates/coordinatedVulnerabilityDisclosurePolicy", "Create the coordinated vulnerability disclosure policy").
ismsa_evidenceTemplate("ismsa_document_incident-management-process", "ismsa/templates/incidentManagementProcess", "Create the incident management process").
ismsa_evidenceTemplate("ismsa_document_authority-contacts", "ismsa/templates/authorityContacts", "Create the authority contacts").
ismsa_evidenceTemplate("ismsa_review_regulation-changes", "ismsa/templates/regulationReview", "Create a review of changes in regulation").
ismsa_evidenceTemplate("ismsa_document_records-retention-plan", "ismsa/templates/recordsRetentionPlan", "Create the records retention plan").
ismsa_evidenceTemplate("ismsa_review_central-role-assignments", "ismsa/templates/centralRoleAssignments", "Create a review of the security roles").

% ismsa_activityCreate(Control, EvidenceIdentifier, Template, ButtonLabel, Target) means that
% a button labelled ButtonLabel creates the planned evidence EvidenceIdentifier of Control
% from Template, under the card Target of the same programme.

ismsa_activityCreate(Control, EvidenceIdentifier, Template, ButtonLabel, Target) :-
    ismsa_evidenceTarget(Control, EvidenceIdentifier, Target),
    ismsa_evidenceTemplate(EvidenceIdentifier, Template, ButtonLabel).

%
% The next action for evidence
%
% ismsa_evidenceNextAction(Evidence, Text) tells the user what to do next with a piece of
% evidence that is not OK yet.
%

ismsa_evidenceNextAction(Review, "Do the review, and then mark it as passed or failed.") :-
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "workflowState", "Draft").

ismsa_evidenceNextAction(Review, "Fix what the review found, and then create a new review.") :-
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "workflowState", "Failed").

ismsa_evidenceNextAction(Review, "The review has expired. Create a new review.") :-
    field(Review, "workflowState", "Passed"),
    ismsa_expiredReview(Control, Review, EvidenceIdentifier),
    ismsa_activityReviewExpired(Control, EvidenceIdentifier).

ismsa_evidenceNextAction(Review, "Open the review and fix its policy check failures.") :-
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "workflowState", "Passed"),
    base_policyCheckFailure(Review, _, _, _),
    not ismsa_expiredReview(_, Review, _).

ismsa_evidenceNextAction(Document, "Write the document, and then approve it.") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Draft").

ismsa_evidenceNextAction(Document, "Open the document and fix its policy check failures.") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Approved"),
    base_policyCheckFailure(Document, _, _, _).

%
% Tones for the content styles
%
% ismsa_assessmentTone(Assessment, Tone) maps an assessment value to the role that the
% reports use to show it. ismsa_assessmentOrder(Assessment, Order) puts the values that
% need attention first.
%

ismsa_assessmentTone("notOk", "danger").
ismsa_assessmentTone("inProgress", "warning").
ismsa_assessmentTone("notStarted", "neutral").
ismsa_assessmentTone("open", "neutral").
ismsa_assessmentTone("ok", "success").
ismsa_assessmentTone("notApplicable", "neutral").

ismsa_assessmentOrder("notOk", 1).
ismsa_assessmentOrder("inProgress", 2).
ismsa_assessmentOrder("notStarted", 3).
ismsa_assessmentOrder("open", 4).
ismsa_assessmentOrder("ok", 5).
ismsa_assessmentOrder("notApplicable", 6).

%
% The tree
%
% The area cards (ismsa/cardTypes/areaPage) are the way in to the activities, so the tree hides an
% activity when its home has the area card or the area page of its area (ismsa_activityParent in
% ismsa/calculations/homeSteps). In a home with area pages, the list "Activities" then shows the
% area pages, and the activities that are on no area page, for example those of another module.
% In a home with area cards, the tree hides the list "Activities" of each area card.
%
% The tree also hides the closed records of an activity (E20-D14): a review that passed, a
% review that a later review replaces (ismsa_supersededReview), and an archived document. The
% same rule is in secdeva. The current documents, the draft reviews, and a failed review that no
% later review replaces stay visible, because people work on them. A closed record that has work
% under it, for example a task for a finding, stays visible, because the tree hides the children
% of a hidden card. In a programme with area cards, the evidence is under the area card or its
% list. In a programme with area pages under the list "Activities", the evidence is under its
% activity (ismsa/calculations/homeStructure), so the tree hides it with the activity. The area
% page and the activity page show the evidence, and the list "Documents" shows the current
% documents.
%
% The progress figures and the failure counts do not change. ismsa_hiddenButCounted(Card)
% names the cards that these rules hide. ismsa_countedCard(Card) is true for each card that
% the tree shows, and for these cards. The tree also hides the cards under them, for example a
% document under its activity, or a review task under its review. These cards are counted too,
% unless the tree hides them for their own reason (ismsa_hiddenForOwnReason): the checklist
% items, and the test content in an export. The cards that these rules hide are not counted
% either when they are in test content in an export. Rules that count cards, and that must not skip them,
% read ismsa_countedCard in place of "not hiddenInTreeView": the progress of the list
% "Activities" (ismsa/calculations/centralControls) and the failure counts of
% ismsa/reports/dashboard. ismsa/calculations/processProgress skips hidden documents, but it
% subtracts the archived documents from the total, so hiding them gives the same result. The
% area progress is calculated from the activities, whether the tree shows them or not.
%

ismsa_hiddenButCounted(Control) :-
    ismsa_activityParent(_, Control, _).

% In a home with area cards, the tree hides the list "Activities" of each area card, and so all the
% activities in it, also those that are in no step (E20-D12). The area card shows them.

ismsa_hiddenButCounted(List) :-
    ismsa_areaActivityList(Card, List),
    ismsa_closestHome(Card, Home),
    parent(Card, Home).

% The work can be deeper in the tree, for example a task under a review task of the record.

ismsa_evidenceHasWork(Evidence) :-
    ismsa_activityRecord(Evidence),
    ancestor(Child, Evidence),
    not base_projectCardType(Child, "base/cardTypes/reviewTask"),
    not base_projectCardType(Child, "base/cardTypes/checklistItem").

% ismsa_activityRecord(Evidence): the closed review or archived document is evidence of an
% activity in the same programme. A record linked only to an activity of another programme stays
% visible in its own programme.

ismsa_closedReview(Control, Review) :-
    field(Review, "workflowState", "Passed"),
    link(Review, Control, "ismsa/linkTypes/evidences").

ismsa_closedReview(Control, Review) :-
    ismsa_supersededReview(Control, Review).

ismsa_activityRecord(Evidence) :-
    ismsa_activity(Control),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    base_projectCardType(Evidence, "base/cardTypes/review"),
    ismsa_closedReview(Control, Evidence),
    ismsa_closestHome(Control, Home),
    ismsa_closestHome(Evidence, Home).

ismsa_activityRecord(Evidence) :-
    ismsa_activity(Control),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    ismsa_assessedDocument(Evidence),
    field(Evidence, "workflowState", "Archived"),
    ismsa_closestHome(Control, Home),
    ismsa_closestHome(Evidence, Home).

ismsa_hiddenButCounted(Evidence) :-
    ismsa_activityRecord(Evidence),
    not ismsa_evidenceHasWork(Evidence).

hiddenInTreeView(Card) :-
    ismsa_hiddenButCounted(Card).

ismsa_countedCard(Card) :-
    base_projectCardType(Card, _),
    not hiddenInTreeView(Card).

ismsa_countedCard(Card) :-
    ismsa_hiddenButCounted(Card),
    not ismsa_hiddenForOwnReason(Card).

ismsa_countedCard(Card) :-
    parent(Card, Parent),
    hiddenInTreeView(Parent),
    ismsa_countedCard(Parent),
    not ismsa_hiddenForOwnReason(Card).

ismsa_hiddenForOwnReason(Card) :-
    base_projectCardType(Card, "base/cardTypes/checklistItem").

ismsa_hiddenForOwnReason(Card) :-
    ismsa_hiddenTestContent(Card).

% An export hides the test content and the cards under it (base/calculations/moduleDocumentation).

ismsa_hiddenTestContent(Card) :-
    base_testContent(Card),
    exportedSite.

ismsa_hiddenTestContent(Card) :-
    base_testContent(Card),
    exportedDocument.

ismsa_hiddenTestContent(Card) :-
    parent(Card, Parent),
    ismsa_hiddenTestContent(Parent).
