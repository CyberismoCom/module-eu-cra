% The security work that a security project requires, and its continuous check
% for CI/CD pipelines.
%
% A project has a target adoption step (base/fieldTypes/adoptionStep) and a
% required adoption step (secdeva/fieldTypes/requiredAdoptionStep). The
% internal controls up to the required step block: a Draft release of the
% project, and the security check of the project. The controls between the
% required and the target step do not block. The gate check lists them under
% "Advisory" (base_gateAdvisoryScope). Without a required step, no control
% blocks. The assessed security requirements and the security issues above
% the deferrable severity always block.
%
% The scope rules read only the structure of the project, not assessments,
% because the assessments are calculated from them.

secdeva_stepOrdinal("step1", 1).
secdeva_stepOrdinal("step2", 2).
secdeva_stepOrdinal("step3", 3).

% A control without an adoption step counts as step 1, as it is at every
% target step.

secdeva_controlStepOrdinal(Control, Ordinal) :-
    secdeva_projectStepControl(_, Control),
    field(Control, "base/fieldTypes/adoptionStep", Step),
    secdeva_stepOrdinal(Step, Ordinal).

secdeva_controlStepOrdinal(Control, 1) :-
    secdeva_projectStepControl(_, Control),
    not field(Control, "base/fieldTypes/adoptionStep", _).

secdeva_projectRequiredControl(Project, Control) :-
    secdeva_projectStepControl(Project, Control),
    field(Project, "secdeva/fieldTypes/requiredAdoptionStep", Required),
    secdeva_stepOrdinal(Required, RequiredOrdinal),
    secdeva_controlStepOrdinal(Control, ControlOrdinal),
    ControlOrdinal <= RequiredOrdinal.

secdeva_projectTargetControl(Project, Control) :-
    secdeva_projectStepControl(Project, Control),
    not secdeva_projectRequiredControl(Project, Control).

secdeva_projectRequirement(Project, Requirement) :-
    secdeva_project2(Project),
    base_projectCardType(Requirement, "ismsa/cardTypes/assessedSecurityRequirement"),
    secdeva_closestProject(Requirement, Project).

% The security issues of the project that are not closed.

secdeva_projectIssue(Project, Issue) :-
    secdeva_project2(Project),
    base_projectCardType(Issue, "secdeva/cardTypes/securityIssue"),
    secdeva_closestProject(Issue, Project),
    not field(Issue, "workflowStateCategory", "closed").

% An internal control or a requirement blocks unless it is OK or not needed.
% The gate check of base marks the same cards as failed. A card without an
% assessment blocks too, because nothing says that it is in order.

secdeva_passingAssessment("ok").
secdeva_passingAssessment("notApplicable").

secdeva_passing(Card) :-
    field(Card, "base/fieldTypes/assessment", Assessment),
    secdeva_passingAssessment(Assessment).

secdeva_projectBlockingControl(Project, Control) :-
    secdeva_projectRequiredControl(Project, Control),
    not secdeva_passing(Control).

secdeva_projectBlockingRequirement(Project, Requirement) :-
    secdeva_projectRequirement(Project, Requirement),
    not secdeva_passing(Requirement).

% A security issue that is not closed blocks when its severity is above the
% deferrable severity of the security issue register. When the register has
% no deferrable severity, or a value that is not one of its values, no issue
% can be deferred, so every issue that is not closed blocks. An issue without
% a valid severity blocks too, also in its initial state, until someone
% assesses it. Reason says why, for the policy checks.

secdeva_deferrableSeveritySet(Issue) :-
    secdeva_deferrableSeverity(Issue, DeferrableSeverity),
    field(("secdeva/fieldTypes/deferrableSeverity", DeferrableSeverity), "enumDisplayValue", _).

secdeva_projectBlockingIssue(Project, Issue, @concatenate("its severity is not ", DeferrableSeverityDisplayValue, " or lower")) :-
    secdeva_projectIssue(Project, Issue),
    secdeva_severityExceedsDeferrable(Issue, DeferrableSeverityDisplayValue).

secdeva_projectBlockingIssue(Project, Issue, "the security issue register has no deferrable severity, so no issue can be deferred") :-
    secdeva_projectIssue(Project, Issue),
    not secdeva_deferrableSeveritySet(Issue).

secdeva_severitySet(Issue) :-
    field(Issue, "secdeva/fieldTypes/severity", Severity),
    field(("secdeva/fieldTypes/severity", Severity), "enumDisplayValue", _).

secdeva_projectBlockingIssue(Project, Issue, "its severity is not set, so it cannot be deferred") :-
    secdeva_projectIssue(Project, Issue),
    secdeva_deferrableSeveritySet(Issue),
    not secdeva_severitySet(Issue).

secdeva_projectBlocked(Project) :- secdeva_projectBlockingControl(Project, _).
secdeva_projectBlocked(Project) :- secdeva_projectBlockingRequirement(Project, _).
secdeva_projectBlocked(Project) :- secdeva_projectBlockingIssue(Project, _, _).

% The project card is the gate card of the security check, and the gate check of
% base fails the test case of each failing policy check of the gate card. So any
% failing policy check of the project card blocks the security check too, for
% example "Target adoption step is a required field". The "Security check"
% policy checks are left out, because they come from the blocking issues above.
% These checks do not block a release: they are not policy checks of the release.

secdeva_projectFailingCheck(Project, Category, Title) :-
    secdeva_project2(Project),
    base_policyCheckFailure(Project, Category, Title, _),
    Category != "Security check".

secdeva_projectBlocked(Project) :- secdeva_projectFailingCheck(Project, _, _).

secdeva_projectCheckText(Project, @concatenate(" Policy checks of the project that fail: ", Count, ".")) :-
    secdeva_projectBlocked(Project),
    Count = #count { Category, Title : secdeva_projectFailingCheck(Project, Category, Title) },
    Count > 0.

secdeva_projectCheckText(Project, "") :-
    secdeva_projectBlocked(Project),
    not secdeva_projectFailingCheck(Project, _, _).

% The explanation names each part that blocks, with the number of cards.

secdeva_projectBlockCount(Project, 1, Count) :-
    secdeva_projectBlocked(Project),
    Count = #count { Control : secdeva_projectBlockingControl(Project, Control) }.

secdeva_projectBlockCount(Project, 2, Count) :-
    secdeva_projectBlocked(Project),
    Count = #count { Requirement : secdeva_projectBlockingRequirement(Project, Requirement) }.

secdeva_projectBlockCount(Project, 3, Count) :-
    secdeva_projectBlocked(Project),
    Count = #count { Issue : secdeva_projectBlockingIssue(Project, Issue, _) }.

secdeva_projectBlockLabel(1, " Internal controls at the required adoption step that are not OK: ").
secdeva_projectBlockLabel(2, " Security requirements that are not OK: ").
secdeva_projectBlockLabel(3, " Security issues that are not closed and cannot be deferred: ").

secdeva_projectBlockText(Project, Part, @concatenate(Label, Count, ".")) :-
    secdeva_projectBlockCount(Project, Part, Count),
    Count > 0,
    secdeva_projectBlockLabel(Part, Label).

secdeva_projectBlockText(Project, Part, "") :-
    secdeva_projectBlockCount(Project, Part, 0).

secdeva_projectBlockTexts(Project, @concatenate(Controls, Requirements, Issues)) :-
    secdeva_projectBlockText(Project, 1, Controls),
    secdeva_projectBlockText(Project, 2, Requirements),
    secdeva_projectBlockText(Project, 3, Issues).

% A required step above the target step requires only the controls of the
% target step.

notification(
    Project,
    "Secure development",
    "The required adoption step is above the target adoption step",
    "Only the activities up to the target adoption step are in the project, so a release requires only those. Lower the required adoption step, or raise the target adoption step."
) :-
    secdeva_project2(Project),
    field(Project, "secdeva/fieldTypes/requiredAdoptionStep", Required),
    field(Project, "base/fieldTypes/adoptionStep", Target),
    secdeva_stepOrdinal(Required, RequiredOrdinal),
    secdeva_stepOrdinal(Target, TargetOrdinal),
    RequiredOrdinal > TargetOrdinal.

%
% The security check of a project
%
% A CI/CD pipeline can check a security project on each commit, outside
% releases, with the report base/reports/gateCheck and the gate type
% secdeva_gate_project. The instance name is the title of the project. The
% verdict is the assessment of the project card ("Security check"). The scope
% is the security work that a release of the project also requires, without
% the releases.

fieldCalculated(Project, "base/fieldTypes/assessment", "notOk") :-
    secdeva_project2(Project),
    secdeva_projectBlocked(Project).

fieldCalculated(Project, "base/fieldTypes/assessmentExplanation", @concatenate("The security work of the project is not in order.", Texts, CheckText)) :-
    secdeva_project2(Project),
    secdeva_projectBlocked(Project),
    secdeva_projectBlockTexts(Project, Texts),
    secdeva_projectCheckText(Project, CheckText).

fieldCalculated(Project, "base/fieldTypes/assessment", "ok") :-
    secdeva_project2(Project),
    not secdeva_projectBlocked(Project).

fieldCalculated(Project, "base/fieldTypes/assessmentExplanation", "The security work that the project requires is in order") :-
    secdeva_project2(Project),
    not secdeva_projectBlocked(Project).

base_gateType("secdeva_gate_project", "Security project check").

base_gateInstance(Project, "secdeva_gate_project", Title) :-
    secdeva_project2(Project),
    field(Project, "title", Title).

base_gateRequiredScope(Project, Control) :- secdeva_projectRequiredControl(Project, Control).
base_gateRequiredScope(Project, Requirement) :- secdeva_projectRequirement(Project, Requirement).
base_gateAdvisoryScope(Project, Control) :- secdeva_projectTargetControl(Project, Control).

policyCheckFailure(
    Project,
    "Security check",
    @concatenate("Security issue is open: ", Title, " (", Issue, ")"),
    @concatenate("The security issue \"", Title, "\" is not closed, and ", Reason, ". Fix the issue.")
) :-
    secdeva_projectBlockingIssue(Project, Issue, Reason),
    field(Issue, "title", Title).

notification(
    Project,
    "Security check",
    @concatenate("Deferred security issue: ", Title, " (", Issue, ")"),
    "The fix of this security issue is deferred. Track it to closure."
) :-
    secdeva_projectIssue(Project, Issue),
    field(Issue, "workflowState", "Fix deferred"),
    not secdeva_projectBlockingIssue(Project, Issue, _),
    field(Issue, "title", Title).
