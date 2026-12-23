%
% Steps of a development project
%
% The project card shows the set-up checklist (secdeva/reports/projectSetUp)
% or the dashboard (secdeva/reports/projectDashboard). Both use the facts of
% this calculation, so that they always agree.
%
% The steps are only for projects made from secdeva/templates/project2.
%

secdeva_project2(Project) :-
  base_projectCardType(Project, "secdeva/cardTypes/project2").

%
% Set-up steps
%
% secdeva_projectSetUpStep(Ordinal, Text)
%

secdeva_projectSetUpStep(1, "Give the project the name of the product").
secdeva_projectSetUpStep(2, "Describe the product").
secdeva_projectSetUpStep(3, "Set the owner of the project").
secdeva_projectSetUpStep(4, "Choose the target adoption step").
secdeva_projectSetUpStep(5, "Answer the questions about the work").
secdeva_projectSetUpStep(6, "Add the libraries and finish the set-up").

% The default titles of a new project. A project made from an older version of
% the template has the old default title. Both count as "not named".

secdeva_projectDefaultTitle("Untitled security project").
secdeva_projectDefaultTitle("Untitled development project").
secdeva_projectDefaultTitle("").

secdeva_projectSetUpStepDone(Project, 1) :-
  secdeva_project2(Project),
  field(Project, "title", Title),
  not secdeva_projectDefaultTitle(Title).

secdeva_projectSetUpStepDone(Project, 2) :-
  secdeva_project2(Project),
  field(Project, "secdeva/fieldTypes/description", Description),
  Description != "".

secdeva_projectSetUpStepDone(Project, 3) :-
  secdeva_project2(Project),
  field(Project, "base/fieldTypes/owner", _).

secdeva_projectSetUpStepDone(Project, 4) :-
  secdeva_project2(Project),
  field(Project, "base/fieldTypes/adoptionStep", _).

secdeva_projectSetUpStepDone(Project, 5) :-
  secdeva_projectQuestionsAnswered(Project).

% The button of step 6 activates the card. The step stays open while a
% library that the answers need is missing.

secdeva_projectSetUpStepDone(Project, 6) :-
  secdeva_project2(Project),
  not secdeva_projectSetUpView(Project),
  not secdeva_projectLibraryMissing(Project).

secdeva_projectSetUp(Project) :-
  secdeva_project2(Project),
  secdeva_projectSetUpStepDone(Project, N) : secdeva_projectSetUpStep(N, _).

%
% The view of the project card
%
% The card shows the set-up while it is in the state Draft. The button of the
% last step activates it and sets the field "Guided set-up" to false, and then
% the card shows the dashboard. A cleared field does not take it back to the
% set-up: other users work in the project, and their view must not change (as
% in ismsa_homeDashboardView/1). Open set-up steps then show as a notice above
% the dashboard. For the same reason, a project that someone reopens (Draft
% again) keeps the dashboard and its tree.
%

secdeva_projectSetUpView(Project) :-
  secdeva_project2(Project),
  field(Project, "workflowState", "Draft"),
  not field(Project, "secdeva/fieldTypes/guidedSetUp", "false").

secdeva_projectDashboardView(Project) :-
  secdeva_project2(Project),
  not secdeva_projectSetUpView(Project).

secdeva_projectSetUpNotice(Project) :-
  secdeva_projectDashboardView(Project),
  not secdeva_projectSetUp(Project).

%
% The questions
%
% Each question is a yes or no field of the project card. A "yes" requires a
% library. A module that adds a library to project2 can add its question with
% these two facts.
%
% secdeva_projectQuestion(Ordinal, Field, Text)
% secdeva_projectQuestionAdds(Field, Library): Library is the name in
% secdeva_installableExtension/4.
%

secdeva_projectQuestion(1, "secdeva/fieldTypes/projectWritesSoftware",
  "Does the team write or change software for this product?").
secdeva_projectQuestionAdds("secdeva/fieldTypes/projectWritesSoftware",
  "the secure development library").

% A module cannot add a field to secdeva/cardTypes/project2, so the card type
% has fields for the questions of other modules too. secdeva asks no question
% about these fields:
%
% - secdeva/fieldTypes/projectCra: "Must the product meet the EU CRA?" The
%   eu-cra module adds the question and its library "the EU CRA library".
%
% - secdeva/fieldTypes/projectCommonCriteria: "Will the product be evaluated
%   under Common Criteria?" The common-criteria module adds the question and
%   its library "the Common Criteria library".
%
% The field projectCra has no default from ismsa/fieldTypes/homeCra of the ISMS
% home. The answer of the home is about all products of the governance programme,
% and a field value that the logic derives cannot be edited by the user.

% A project made before the split has the library and no answer, so a part of
% the library counts as the answer.

secdeva_projectQuestionAnswered(Project, Field) :-
  secdeva_project2(Project),
  secdeva_projectQuestion(_, Field, _),
  field(Project, Field, _).

secdeva_projectQuestionAnswered(Project, Field) :-
  secdeva_projectQuestionAdds(Field, Library),
  secdeva_projectHasLibraryPart(Project, Library).

secdeva_projectQuestionsAnswered(Project) :-
  secdeva_project2(Project),
  secdeva_projectQuestionAnswered(Project, Field) : secdeva_projectQuestion(_, Field, _).

%
% The libraries
%
% The answers decide the libraries, as in an ISMS home
% (ismsa_libraryRequired/2). A project without an answer requires a library
% when it has a part of it. The buttons create the parts that are not added
% (secdeva_extensionToAdd/3 in secdeva/calculations/extensions), so a second
% click creates nothing.
%

secdeva_projectHasLibraryPart(Project, Library) :-
  secdeva_project2(Project),
  secdeva_installableExtension(_, Library, Template, _),
  secdeva_extensionAdded(Project, Template).

secdeva_projectLibraryRequired(Project, Library) :-
  secdeva_project2(Project),
  secdeva_projectQuestionAdds(Field, Library),
  field(Project, Field, "yes").

secdeva_projectLibraryRequired(Project, Library) :-
  secdeva_projectQuestionAdds(Field, Library),
  secdeva_projectHasLibraryPart(Project, Library),
  not field(Project, Field, _).

% secdeva_projectLibraryPartOpen(Project, Library, Template, Register): a part
% of a library that the project does not have, whatever the answers.

secdeva_projectLibraryPartOpen(Project, Library, Template, Register) :-
  secdeva_project2(Project),
  secdeva_libraryPartToAdd(Project, Library, Template, Register).

secdeva_projectLibraryPartToAdd(Project, Template, Register) :-
  secdeva_projectLibraryRequired(Project, Library),
  secdeva_projectLibraryPartOpen(Project, Library, Template, Register).

secdeva_projectLibraryMissing(Project) :-
  secdeva_projectLibraryPartToAdd(Project, _, _).

% secdeva_projectLibraryPartBlocked(Project, Library, Template): a part of a
% library that no button can add, because the project does not have the
% register of the part. A required library with such a part is missing too.

secdeva_projectLibraryPartBlocked(Project, Library, Template) :-
  secdeva_project2(Project),
  secdeva_installableExtension(_, Library, Template, _),
  not secdeva_extensionPoint(Project, Template, _).

secdeva_projectLibraryMissing(Project) :-
  secdeva_projectLibraryRequired(Project, Library),
  secdeva_projectLibraryPartBlocked(Project, Library, _).

%
% Control steps
%
% After the set-up, the steps are the internal controls of the project at its
% adoption step. The first steps come first, in this order. The other
% controls follow in the order of the phases and of the controls in each
% phase register.
%
% secdeva_projectFirstStep(Ordinal, ControlIdentifier, Label)
%

secdeva_projectFirstStep(1, "secdeva_control_assign-people-to-project-roles", "Assign security roles").
secdeva_projectFirstStep(2, "secdeva_control_ensure-competence", "Check the competence of the team").
secdeva_projectFirstStep(3, "secdeva_control_security-context", "Describe the security context").
secdeva_projectFirstStep(4, "secdeva_control_threat-models", "Model the threats").
secdeva_projectFirstStep(5, "secdeva_control_high-level-risks", "Assess the risks").
secdeva_projectFirstStep(6, "secdeva_control_security-requirements", "Write the security requirements").
secdeva_projectFirstStep(7, "secdeva_control_scope-secure-development-activities", "Choose the activities for the project").

% The phase of a control: the phase that its phase register belongs to
% (secdeva_copyProgressMetric/2 in secdeva/calculations/progress). A control
% can be in a group below the register, as on the phase page.

secdeva_projectControlPhase(Project, Control, Phase, RegisterRank) :-
  secdeva_project2(Project),
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  secdeva_closestProject(Control, Project),
  ancestor(Control, Register),
  secdeva_closestProject(Register, Project),
  field(Register, "base/fieldTypes/identifier", RegisterIdentifier),
  field(Register, "rank", RegisterRank),
  secdeva_copyProgressMetric(RegisterIdentifier, PhaseIdentifier),
  field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
  secdeva_closestProject(Phase, Project).

% The controls that are steps: those at the adoption step of the project.

secdeva_projectStepControl(Project, Control) :-
  secdeva_projectControlPhase(Project, Control, _, _),
  not base_greaterAdoptionStep(Control, Project).

% The tree rank of a card of the project: the ranks from the project down to
% the card, as in the navigation tree. The separator " - " sorts before every
% character of a rank, so the text order is the tree order. The cards of a
% subproject have their own tree rank.

secdeva_projectTreeRank(Project, Card, Rank) :-
  secdeva_project2(Project),
  parent(Card, Project),
  not secdeva_project2(Card),
  field(Card, "rank", Rank).

secdeva_projectTreeRank(Project, Card, @concatenate(ParentRank, " - ", Rank)) :-
  secdeva_projectTreeRank(Project, Parent, ParentRank),
  parent(Card, Parent),
  not secdeva_project2(Card),
  field(Card, "rank", Rank).

% The position of a step: (0, Ordinal, Ordinal) for a first step, and (1,
% Tree rank, Control) for the others. The control makes each position
% unique. Both tuples have three elements, because Clingo orders tuples of
% different lengths by their length first. Tuples of the same length are
% ordered element by element.

secdeva_projectStepKey(Project, Control, (0, Ordinal, Ordinal)) :-
  secdeva_projectStepControl(Project, Control),
  field(Control, "base/fieldTypes/identifier", Identifier),
  secdeva_projectFirstStep(Ordinal, Identifier, _).

secdeva_projectStepKey(Project, Control, (1, TreeRank, Control)) :-
  secdeva_projectStepControl(Project, Control),
  secdeva_projectTreeRank(Project, Control, TreeRank),
  field(Control, "base/fieldTypes/identifier", Identifier),
  not secdeva_projectFirstStep(_, Identifier, _).

secdeva_projectStepKey(Project, Control, (1, TreeRank, Control)) :-
  secdeva_projectStepControl(Project, Control),
  secdeva_projectTreeRank(Project, Control, TreeRank),
  not field(Control, "base/fieldTypes/identifier", _).

% The label of a step: the short label of a first step, or the title of the
% control.

secdeva_projectStepLabel(Project, Control, Label) :-
  secdeva_projectStepKey(Project, Control, (0, Ordinal, Ordinal)),
  secdeva_projectFirstStep(Ordinal, _, Label).

secdeva_projectStepLabel(Project, Control, Title) :-
  secdeva_projectStepKey(Project, Control, (1, _, _)),
  field(Control, "title", Title).

% A step is done when its control is OK or out of scope.

secdeva_projectStepDoneValue("ok").
secdeva_projectStepDoneValue("notApplicable").

secdeva_projectStepDone(Project, Control) :-
  secdeva_projectStepControl(Project, Control),
  field(Control, "base/fieldTypes/assessment", Assessment),
  secdeva_projectStepDoneValue(Assessment).

secdeva_projectStepOpen(Project, Control) :-
  secdeva_projectStepKey(Project, Control, _),
  not secdeva_projectStepDone(Project, Control).

% secdeva_projectStepIndex(Project, Index, Control): all steps, numbered from
% 1 in the order of all steps.

secdeva_projectStepIndex(Project, Index, Control) :-
  secdeva_projectStepKey(Project, Control, Key),
  Before = #count { K : secdeva_projectStepKey(Project, C, K), K < Key },
  Index = Before + 1.

% secdeva_projectNextStep(Project, Index, Control): the open steps, numbered
% from 1 in the order of all steps.

secdeva_projectNextStep(Project, Index, Control) :-
  secdeva_projectStepOpen(Project, Control),
  secdeva_projectStepKey(Project, Control, Key),
  Before = #count { K : secdeva_projectStepOpen(Project, C), secdeva_projectStepKey(Project, C, K), K < Key },
  Index = Before + 1.

secdeva_projectOpenStepCount(Project, N) :-
  secdeva_project2(Project),
  N = #count { C : secdeva_projectStepOpen(Project, C) }.

%
% Phases
%
% The dashboard shows one progress tile for each phase: the share of the
% steps of the phase that are done, in per cent. A phase with no steps at
% the adoption step has no value. A click opens the phase card.
%

secdeva_projectPhase(Project, Phase) :-
  secdeva_project2(Project),
  base_projectCardType(Phase, "secdeva/cardTypes/phase"),
  parent(Phase, Project).

secdeva_projectPhaseStep(Project, Phase, Control) :-
  secdeva_projectStepKey(Project, Control, _),
  secdeva_projectControlPhase(Project, Control, Phase, _).

secdeva_projectPhaseProgress(Project, Phase, Value) :-
  secdeva_projectPhase(Project, Phase),
  Total = #count { C : secdeva_projectPhaseStep(Project, Phase, C) },
  Total > 0,
  Done = #count { C : secdeva_projectPhaseStep(Project, Phase, C), secdeva_projectStepDone(Project, C) },
  Value = 100 * Done / Total.

%
% The tree
%
% A new project shows only the project card in the tree while the card shows
% the set-up. The children stay reachable by link and by search. Only the
% projects with the field "Guided set-up" are hidden: new projects get the
% field from the template, so the tree of an older project does not change.
%

hiddenInTreeView(Card) :-
  secdeva_projectSetUpView(Project),
  field(Project, "secdeva/fieldTypes/guidedSetUp", "true"),
  parent(Card, Project).
