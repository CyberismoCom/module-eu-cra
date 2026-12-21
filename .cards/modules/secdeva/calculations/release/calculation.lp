% The release date is recorded when the release is actually made, rather than when the
% release card was created: preparing a release starts well before it ships. The field is
% stored rather than calculated, so a release made on a different day than the transition
% can be corrected by hand.

onTransitionSetField(Release, "Release", Release, "secdeva/fieldTypes/releaseDate", @today) :-
    base_projectCardType(Release, "secdeva/cardTypes/release").

% The assessment of a release rolls up the state of its children: the release review and
% the release notes. Those cards already carry their own assessment, calculated by
% ismsa/calculations/reviewAssessment and ismsa/calculations/documentAssessment, so this
% calculation composes those results rather than deriving them again.
%
% The assessment deliberately does not read the policy check failures of the release
% itself. The policy checks below are derived from the assessment, and reading them back
% would make the two depend on each other.

secdeva_release(Release) :- base_projectCardType(Release, "secdeva/cardTypes/release").

% The cards that the assessment is rolled up from. Any child that carries an assessment
% counts, so a project that adds further evidence under a release is covered as well.

secdeva_releaseItem(Release, Item) :-
    secdeva_release(Release),
    parent(Item, Release),
    field(Item, "base/fieldTypes/assessment", _).

% A release must have both a review and release notes. Which documents count as release
% notes is not fixed by title: any controlled document under the release qualifies, so
% that a project can keep internal and external notes, only one of them, or its own.

secdeva_releaseReview(Release, Review) :-
    secdeva_release(Release),
    parent(Review, Release),
    base_projectCardType(Review, "base/cardTypes/review").

secdeva_releaseNotes(Release, Notes) :-
    secdeva_release(Release),
    parent(Notes, Release),
    base_projectCardType(Notes, "base/cardTypes/controlledDocument").

secdeva_releaseMissingReview(Release) :-
    secdeva_release(Release),
    not secdeva_releaseReview(Release, _).

secdeva_releaseMissingNotes(Release) :-
    secdeva_release(Release),
    not secdeva_releaseNotes(Release, _).

secdeva_releaseMissingItem(Release) :- secdeva_releaseMissingReview(Release).
secdeva_releaseMissingItem(Release) :- secdeva_releaseMissingNotes(Release).

secdeva_releaseItemNotOk(Release) :-
    secdeva_releaseItem(Release, Item),
    field(Item, "base/fieldTypes/assessment", "notOk").

% A card of the release that is not done: any assessment other than OK and Not
% needed. The gate check fails the test case of such a card, so the release is
% not OK either. Needs attention has its own rule, which comes first.
secdeva_releaseItemOpen(Release) :-
    secdeva_releaseItem(Release, Item),
    field(Item, "base/fieldTypes/assessment", Assessment),
    Assessment != "ok",
    Assessment != "notApplicable".

secdeva_releaseArchived(Release) :-
    secdeva_release(Release),
    field(Release, "workflowState", "Archived").

%
% The wide scope of a Draft release
%
% A release that is being prepared must also have the security work of its security
% project in order: the internal controls up to the required adoption step of the
% project, the assessed security requirements, and the security issues. A release that has been made
% keeps the narrow scope of its review and release notes, so that old releases do not
% start to fail the policy check below when the project changes later.
%
% The scope rules read only the structure of the project, not assessments. The gate
% check of base (base_gateRequiredScope) uses the same cards.

secdeva_releaseDraft(Release) :-
    secdeva_release(Release),
    field(Release, "workflowState", "Draft").

secdeva_releaseProject(Release, Project) :-
    secdeva_releaseDraft(Release),
    secdeva_closestProject(Release, Project).

% The scope comes from the security work that the project requires
% (secdeva/calculations/securityCheck): the controls up to the required adoption
% step, the assessed security requirements, and the security issues.

secdeva_releaseScopeControl(Release, Control) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectRequiredControl(Project, Control).

secdeva_releaseScopeRequirement(Release, Requirement) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectRequirement(Project, Requirement).

secdeva_releaseIssue(Release, Issue) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectIssue(Project, Issue).

secdeva_releaseBlockingControl(Release, Control) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectBlockingControl(Project, Control).

secdeva_releaseBlockingRequirement(Release, Requirement) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectBlockingRequirement(Project, Requirement).

secdeva_releaseBlockingIssue(Release, Issue, Reason) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectBlockingIssue(Project, Issue, Reason).

secdeva_releaseScopeBlocked(Release) :- secdeva_releaseBlockingControl(Release, _).
secdeva_releaseScopeBlocked(Release) :- secdeva_releaseBlockingRequirement(Release, _).
secdeva_releaseScopeBlocked(Release) :- secdeva_releaseBlockingIssue(Release, _, _).

%
% The release card itself
%
% The release card is the gate card of the release check, and the gate check of
% base fails the test case of each failing policy check of the gate card. So any
% failing policy check of the release card blocks the release, for example
% "Owner is a required field" of ismsa. The "Release" policy checks are left
% out: they come from the assessment, the override, and the blocking issues.
%
% ismsa checks the owner and the classification only outside the initial state.
% Draft is the initial state of a release, so a Draft release without them is
% blocked here. Otherwise the release would pass, and fail right after the
% Release transition.

secdeva_releaseRequiredField("base/fieldTypes/owner", "owner").
secdeva_releaseRequiredField("base/fieldTypes/informationClassification", "classification").

secdeva_releaseFieldMissing(Release, Name) :-
    secdeva_releaseDraft(Release),
    secdeva_releaseRequiredField(Field, Name),
    not field(Release, Field, _).

secdeva_releaseFailingCheck(Release, Category, Title) :-
    secdeva_release(Release),
    base_policyCheckFailure(Release, Category, Title, _),
    Category != "Release".

secdeva_releaseCardBlocked(Release) :- secdeva_releaseFieldMissing(Release, _).
secdeva_releaseCardBlocked(Release) :- secdeva_releaseFailingCheck(Release, _, _).

secdeva_releaseFieldText(Release, " Set the owner and the classification of the release.") :-
    secdeva_releaseFieldMissing(Release, "owner"),
    secdeva_releaseFieldMissing(Release, "classification").
secdeva_releaseFieldText(Release, @concatenate(" Set the ", Name, " of the release.")) :-
    secdeva_releaseFieldMissing(Release, Name),
    #count { Other : secdeva_releaseFieldMissing(Release, Other) } = 1.
secdeva_releaseFieldText(Release, "") :-
    secdeva_releaseCardBlocked(Release),
    not secdeva_releaseFieldMissing(Release, _).

secdeva_releaseCheckText(Release, @concatenate(" Policy checks of the release that fail: ", Count, ".")) :-
    secdeva_releaseCardBlocked(Release),
    Count = #count { Category, Title : secdeva_releaseFailingCheck(Release, Category, Title) },
    Count > 0.
secdeva_releaseCheckText(Release, "") :-
    secdeva_releaseCardBlocked(Release),
    not secdeva_releaseFailingCheck(Release, _, _).

%
% Not applicable: the release has been archived
%

fieldCalculated(Release, "base/fieldTypes/assessment", "notApplicable") :-
    secdeva_releaseArchived(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release has been archived") :-
    secdeva_releaseArchived(Release).

%
% Not OK: the release review or the release notes are missing
%

fieldCalculated(Release, "base/fieldTypes/assessment", "notOk") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    secdeva_releaseMissingItem(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release has neither a release review nor release notes") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    secdeva_releaseMissingReview(Release),
    secdeva_releaseMissingNotes(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release does not have a release review") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    secdeva_releaseMissingReview(Release),
    not secdeva_releaseMissingNotes(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release does not have release notes") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingReview(Release),
    secdeva_releaseMissingNotes(Release).

%
% Not OK: the release review or the release notes are not in an acceptable state
%

fieldCalculated(Release, "base/fieldTypes/assessment", "notOk") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    secdeva_releaseItemNotOk(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release review or the release notes are not in an acceptable state") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    secdeva_releaseItemNotOk(Release).

%
% Not OK: the release card is not complete
%

fieldCalculated(Release, "base/fieldTypes/assessment", "notOk") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    secdeva_releaseCardBlocked(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", @concatenate("The release card is not complete.", FieldText, CheckText)) :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    secdeva_releaseCardBlocked(Release),
    secdeva_releaseFieldText(Release, FieldText),
    secdeva_releaseCheckText(Release, CheckText).

%
% Not OK: the security work of the project blocks a Draft release
%

fieldCalculated(Release, "base/fieldTypes/assessment", "notOk") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    secdeva_releaseScopeBlocked(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", @concatenate("The security work of the project blocks the release.", Texts)) :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    secdeva_releaseScopeBlocked(Release),
    secdeva_releaseProject(Release, Project),
    secdeva_projectBlockTexts(Project, Texts).

%
% Open: a card of the release, such as the release review or the release notes,
% is still being worked on
%

fieldCalculated(Release, "base/fieldTypes/assessment", "open") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    not secdeva_releaseScopeBlocked(Release),
    secdeva_releaseItemOpen(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "A card of the release is not completed yet, for example the release review or the release notes") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    not secdeva_releaseScopeBlocked(Release),
    secdeva_releaseItemOpen(Release).

%
% OK: the release review has passed and the release notes have been approved
%

fieldCalculated(Release, "base/fieldTypes/assessment", "ok") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    not secdeva_releaseScopeBlocked(Release),
    not secdeva_releaseItemOpen(Release).

fieldCalculated(Release, "base/fieldTypes/assessmentExplanation", "The release review has passed and the release notes have been approved") :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release),
    not secdeva_releaseMissingItem(Release),
    not secdeva_releaseItemNotOk(Release),
    not secdeva_releaseCardBlocked(Release),
    not secdeva_releaseScopeBlocked(Release),
    not secdeva_releaseItemOpen(Release).

%
% The security gate
%
% The assessment is overridable, so a release that the automatic checks reject can still
% be made once someone takes responsibility for it by hand. Overriding the assessment
% requires a written justification, which is what the second policy check below asks for.
%

transitionDenied(
    Release,
    "Release",
    "The release card needs an owner and a classification, and the release review, the release notes, and the security work of the project must be in an acceptable state before the release can be made. Complete them, or override the assessment field and justify the override in the assessment explanation field."
) :-
    secdeva_release(Release),
    not field(Release, "base/fieldTypes/assessment", "ok").

policyCheckFailure(
    Release,
    "Release",
    "The release has been made although it is not ready",
    @concatenate("The release is in the Released state, but the automatic assessment says: ", Explanation)
) :-
    secdeva_release(Release),
    field(Release, "workflowState", "Released"),
    not field(Release, "base/fieldTypes/assessment", "ok"),
    field(Release, "base/fieldTypes/assessmentExplanation", Explanation).

secdeva_releaseOverrideUnexplained(Release) :-
    secdeva_release(Release),
    fieldOverride(Release, "base/fieldTypes/assessment", _),
    not fieldOverride(Release, "base/fieldTypes/assessmentExplanation", _).

policyCheckFailure(
    Release,
    "Release",
    "Assessment explanation not given for overridden assessment",
    "The assessment field has been overridden, but the assessment explanation has not been updated. Explain the assessment by overriding the assessment explanation field.",
    "base/fieldTypes/assessmentExplanation"
) :-
    secdeva_releaseOverrideUnexplained(Release).

% An overridden assessment is reported as a success only once it has been explained.
% Until then the explanation still describes what the automatic checks found, which does
% not say why the release was accepted by hand.

policyCheckSuccess(
    Release,
    "Release",
    @concatenate("The release is ready: ", Explanation)
) :-
    secdeva_release(Release),
    field(Release, "base/fieldTypes/assessment", "ok"),
    not secdeva_releaseOverrideUnexplained(Release),
    field(Release, "base/fieldTypes/assessmentExplanation", Explanation).

%
% The security issues of a Draft release
%

policyCheckFailure(
    Release,
    "Release",
    @concatenate("Security issue blocks the release: ", Title, " (", Issue, ")"),
    @concatenate("The security issue \"", Title, "\" is not closed, and ", Reason, ". Fix the issue before the release, or override the assessment of the release and explain why.")
) :-
    secdeva_releaseBlockingIssue(Release, Issue, Reason),
    field(Issue, "title", Title).

% The titles name the issue card, so that two issues with the same title are two
% checks, and two notifications.

% A deferred issue within the deferrable severity does not block the release. It is an
% item to track to closure after the release.

notification(
    Release,
    "Release",
    @concatenate("Deferred security issue: ", Title, " (", Issue, ")"),
    "The fix of this security issue is deferred. Track it to closure after the release."
) :-
    secdeva_releaseIssue(Release, Issue),
    field(Issue, "workflowState", "Fix deferred"),
    not secdeva_releaseBlockingIssue(Release, Issue, _),
    field(Issue, "title", Title).

%
% The gate of a release for CI/CD pipelines (base/calculations/gate)
%
% A pipeline finds a release by its version with the report base/reports/gateCheck and
% the gate type secdeva_gate_release. The verdict is the assessment of the release. The
% scope is the cards that the gate check shows: the children of the release, and for a
% Draft release, the internal controls and the security requirements of the wide scope.
% The controls between the required and the target adoption step are its advisory
% scope (base_gateAdvisoryScope): the gate check lists them, but they do not block.
% The security issues show as the policy checks and notifications of the release card.
%
% An archived release is not a gate, so an abandoned release does not hide a new release
% with the same version.
%
% A release has a second instance name, the release identifier: the name of its security
% project and its version. The version does not name the project, because the release
% card is in its project. When two security projects have a release with the same
% version, a pipeline finds each release by its identifier.

secdeva_releaseGate(Release) :-
    secdeva_release(Release),
    not secdeva_releaseArchived(Release).

secdeva_releaseIdentifier(Release, @concatenate(ProjectTitle, "/", Version)) :-
    secdeva_releaseGate(Release),
    field(Release, "secdeva/fieldTypes/version", Version),
    secdeva_closestProject(Release, Project),
    field(Project, "title", ProjectTitle).

fieldCalculated(Release, "secdeva/fieldTypes/releaseIdentifier", Identifier) :-
    secdeva_releaseIdentifier(Release, Identifier).

% The display name of the gate type names the test suite of the gate check.
base_gateType("secdeva_gate_release", "Release check").

base_gateInstance(Release, "secdeva_gate_release", Version) :-
    secdeva_releaseGate(Release),
    field(Release, "secdeva/fieldTypes/version", Version),
    not secdeva_releaseVersionIsIdentifier(Release).

base_gateInstance(Release, "secdeva_gate_release", Identifier) :-
    secdeva_releaseIdentifier(Release, Identifier).

% The version of the release is the release identifier of another release. For
% example, the version "Mobile app/1.4.0" of a release in the project "Other" is
% the release identifier of the version "1.4.0" in the project "Mobile app". The
% release identifier wins: such a version is not an instance name, so each
% release identifier stays unique.

secdeva_releaseVersionIsIdentifier(Release) :-
    secdeva_releaseGate(Release),
    field(Release, "secdeva/fieldTypes/version", Version),
    secdeva_releaseIdentifier(_, Version).

% A pipeline cannot find the release by its version: another release has the same
% version, or the version is the release identifier of another release.

secdeva_releaseVersionShared(Release) :-
    secdeva_releaseGate(Release),
    field(Release, "secdeva/fieldTypes/version", Version),
    secdeva_releaseGate(Other),
    Other != Release,
    field(Other, "secdeva/fieldTypes/version", Version).

secdeva_releaseVersionShared(Release) :- secdeva_releaseVersionIsIdentifier(Release).

notification(
    Release,
    "Release",
    "Another release has the same version",
    @concatenate("Another release in this Cyberismo project has the version or the release identifier ", Version, ". A CI/CD pipeline must find this release by its release identifier: ", Identifier, ".")
) :-
    secdeva_releaseDraft(Release),
    secdeva_releaseVersionShared(Release),
    field(Release, "secdeva/fieldTypes/version", Version),
    secdeva_releaseIdentifier(Release, Identifier).

base_gateRequiredScope(Release, Item) :-
    secdeva_release(Release),
    parent(Item, Release).

base_gateRequiredScope(Release, Control) :- secdeva_releaseScopeControl(Release, Control).
base_gateRequiredScope(Release, Requirement) :- secdeva_releaseScopeRequirement(Release, Requirement).
base_gateAdvisoryScope(Release, Control) :-
    secdeva_releaseProject(Release, Project),
    secdeva_projectTargetControl(Project, Control).

notification(
    Release,
    "Release",
    "CI cannot find this release",
    "The release has no version. Set the field Version, so that a CI/CD pipeline can find the release with the gate check."
) :-
    secdeva_releaseDraft(Release),
    not field(Release, "secdeva/fieldTypes/version", _).

% Two releases can have the same release identifier when a project title or a
% version has a slash: the project "Mobile" with the version "app/1.0", and the
% project "Mobile/app" with the version "1.0". When the version of such a
% release is shared too, a pipeline cannot find it.

secdeva_releaseIdentifierShared(Release) :-
    secdeva_releaseIdentifier(Release, Identifier),
    secdeva_releaseIdentifier(Other, Identifier),
    Other != Release.

secdeva_releaseUnfindable(Release) :-
    secdeva_releaseVersionShared(Release),
    secdeva_releaseIdentifierShared(Release).

notification(
    Release,
    "Release",
    "CI cannot find this release",
    "Another release has the same version, and another release has the same release identifier. Change the version or the title of the security project, so that a CI/CD pipeline can find the release with the gate check."
) :-
    secdeva_releaseDraft(Release),
    secdeva_releaseUnfindable(Release).

%
% The assessment at release
%
% The Release transition stores the assessment explanation, so that a released card keeps
% what the security gate checked after its scope narrows. Users cannot edit the field.
%
% Core checks the denied edits also for the change that the transition makes, after the
% card has moved to Released. So the field stays open on a Released card that has no
% stored explanation yet, which is the moment of the transition. A release that was
% made before this field existed also stays open, until someone fills it in.

onTransitionSetField(Release, "Release", Release, "secdeva/fieldTypes/releaseAssessmentExplanation", Explanation) :-
    secdeva_release(Release),
    field(Release, "base/fieldTypes/assessmentExplanation", Explanation).

secdeva_releaseExplanationOpen(Release) :-
    secdeva_release(Release),
    field(Release, "workflowState", "Released"),
    not field(Release, "secdeva/fieldTypes/releaseAssessmentExplanation", _).

editingFieldDenied(
    Release,
    "secdeva/fieldTypes/releaseAssessmentExplanation",
    "The Release transition stores this field. It shows the assessment explanation when the release was made."
) :-
    secdeva_release(Release),
    not secdeva_releaseExplanationOpen(Release).
