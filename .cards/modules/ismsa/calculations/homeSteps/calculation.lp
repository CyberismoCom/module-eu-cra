%
% Steps of the ISMS home
%
% The home card (ismsa/reports/homeContent) shows the steps in two places: the checklist "All steps"
% and the dashboard. Both use the facts of this calculation, so that they always agree.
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
% (ismsa/reports/homeContent). For example, a new "yes" answer chooses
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
% that the answers need (the action macro in ismsa/reports/homeContent). The button runs its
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
ismsa_homeStep("operations", 4, "ismsa_control_review-access-rights", "Set the access control policy and review the access rights").
ismsa_homeStep("operations", 5, "ismsa_control_apply-basic-security-practices", "Check the basic security practices").
ismsa_homeStep("operations", 6, "ismsa_control_manage-vulnerabilities-and-updates", "Document how vulnerabilities are found and updates installed").

ismsa_homeStep("ai", 1, "ismsa_control_ai-policy", "Write the AI policy, and name the AI responsible").
ismsa_homeStep("ai", 2, "ismsa_control_manage-ai-tools", "Record and assess the AI tools in use").
ismsa_homeStep("ai", 3, "ismsa_control_ai-literacy", "Add AI literacy to the training plan").

ismsa_homeStep("improvement", 1, "ismsa_control_training-and-awareness", "Create the training and awareness plan").
ismsa_homeStep("improvement", 2, "ismsa_control_human-resources-security", "Agree on security for joiners, role changes, and leavers, and check it").
ismsa_homeStep("improvement", 3, "ismsa_control_measure-security-effectiveness", "Choose the security metrics, and measure them").
ismsa_homeStep("improvement", 4, "ismsa_control_plan-and-review-isms", "Set the yearly targets, plan the annual wheel, and hold the yearly review with the top management").
ismsa_homeStep("improvement", 5, "ismsa_control_handle-nonconformities-and-improvements", "Record the nonconformities and the improvement ideas, and correct the nonconformities").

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
% five areas follow the order of the work in ISO/IEC 27001 (E20-D18): Foundation (clauses 4, 5,
% 6.2, and 7), Assets, Risks, Operations (clause 8), and Evaluation and improvement (clauses 9 and
% 10). The suppliers and the AI tools belong to Assets (E20-D13).
%
% ismsa_area(Area, Rank, Label): an area of work, with the place and the label of its tile.
% ismsa_homeStepGroupArea(Group, Area): the area of the steps of a group.
% ismsa_homeStepAreaOverride(Group, Ordinal, Area): a step that belongs to another area than its
% group.
%
% Another module uses ismsa_homeStepGroupArea and ismsa_homeStepAreaOverride for its own groups and
% steps.
% Each area has an area card (ismsa_areaCardIdentifier), so a module does not add an area.
%

ismsa_area("foundation", 1, "Foundation").
ismsa_area("assets", 2, "Asset management").
ismsa_area("risks", 3, "Risk management").
ismsa_area("operations", 4, "Operations").
ismsa_area("evaluation", 5, "Evaluation and improvement").

ismsa_homeStepGroupArea("start", "foundation").
ismsa_homeStepGroupArea("central", "foundation").
ismsa_homeStepGroupArea("ai", "foundation").
ismsa_homeStepGroupArea("assets", "assets").
ismsa_homeStepGroupArea("suppliers", "assets").
ismsa_homeStepGroupArea("risks", "risks").
ismsa_homeStepGroupArea("operations", "operations").
ismsa_homeStepGroupArea("improvement", "evaluation").

ismsa_homeStepAreaOverride("central", 1, "operations").
ismsa_homeStepAreaOverride("central", 2, "operations").
ismsa_homeStepAreaOverride("ai", 2, "assets").
ismsa_homeStepAreaOverride("improvement", 1, "foundation").
ismsa_homeStepAreaOverride("improvement", 2, "foundation").

% ismsa_homeStepArea(Group, Ordinal, Area): the area of a step.

ismsa_homeStepArea(Group, Ordinal, Area) :-
    ismsa_homeStep(Group, Ordinal, _, _),
    ismsa_homeStepAreaOverride(Group, Ordinal, Area).

ismsa_homeStepArea(Group, Ordinal, Area) :-
    ismsa_homeStep(Group, Ordinal, _, _),
    ismsa_homeStepGroupArea(Group, Area),
    not ismsa_homeStepAreaOverride(Group, Ordinal, _).

ismsa_homeAreaStep(Home, Area, Key) :-
    ismsa_homeStepControl(Home, Group, Ordinal, _),
    ismsa_homeStepArea(Group, Ordinal, Area),
    ismsa_homeStepKey(Group, Ordinal, Key).

ismsa_homeAreaStepDone(Home, Area, Key) :-
    ismsa_homeAreaStep(Home, Area, Key),
    ismsa_homeStepKey(Group, Ordinal, Key),
    ismsa_homeStepDone(Home, Group, Ordinal).

% ismsa_homeAreaActivityProgress(Home, Area, Value): the share of the steps of the area that are
% done, in per cent.

ismsa_homeAreaActivityProgress(Home, Area, Value) :-
    ismsa_homeAreaStep(Home, Area, _),
    Total = #count { K : ismsa_homeAreaStep(Home, Area, K) },
    Done = #count { K : ismsa_homeAreaStepDone(Home, Area, K) },
    Value = 100 * Done / Total.

% ismsa_homeAreaProgress(Home, Area, Value): the value of the tile of an area that has a step in
% the home, in per cent. The tile shows the content measure of the area, if it has one, and
% otherwise the progress of its activities (E20-D15). The tree shows the same value on the area
% card.

ismsa_homeAreaProgress(Home, Area, Value) :-
    ismsa_homeAreaActivityProgress(Home, Area, Value),
    ismsa_area(Area, _, _),
    not ismsa_measuredArea(Area, _).

ismsa_homeAreaProgress(Home, Area, Value) :-
    ismsa_homeAreaActivityProgress(Home, Area, _),
    ismsa_area(Area, _, _),
    ismsa_homeAreaMeasure(Home, Area, Value).

%
% Content measures (E20-D15 and E20-D16)
%
% The tiles of Asset management and Risk management show how much of the content of the area is done, and not the
% progress of their few activities. A card with a failed policy check is not done.
%
% ismsa_measuredArea(Area, EmptyText): the tile of the area shows a content measure. EmptyText is
% the text of the tile when the home has no cards to measure.
% ismsa_homeAreaContent(Home, Area, Card): the card is content of the area: an asset or a risk of
% the home that the tree counts (ismsa_countedCard in ismsa/calculations/activityStatus).
% ismsa_homeAreaMeasuredCard(Home, Area, Card): the content measure of the area counts the card:
% an asset that is not inactive, or an open risk (ismsa_homeOpenRisk in
% ismsa/calculations/homeAttention).
% ismsa_homeAreaMeasuredCardDone(Home, Area, Card): the measured card is done: the asset is
% evaluated, or the risk has a treatment plan.
% ismsa_homeAreaMeasure(Home, Area, Value): the share of the measured cards that are done, in per
% cent. It is 0 when the home has no content in the area. It is 100 when the home has content but
% no cards to measure, for example when all risks are closed or all assets are inactive.
% ismsa_homeAreaEmpty(Home, Area): the home has no content in the area. The tile then shows
% EmptyText, and the tree shows no percentage on the area card.
%

ismsa_measuredArea("assets", "No assets").
ismsa_measuredArea("risks", "No risks").

ismsa_homeAreaContent(Home, "assets", Asset) :-
    ismsa_asset(Asset),
    ismsa_closestHome(Asset, Home),
    ismsa_countedCard(Asset).

ismsa_homeAreaContent(Home, "risks", Risk) :-
    base_projectCardType(Risk, "ismsa/cardTypes/risk"),
    ismsa_closestHome(Risk, Home),
    ismsa_countedCard(Risk).

ismsa_homeAreaMeasuredCard(Home, "assets", Asset) :-
    ismsa_homeAreaContent(Home, "assets", Asset),
    not field(Asset, "workflowState", "Inactive").

ismsa_homeAreaMeasuredCard(Home, "risks", Risk) :-
    ismsa_homeOpenRisk(Home, Risk).

ismsa_homeAreaMeasuredCardDone(Home, "assets", Asset) :-
    ismsa_homeAreaMeasuredCard(Home, "assets", Asset),
    ismsa_assetEvaluated(Asset).

ismsa_homeAreaMeasuredCardDone(Home, "risks", Risk) :-
    ismsa_homeAreaMeasuredCard(Home, "risks", Risk),
    ismsa_riskTreatmentPlanned(Risk).

ismsa_homeAreaMeasure(Home, Area, 100 * Done / Total) :-
    ismsa_newHome(Home),
    ismsa_measuredArea(Area, _),
    Total = #count { Card : ismsa_homeAreaMeasuredCard(Home, Area, Card) },
    Total > 0,
    Done = #count { Card : ismsa_homeAreaMeasuredCardDone(Home, Area, Card) }.

ismsa_homeAreaMeasure(Home, Area, 100) :-
    ismsa_newHome(Home),
    ismsa_measuredArea(Area, _),
    ismsa_homeAreaContent(Home, Area, _),
    not ismsa_homeAreaMeasuredCard(Home, Area, _).

ismsa_homeAreaMeasure(Home, Area, 0) :-
    ismsa_homeAreaEmpty(Home, Area).

ismsa_homeAreaEmpty(Home, Area) :-
    ismsa_newHome(Home),
    ismsa_measuredArea(Area, _),
    not ismsa_homeAreaContent(Home, Area, _).

% ismsa_assetEvaluated(Asset): the asset is classified, it has an owner, and it passes its policy
% checks. The policy checks require the overall criticality and the other fields of its kind
% (ismsa/calculations/assetControl).

ismsa_assetEvaluated(Asset) :-
    ismsa_asset(Asset),
    field(Asset, "base/fieldTypes/informationClassification", _),
    field(Asset, "base/fieldTypes/owner", _),
    not base_policyCheckFailure(Asset, _, _, _).

% ismsa_riskTreatmentPlanned(Risk): the risk is analysed and has a treatment plan, and it passes its
% policy checks. The states after "Analysed" have a treatment plan.

ismsa_riskTreatmentPlanState("Treatment planned").
ismsa_riskTreatmentPlanState("Treatment in progress").
ismsa_riskTreatmentPlanState("Treatment complete").
ismsa_riskTreatmentPlanState("Needs monitoring").

ismsa_riskTreatmentPlanned(Risk) :-
    base_projectCardType(Risk, "ismsa/cardTypes/risk"),
    field(Risk, "workflowState", State),
    ismsa_riskTreatmentPlanState(State),
    not base_policyCheckFailure(Risk, _, _, _).

% The control that a tile opens: the first open control of the area, or its first control when all
% are done.

ismsa_homeAreaKey(Home, Area, Key) :-
    ismsa_homeAreaActivityProgress(Home, Area, _),
    Key = #min { K : ismsa_homeAreaStep(Home, Area, K), not ismsa_homeAreaStepDone(Home, Area, K) },
    Key != #sup.

ismsa_homeAreaKey(Home, Area, Key) :-
    ismsa_homeAreaActivityProgress(Home, Area, 100),
    Key = #min { K : ismsa_homeAreaStep(Home, Area, K) }.

ismsa_homeAreaControl(Home, Area, Control) :-
    ismsa_homeAreaKey(Home, Area, Key),
    ismsa_homeStepKey(Group, Ordinal, Key),
    ismsa_homeStepControl(Home, Group, Ordinal, Control).

%
% Area cards
%
% Each area of work has an area card (ismsa/cardTypes/areaPage). The card lists the activities of
% the area with their status (ismsa/reports/areaPage).
%
% In a new home (ismsa/templates/moduleHome2), the area cards are at the top of the programme
% (E20-D12). Each area card has a hidden list "Activities" that holds the activities of the area,
% as the phases of secdeva do. An older home has no area cards. A home of a development version
% before 1.17.0 has area pages: cards of the same card type under the list "Activities", with the
% activities under them. Such a home has one page "Assets and risks" for the two areas Assets and
% Risks.
%
% In the names of the predicates, "area card" also covers an area page. "Top area card" means only
% an area card at the top of the programme.
%
% ismsa_areaCardIdentifier(Identifier, Area): the identifier of the area card of the area.
%

ismsa_areaCardIdentifier("ismsa_area_foundation", "foundation").
ismsa_areaCardIdentifier("ismsa_area_assets", "assets").
ismsa_areaCardIdentifier("ismsa_area_risks", "risks").
ismsa_areaCardIdentifier("ismsa_area_operations", "operations").
ismsa_areaCardIdentifier("ismsa_area_evaluation", "evaluation").

% The area pages of a development version before 1.17.0 had other areas. Until the button of the
% dashboard adds the area cards, their activities use the nearest page. The page "AI" keeps an
% area without steps, so that the tree hides it when it is empty.

ismsa_areaCardIdentifier("ismsa_area_central", "foundation").
ismsa_areaCardIdentifier("ismsa_area_ai", "ai").
ismsa_areaCardIdentifier("ismsa_area_management", "evaluation").
ismsa_areaCardIdentifier("ismsa_area_assetsRisks", "assets").
ismsa_areaCardIdentifier("ismsa_area_assetsRisks", "risks").

% ismsa_homeAnyAreaCard(Home, Area, Card): an area card of the home, at the top or not.

ismsa_homeAnyAreaCard(Home, Area, Card) :-
    ismsa_areaCardIdentifier(Identifier, Area),
    base_projectCardType(Card, "ismsa/cardTypes/areaPage"),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_closestHome(Card, Home).

% ismsa_homeHasTopAreaCards(Home): the home has area cards at the top of the programme. Then only
% the top area cards count. The area pages of an older programme stay in its old list
% "Activities" when the button of the dashboard adds the area cards, and that list is hidden under
% Foundation.

ismsa_homeHasTopAreaCards(Home) :-
    ismsa_homeAnyAreaCard(Home, _, Card),
    parent(Card, Home).

% ismsa_homeAreaCardCandidate(Home, Area, Card): an area card of the home, or an area page of a
% home without area cards.

ismsa_homeAreaCardCandidate(Home, Area, Card) :-
    ismsa_homeAnyAreaCard(Home, Area, Card),
    parent(Card, Home).

ismsa_homeAreaCardCandidate(Home, Area, Card) :-
    ismsa_homeAnyAreaCard(Home, Area, Card),
    not ismsa_homeHasTopAreaCards(Home).

% ismsa_homeAreaCard(Home, Area, Card): the area card, or the area page, of the area in the home.
% If a home has two with the same identifier, the first card key is used.

ismsa_homeAreaCard(Home, Area, Card) :-
    ismsa_homeAreaCardCandidate(Home, Area, _),
    Card = #min { C : ismsa_homeAreaCardCandidate(Home, Area, C) }.

% ismsa_homeHasAreaCards(Home): the home has top area cards or area pages.

ismsa_homeHasAreaCards(Home) :-
    ismsa_homeAreaCard(Home, _, _).

% ismsa_areaActivityList(Card, List): the list "Activities" of an area card. The list of
% Foundation has the identifier of the old list "Activities", because the buttons of the libraries
% create the activities in it.

ismsa_activityListIdentifier("ismsa_register_central-controls").
ismsa_activityListIdentifier("ismsa_register_area-activities").

ismsa_areaActivityList(Card, List) :-
    base_projectCardType(Card, "ismsa/cardTypes/areaPage"),
    parent(List, Card),
    base_projectCardType(List, "ismsa/cardTypes/register"),
    field(List, "base/fieldTypes/identifier", Identifier),
    ismsa_activityListIdentifier(Identifier).

% ismsa_homeCentralList(Home, List): a list with the identifier of the old list "Activities". In a
% home with area cards, it is the list of Foundation.

ismsa_homeCentralList(Home, List) :-
    field(List, "base/fieldTypes/identifier", "ismsa_register_central-controls"),
    base_projectCardType(List, "ismsa/cardTypes/register"),
    ismsa_closestHome(List, Home).

% ismsa_homeAreaActivityList(Home, Area, List): the list "Activities" of the area card. While the
% button of the dashboard adds the area cards to an older programme, Foundation has no list yet.
% Then its list is the old list "Activities" of the home, which the button moves under Foundation
% (ismsa_centralListToMove in ismsa/calculations/homeStructure).

ismsa_homeAreaActivityList(Home, Area, List) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, Area, Card),
    ismsa_areaActivityList(Card, _),
    List = #min { L : ismsa_areaActivityList(Card, L) }.

ismsa_homeAreaActivityList(Home, "foundation", List) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, "foundation", Card),
    not ismsa_areaActivityList(Card, _),
    ismsa_homeCentralList(Home, _),
    List = #min { L : ismsa_homeCentralList(Home, L) }.

% ismsa_activityAreaCard(Activity, Card): the area card, or the area page, of the activity. An
% activity of a step belongs to the area of the step. An activity that is in no step belongs to
% the area card whose list "Activities" holds it.

ismsa_activityAreaCard(Activity, Card) :-
    ismsa_homeStepControl(Home, Group, Ordinal, Activity),
    ismsa_homeStepArea(Group, Ordinal, Area),
    ismsa_homeAreaCard(Home, Area, Card).

ismsa_activityAreaCard(Activity, Card) :-
    base_projectCardType(Activity, "ismsa/cardTypes/internalControl"),
    not ismsa_homeStepControl(_, _, _, Activity),
    parent(Activity, List),
    ismsa_areaActivityList(Card, List).

% ismsa_activityParent(Home, Activity, Parent): the activity of a step belongs under the card Parent
% (ismsa/calculations/homeStructure): the list "Activities" of its area card, or its area page in a
% home without area cards.

ismsa_activityParent(Home, Activity, List) :-
    ismsa_homeStepControl(Home, Group, Ordinal, Activity),
    ismsa_homeStepArea(Group, Ordinal, Area),
    ismsa_homeAreaActivityList(Home, Area, List).

ismsa_activityParent(Home, Activity, Page) :-
    ismsa_homeStepControl(Home, _, _, Activity),
    not ismsa_homeHasTopAreaCards(Home),
    ismsa_activityAreaCard(Activity, Page).

% A tile of the dashboard opens the area card of its area. A home without area cards or area pages
% keeps the earlier target: the first open activity of the area.

ismsa_homeAreaTarget(Home, Area, Card) :-
    ismsa_homeAreaProgress(Home, Area, _),
    ismsa_homeAreaCard(Home, Area, Card).

ismsa_homeAreaTarget(Home, Area, Control) :-
    ismsa_homeAreaControl(Home, Area, Control),
    not ismsa_homeAreaCard(Home, Area, _).

% ismsa_homeNeedsTopAreaCards(Home): a home with activities and without top area cards: an older
% home, or a home with the area pages of a development version before 1.17.0. The button of the
% dashboard adds the area cards on the home card (ismsa/templates/homeAreaPages) and moves the cards
% (ismsa/calculations/homeStructure). The rules of ismsa/calculations/homeRegisterOrder then put
% the area cards first. A home of the deprecated template does not change.

ismsa_homeNeedsTopAreaCards(Home) :-
    ismsa_newHome(Home),
    ismsa_homeStepControl(Home, _, _, _),
    ismsa_homeCentralList(Home, _),
    not ismsa_homeHasTopAreaCards(Home).

% The tree shows the value of the tile on the area card, so that the tree, the tile, and the row of
% ismsa/reports/dashboard show the same value. When the tile shows the text of an empty area, the
% tree shows no value. An area page shows the progress of the activities of its areas.

field(Card, "progress", Value) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, Area, Card),
    ismsa_homeAreaProgress(Home, Area, Value),
    not ismsa_homeAreaEmpty(Home, Area).

field(Card, "progress", Value) :-
    ismsa_homeAreaCard(Home, _, Card),
    not ismsa_homeHasTopAreaCards(Home),
    Total = #count { K : ismsa_homeAreaCard(Home, A, Card), ismsa_homeAreaStep(Home, A, K) },
    Total > 0,
    Done = #count { K : ismsa_homeAreaCard(Home, A, Card), ismsa_homeAreaStepDone(Home, A, K) },
    Value = 100 * Done / Total.

% The tree hides an area card of an area that has no activities in the home, for example the area
% Assets before the asset and risk management library is added.
%
% The rules read only whether the area has a step, and not its progress. The progress depends on
% the assessments and the content measures, and these depend on rules that skip hidden cards. A
% rule for hiddenInTreeView that reads the progress makes a cycle through hiddenInTreeView, and
% the calculation then takes minutes in a large project. The rules for the progress can read
% them.

ismsa_areaCardHasStep(Card) :-
    ismsa_homeAreaCardCandidate(Home, Area, Card),
    ismsa_homeAreaStep(Home, Area, _).

% An area card also holds documents and lists, and its list "Activities" can hold activities that
% are in no step. Such a card stays visible, so that the tree does not hide its content. The rules
% read only parent and the identifiers, so they make no cycle.

ismsa_areaCardHasContent(Card) :-
    ismsa_homeAreaCardCandidate(_, _, Card),
    parent(Child, Card),
    not ismsa_areaActivityList(Card, Child).

ismsa_areaCardHasContent(Card) :-
    ismsa_areaActivityList(Card, List),
    parent(_, List).

hiddenInTreeView(Card) :-
    ismsa_homeAreaCardCandidate(_, _, Card),
    not ismsa_areaCardHasStep(Card),
    not ismsa_areaCardHasContent(Card).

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
