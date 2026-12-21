%
% Steps of the ISMS home
%
% The home card shows the steps in two places: the checklist "All steps"
% (ismsa/reports/gettingStarted) and the dashboard (ismsa/reports/homeDashboard). Both use the facts
% of this calculation, so that they always agree.
%
% The steps are only for the homes made from ismsa/templates/moduleHome2 (ismsa_newHome/1 in
% ismsa/calculations/homeControl).
%

%
% Set-up steps
%
% The home is set up when these steps are done. They are the checks of the transition "Content
% ready" (ismsa/calculations/homeControl), and the libraries that the answers need.
%
% ismsa_homeSetUpStep(Ordinal, Text)
%

ismsa_homeSetUpStep(1, "Name the governance programme").
ismsa_homeSetUpStep(2, "Describe the scope").
ismsa_homeSetUpStep(3, "Set the owner of the governance programme").
ismsa_homeSetUpStep(4, "Answer the questions about the libraries").
ismsa_homeSetUpStep(5, "Add the libraries that you chose").

ismsa_homeSetUpStepDone(Home, 1) :-
    ismsa_newHome(Home),
    field(Home, "title", Title),
    not ismsa_homeDefaultTitle(Title).

ismsa_homeSetUpStepDone(Home, 2) :-
    ismsa_newHome(Home),
    field(Home, "ismsa/fieldTypes/homeScopeDescription", _).

ismsa_homeSetUpStepDone(Home, 3) :-
    ismsa_newHome(Home),
    field(Home, "base/fieldTypes/owner", _).

ismsa_homeSetUpStepDone(Home, 4) :-
    ismsa_newHome(Home),
    ismsa_homeQuestionsAnswered(Home).

ismsa_homeSetUpStepDone(Home, 5) :-
    ismsa_newHome(Home),
    ismsa_libraryChoiceComplete(Home).

ismsa_homeSetUp(Home) :-
    ismsa_newHome(Home),
    ismsa_homeSetUpStepDone(Home, N) : ismsa_homeSetUpStep(N, _).

% ismsa_homeShownAnswer(Home, Question, Text): the answer that the set-up shows for a question.
% A question has one shown answer at most. A question that another "yes" includes shows only
% that, also when the home still stores an older answer to it. For example, a home answers "no"
% to the asset risks and later "yes" to the ISMS, which includes the asset risks.

ismsa_homeShownAnswer(Home, Question, @concatenate("included in ", In)) :-
    ismsa_questionIncluded(Home, Question, In).

ismsa_homeShownAnswer(Home, Question, "yes") :-
    ismsa_homeAnswer(Home, Question, "yes"),
    not ismsa_questionIncluded(Home, Question, _).

ismsa_homeShownAnswer(Home, Question, "no") :-
    ismsa_homeAnswer(Home, Question, "no"),
    not ismsa_questionIncluded(Home, Question, _).

%
% The view of the home card
%
% A home without content shows the set-up. When the set-up is done or the first library is
% added, the home card shows the dashboard, and it does not go back to the set-up (decided
% 2026-11-29). A project has many users. In a home with content, other users work outside the
% set-up, and their view must not change when someone changes an answer or clears a field.
% Libraries are not removed, so a home with a library keeps the dashboard.
%
% Set-up steps that are open in a home with the dashboard show as a notice above the dashboard
% (ismsa/reports/homeSetUp with the parameter "notice"). For example, a new "yes" answer chooses
% a library that is not in the home yet.
%

ismsa_homeHasLibrary(Home) :-
    ismsa_newHome(Home),
    ismsa_libraryPartInstalled(Home, _).

ismsa_homeDashboardView(Home) :-
    ismsa_homeSetUp(Home).

ismsa_homeDashboardView(Home) :-
    ismsa_homeHasLibrary(Home).

ismsa_homeSetUpNotice(Home) :-
    ismsa_homeDashboardView(Home),
    not ismsa_homeSetUp(Home).

% The next set-up step is the first one that is not done.

ismsa_homeSetUpStepNext(Home, N) :-
    ismsa_newHome(Home),
    not ismsa_homeSetUp(Home),
    N = #min { M : ismsa_homeSetUpStep(M, _), not ismsa_homeSetUpStepDone(Home, M) }.

%
% The libraries in the set-up
%
% The set-up and the set-up notice show one button that adds every missing part of every library
% that the answers need (the action macro in ismsa/reports/homeSetUp). The button runs its
% program three times, as the buttons of the libraries do. It adds the parts that the buttons of the
% required libraries add (ismsa_libraryButtonPartToAdd/5 in ismsa/calculations/extensions).
%
% ismsa_requiredLibraryPartToAdd(Home, Template, Target, Order)
%

ismsa_requiredLibraryPartToAdd(Home, Template, Target, Order) :-
    ismsa_libraryRequired(Home, Library),
    ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, Order).

% A required library that is not in the home in full is in one of two groups:
%
% ismsa_requiredLibraryToAdd(Home, Library): the button adds a part of the library, or of a
% library that it includes. The label of the button counts these libraries. A library that is
% added has no such part.
% ismsa_requiredLibraryBlocked(Home, Library): the library has no part to add, because the home
% does not have the register that its content goes to. The set-up names these libraries in a
% warning, also when the button can add other libraries.

ismsa_requiredLibraryToAdd(Home, Library) :-
    ismsa_libraryRequired(Home, Library),
    ismsa_libraryButtonPartToAdd(Home, Library, _, _, _).

ismsa_requiredLibraryBlocked(Home, Library) :-
    ismsa_libraryRequired(Home, Library),
    not ismsa_libraryAdded(Home, Library),
    not ismsa_requiredLibraryToAdd(Home, Library).

%
% Control steps
%
% The steps after the set-up, in the order of the set-up tasks of the old home template
% (ismsa/templates/moduleHome). Each step is done with an internal control of the home. A home
% shows only the steps whose control is in the home, so the steps of libraries that are not added
% are left out.
%
% Another module can add its own steps with these facts: a group, its steps, and the area of the
% group. The CRA library of eucra adds a group after the central controls, for example.
%
% ismsa_homeStep(Group, Ordinal, ControlIdentifier, StepText)
%

ismsa_homeStep("start", 1, "ismsa_control_assign-central-security-roles", "Assign the security roles and responsibilities").
ismsa_homeStep("start", 2, "ismsa_control_isms-scope-and-context", "Analyse the business context, and define the scope of the ISMS").
ismsa_homeStep("start", 3, "ismsa_control_information-security-policy", "Create the information security policy and the cryptography rules").

ismsa_homeStep("central", 1, "ismsa_control_receive-security-issue-notifications", "Publish how to report security issues to the organisation").
ismsa_homeStep("central", 2, "ismsa_control_notify-about-vulnerabilities-and-incidents", "Document the incident management process, and how to notify about vulnerabilities and incidents").
ismsa_homeStep("central", 3, "ismsa_control_contact-with-authorities", "List the authorities and how to contact them").
ismsa_homeStep("central", 4, "ismsa_control_protect-records", "Plan how long records are kept, and how they are protected").
ismsa_homeStep("central", 5, "ismsa_control_follow-changes-in-regulation", "Review the changes in regulation").

ismsa_homeStep("assets", 1, "ismsa_control_manage-assets", "Document the asset management process, and identify and evaluate the assets").

ismsa_homeStep("risks", 1, "ismsa_control_manage-risks", "Document the risk management process, and identify, analyse, and treat the risks").

ismsa_homeStep("suppliers", 1, "ismsa_control_manage-supplier-security", "Set security requirements for the critical suppliers, and check them").

ismsa_homeStep("operations", 1, "ismsa_control_continuity-and-recovery", "Plan business continuity and recovery, and test the recovery").
ismsa_homeStep("operations", 2, "ismsa_control_exercise-incident-response", "Exercise incident response").
ismsa_homeStep("operations", 3, "ismsa_control_operate-security-monitoring", "Plan and operate security monitoring").
ismsa_homeStep("operations", 4, "ismsa_control_review-access-rights", "Review the access rights").
ismsa_homeStep("operations", 5, "ismsa_control_apply-basic-security-practices", "Check the basic security practices").
ismsa_homeStep("operations", 6, "ismsa_control_manage-vulnerabilities-and-updates", "Document how vulnerabilities are found and updates installed").

ismsa_homeStep("ai", 1, "ismsa_control_ai-policy", "Write the AI policy, and name the AI responsible").
ismsa_homeStep("ai", 2, "ismsa_control_manage-ai-tools", "Record and assess the AI tools in use").
ismsa_homeStep("ai", 3, "ismsa_control_ai-literacy", "Add AI literacy to the training plan").

ismsa_homeStep("improvement", 1, "ismsa_control_training-and-awareness", "Create the training and awareness plan").
ismsa_homeStep("improvement", 2, "ismsa_control_human-resources-security", "Agree on security for joiners, role changes, and leavers, and check it").
ismsa_homeStep("improvement", 3, "ismsa_control_measure-security-effectiveness", "Choose the security metrics, and measure them").
ismsa_homeStep("improvement", 4, "ismsa_control_plan-and-review-isms", "Set the yearly targets, plan the annual wheel, and hold the management review").

% ismsa_homeStepGroup(Group, Rank, Heading): the groups of the checklist, in order. The ranks
% leave gaps of ten, so that another module can put a group between two groups of ismsa. Two
% groups must not have the same rank. The ordinal of a step must be below 100.

ismsa_homeStepGroup("start", 10, "Get started").
ismsa_homeStepGroup("central", 20, "Set up the shared activities").
ismsa_homeStepGroup("assets", 30, "Manage the assets that need protection").
ismsa_homeStepGroup("risks", 40, "Manage the risks").
ismsa_homeStepGroup("suppliers", 50, "Manage the suppliers").
ismsa_homeStepGroup("operations", 60, "Run security operations and plan business continuity").
ismsa_homeStepGroup("ai", 70, "Use AI safely").
ismsa_homeStepGroup("improvement", 80, "Plan continuous improvement").

% The control of a step in a home. If a home has two controls with the same identifier, the first
% card key is used.

ismsa_homeStepCandidate(Home, Identifier, Control) :-
    ismsa_homeStep(_, _, Identifier, _),
    ismsa_closestHome(Control, Home),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "base/fieldTypes/identifier", Identifier).

ismsa_homeStepControl(Home, Group, Ordinal, Control) :-
    ismsa_homeStep(Group, Ordinal, Identifier, _),
    ismsa_homeStepCandidate(Home, Identifier, _),
    Control = #min { C : ismsa_homeStepCandidate(Home, Identifier, C) }.

% A step is done when its control is OK or out of scope.

ismsa_homeStepDoneValue("ok").
ismsa_homeStepDoneValue("notApplicable").

ismsa_homeStepDone(Home, Group, Ordinal) :-
    ismsa_homeStepControl(Home, Group, Ordinal, Control),
    field(Control, "base/fieldTypes/assessment", Assessment),
    ismsa_homeStepDoneValue(Assessment).

ismsa_homeStepOpen(Home, Group, Ordinal) :-
    ismsa_homeStepControl(Home, Group, Ordinal, _),
    not ismsa_homeStepDone(Home, Group, Ordinal).

% The position of a step in the order of all steps of the home.

ismsa_homeStepKey(Group, Ordinal, Key) :-
    ismsa_homeStep(Group, Ordinal, _, _),
    ismsa_homeStepGroup(Group, Rank, _),
    Key = Rank * 100 + Ordinal.

% The next open steps of the home, numbered from 1 in the order of all steps.

ismsa_homeStepOpenKey(Home, Key) :-
    ismsa_homeStepOpen(Home, Group, Ordinal),
    ismsa_homeStepKey(Group, Ordinal, Key).

ismsa_homeNextStep(Home, Index, Group, Ordinal) :-
    ismsa_homeStepOpen(Home, Group, Ordinal),
    ismsa_homeStepKey(Group, Ordinal, Key),
    Before = #count { K : ismsa_homeStepOpenKey(Home, K), K < Key },
    Index = Before + 1.

%
% Areas of work
%
% The dashboard shows one progress tile for each area of work that has a step in the home. The
% areas follow the libraries, so that a typical home has at most six tiles, and each tile has
% more than one control.
%
% ismsa_homeArea(Group, Area, Rank, Label)
%

ismsa_homeArea("central", "central", 1, "Shared work").
ismsa_homeArea("start", "management", 2, "Management").
ismsa_homeArea("improvement", "management", 2, "Management").
ismsa_homeArea("assets", "assetsRisks", 3, "Assets and risks").
ismsa_homeArea("risks", "assetsRisks", 3, "Assets and risks").
ismsa_homeArea("suppliers", "assetsRisks", 3, "Assets and risks").
ismsa_homeArea("operations", "operations", 4, "Operations").
ismsa_homeArea("ai", "ai", 5, "AI").

ismsa_homeAreaStep(Home, Area, Key) :-
    ismsa_homeStepControl(Home, Group, Ordinal, _),
    ismsa_homeArea(Group, Area, _, _),
    ismsa_homeStepKey(Group, Ordinal, Key).

ismsa_homeAreaStepDone(Home, Area, Key) :-
    ismsa_homeAreaStep(Home, Area, Key),
    ismsa_homeStepKey(Group, Ordinal, Key),
    ismsa_homeStepDone(Home, Group, Ordinal).

% ismsa_homeAreaProgress(Home, Area, Rank, Label, Value): the share of the steps that are done, in
% per cent.

ismsa_homeAreaProgress(Home, Area, Rank, Label, Value) :-
    ismsa_homeAreaStep(Home, Area, _),
    ismsa_homeArea(_, Area, Rank, Label),
    Total = #count { K : ismsa_homeAreaStep(Home, Area, K) },
    Done = #count { K : ismsa_homeAreaStepDone(Home, Area, K) },
    Value = 100 * Done / Total.

% The control that a tile opens: the first open control of the area, or its first control when all
% are done.

ismsa_homeAreaKey(Home, Area, Key) :-
    ismsa_homeAreaProgress(Home, Area, _, _, _),
    Key = #min { K : ismsa_homeAreaStep(Home, Area, K), not ismsa_homeAreaStepDone(Home, Area, K) },
    Key != #sup.

ismsa_homeAreaKey(Home, Area, Key) :-
    ismsa_homeAreaProgress(Home, Area, _, _, 100),
    Key = #min { K : ismsa_homeAreaStep(Home, Area, K) }.

ismsa_homeAreaControl(Home, Area, Control) :-
    ismsa_homeAreaKey(Home, Area, Key),
    ismsa_homeStepKey(Group, Ordinal, Key),
    ismsa_homeStepControl(Home, Group, Ordinal, Control).

%
% Requirement tiles
%
% When the home has a register of assessed compliance requirements that is listed here, the
% dashboard shows the share of its requirements in scope that are met. Another module can add a
% register with the same fact.
%
% ismsa_homeRequirementsTile(RegisterIdentifier, Rank, Label)
%

ismsa_homeRequirementsTile("ismsa_register_nis2", 9, "NIS2 requirements").

ismsa_homeRequirementsRegister(Home, Identifier, Register) :-
    ismsa_homeRequirementsTile(Identifier, _, _),
    ismsa_newHome(Home),
    ismsa_closestHome(Register, Home),
    field(Register, "base/fieldTypes/identifier", Identifier).

ismsa_homeRequirementsRequirement(Home, Identifier, Requirement) :-
    ismsa_homeRequirementsRegister(Home, Identifier, Register),
    parent(Requirement, Register),
    base_projectCardType(Requirement, "ismsa/cardTypes/assessedComplianceRequirement").

% ismsa_homeRequirementsProgress(Home, RegisterIdentifier, Value): the share of the requirements in
% scope that are OK, in per cent.

ismsa_homeRequirementsProgress(Home, Identifier, Value) :-
    ismsa_homeRequirementsRequirement(Home, Identifier, _),
    Total = #count { R : ismsa_homeRequirementsRequirement(Home, Identifier, R), not field(R, "base/fieldTypes/assessment", "notApplicable") },
    Total > 0,
    Done = #count { R : ismsa_homeRequirementsRequirement(Home, Identifier, R), field(R, "base/fieldTypes/assessment", "ok") },
    Value = 100 * Done / Total.

% The NIS2 rules of ismsa 1.13.0, kept for the modules that use them

ismsa_homeNis2Register(Home, Register) :-
    ismsa_homeRequirementsRegister(Home, "ismsa_register_nis2", Register).

ismsa_homeNis2Requirement(Home, Requirement) :-
    ismsa_homeRequirementsRequirement(Home, "ismsa_register_nis2", Requirement).

ismsa_homeNis2Progress(Home, Value) :-
    ismsa_homeRequirementsProgress(Home, "ismsa_register_nis2", Value).

%
% The registers in the tree
%
% A new home shows only the home card in the tree while the home card shows the set-up
% (E10-D16), so until the set-up is done or the first library is added. Before that, the
% registers are empty. They stay reachable by link and by search.
%
% The rule uses the view of the home card (ismsa_homeDashboardView/1), so the tree and the home
% card change together. A hidden card also hides its descendants, and many calculations leave
% out hidden cards, for example the checks of the asset and risk controls. The registers and
% the checks of a home with content must not change when a set-up step opens again.
%
% Old homes (the deprecated template ismsa/templates/moduleHome) have no identifier "ismsa_home",
% so they do not change.
%

hiddenInTreeView(Card) :-
    ismsa_newHome(Home),
    not ismsa_homeDashboardView(Home),
    parent(Card, Home).

% A card in a new home. A register of a new home that has no content shows no percentage in the
% tree (E13 B10): the progress calculations leave out the value 0 for these registers.

ismsa_inNewHome(Card) :-
    ismsa_closestHome(Card, Home),
    ismsa_newHome(Home).
