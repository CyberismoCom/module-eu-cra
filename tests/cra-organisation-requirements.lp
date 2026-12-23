% Run with: cyberismo calc run tests/cra-organisation-requirements.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The fixtures are in cardRoot, under "Test content". Both test homes were created on
% 2026-11-23 from ismsa/templates/moduleHome2 of ismsa 1.10.0 (PR #45 at dbd8a10). Since
% 2026-12-22 the tests run on the released ismsa 1.16.0:
%
% - Test home A (eucra_34n4guw9) has the library "Security response and compliance basics" and
%   the CRA requirements of the organisation. No evidence is created, so the central controls
%   are not OK.
% - Test home B (eucra_2lffm5ie) has only the CRA requirements of the organisation.
%
% The product portfolio (package 2, 2026-11-23). Both homes have the owner a@example.com, so that
% the controls do not fail the owner check.
%
% - Home A has the register "CRA product portfolio" with two analysed items (one in the CRA
%   scope, one out of it) and the control "Analyse the product portfolio for the CRA". The
%   register, the control, and the requirement eucra_organisation_portfolio are OK.
% - Home B has the same register with one item that is not analysed, and the same control. The
%   register, the control, and the requirement are not OK.
%
% The CRA question of the home (ismsa_frameworkLibrary/3, ismsa PR #45 at e174256):
%
% - Test home A answers "yes" to the CRA question.
% - Test home B has no answers.
% - Test home C (eucra_rmogranb) answers "no" and has no libraries. It is not one of the homes
%   above, so the requirement tests do not use it.

eucra_testHomeA(eucra_34n4guw9).
eucra_testHomeB(eucra_2lffm5ie).

eucra_testTemplate("eucra/templates/craOrganisationRequirements").

% The requirements of the template, with their planned controls

eucra_expectRequirement("eucra_organisation_art-14-1").
eucra_expectRequirement("eucra_organisation_art-14-3").
eucra_expectRequirement("eucra_organisation_art-14-8").
eucra_expectRequirement("eucra_organisation_art-13-6").
eucra_expectRequirement("eucra_organisation_annex-I-2-5").
eucra_expectRequirement("eucra_organisation_annex-I-2-6").
eucra_expectRequirement("eucra_organisation_art-13-17").
eucra_expectRequirement("eucra_organisation_art-13-13").
eucra_expectRequirement("eucra_organisation_art-13-22").
eucra_expectRequirement("eucra_organisation_portfolio").

eucra_testRequirementInHome(Home, Identifier, Requirement) :-
    base_projectCardType(Requirement, "ismsa/cardTypes/assessedComplianceRequirement"),
    field(Requirement, "base/fieldTypes/identifier", Identifier),
    ismsa_closestHome(Requirement, Home).

eucra_testAssessment(Requirement, Assessment, Explanation) :-
    field(Requirement, "base/fieldTypes/assessment", Assessment),
    field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

%
% General checks of the facts
%

result(("FAIL CRA guidance is off with eucra installed")) :-
    not ismsa_craGuidance.

result(("FAIL requirement without a planned control", Identifier)) :-
    eucra_expectRequirement(Identifier),
    not ismsa_plannedImplementation(Identifier, _).

result(("FAIL planned implementation of an unknown requirement", Identifier)) :-
    ismsa_plannedImplementation(Identifier, _),
    % Strings compare in character order, so this range holds the identifiers that start with
    % "eucra_" ("`" is the character after "_").
    Identifier >= "eucra_", Identifier < "eucra`",
    not eucra_expectRequirement(Identifier).

result(("FAIL planned control is not a control of an ismsa library", Control)) :-
    ismsa_plannedImplementation(Identifier, Control),
    eucra_expectRequirement(Identifier),
    not ismsa_libraryControl(Control, _, _).

result(("FAIL requirement missing from a home with the CRA requirements", Home, Identifier)) :-
    eucra_expectRequirement(Identifier),
    ismsa_libraryPartInstalled(Home, Template),
    eucra_testTemplate(Template),
    not eucra_testRequirementInHome(Home, Identifier, _).

%
% Installation
%

result(("FAIL CRA requirements not offered in a new home", Home)) :-
    eucra_testHomeB(Home),
    eucra_testTemplate(Template),
    not ismsa_libraryPart(Home, "the CRA basics library", Template, _).

result(("FAIL CRA requirements not installed", Home)) :-
    eucra_testHomeA(Home),
    eucra_testTemplate(Template),
    not ismsa_libraryPartInstalled(Home, Template).

result(("FAIL CRA requirements not installed", Home)) :-
    eucra_testHomeB(Home),
    eucra_testTemplate(Template),
    not ismsa_libraryPartInstalled(Home, Template).

result(("FAIL CRA requirements button target is not the compliance register", Home, Target)) :-
    eucra_testHomeA(Home),
    eucra_testTemplate(Template),
    ismsa_libraryPart(Home, _, Template, Target),
    not field(Target, "base/fieldTypes/identifier", "ismsa_register_compliance").

% The expected assessments (the values of E13-D2). In home A, the controls of the basics library
% have no evidence, so nothing that implements their requirements has started. In home B, those
% controls are not in the home, so their requirements have not started either, and the
% explanation names the missing control. The portfolio requirement differs (see the top of this
% file).

eucra_testNotStarted("The requirement is needed, but nothing that implements it has started yet").
eucra_testOk("The requirement is needed, and the linked implementation is acceptable").
eucra_testNotOk("The requirement is needed, but the linked implementation is not acceptable: Analyse the product portfolio for the CRA").

eucra_testExpectedAssessment("A", "eucra_organisation_portfolio", ("ok", E)) :- eucra_testOk(E).
eucra_testExpectedAssessment("B", "eucra_organisation_portfolio", ("notOk", E)) :- eucra_testNotOk(E).

eucra_testExpectedAssessment("A", Identifier, ("notStarted", E)) :-
    eucra_expectRequirement(Identifier),
    Identifier != "eucra_organisation_portfolio",
    eucra_testNotStarted(E).

% In home B, the explanation of a requirement depends on its controls. It must start with this
% text. Strings compare in character order, so the range below holds the texts that start with it.

eucra_testMissingPrefix("The requirement is needed, but the planned implementation", "The requirement is needed, but the planned implementatioo").

eucra_testExpectedAssessment("B", Identifier, ("notStarted", E)) :-
    eucra_expectRequirement(Identifier),
    Identifier != "eucra_organisation_portfolio",
    eucra_testRequirementInHome(Home, Identifier, Requirement),
    eucra_testHomeB(Home),
    eucra_testAssessment(Requirement, _, E),
    eucra_testMissingPrefix(From, To),
    E >= From, E < To.

%
% Home A: every planned control is in the home and linked to its requirement
%

result(("FAIL planned control not linked", Identifier, ControlIdentifier)) :-
    eucra_testHomeA(Home),
    eucra_testRequirementInHome(Home, Identifier, Requirement),
    ismsa_plannedImplementation(Identifier, ControlIdentifier),
    not eucra_testLinkedControl(Requirement, ControlIdentifier).

eucra_testLinkedControl(Requirement, ControlIdentifier) :-
    link(Control, Requirement, "ismsa/linkTypes/implements"),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier).

result(("FAIL wrong assessment in home A", Identifier, Assessment, Explanation)) :-
    eucra_testHomeA(Home),
    eucra_testRequirementInHome(Home, Identifier, Requirement),
    eucra_testAssessment(Requirement, Assessment, Explanation),
    not eucra_testExpectedAssessment("A", Identifier, (Assessment, Explanation)).

%
% Home B: the requirements stay open while the planned controls are not in the home
%

result(("FAIL wrong assessment in home B", Identifier, Assessment, Explanation)) :-
    eucra_testHomeB(Home),
    eucra_testRequirementInHome(Home, Identifier, Requirement),
    eucra_testAssessment(Requirement, Assessment, Explanation),
    not eucra_testExpectedAssessment("B", Identifier, (Assessment, Explanation)).

% Guards against tests that pass because they match nothing

eucra_testHome(Home) :- eucra_testHomeA(Home).
eucra_testHome(Home) :- eucra_testHomeB(Home).

result(("FAIL test home not found", Home)) :-
    eucra_testHome(Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

result(("FAIL wrong number of CRA requirements in a test home", Home, N)) :-
    eucra_testHome(Home),
    N = #count { Identifier : eucra_testRequirementInHome(Home, Identifier, _), eucra_expectRequirement(Identifier) },
    N != 10.

result(("FAIL requirement without an assessment", Identifier)) :-
    eucra_testRequirementInHome(_, Identifier, Requirement),
    eucra_expectRequirement(Identifier),
    not eucra_testAssessment(Requirement, _, _).

% The register of the CRA requirements shows the compliance score.

result(("FAIL register without the compliance score", Home)) :-
    eucra_testHomeA(Home),
    field(Register, "base/fieldTypes/identifier", "eucra_register_cra-organisation"),
    ismsa_closestHome(Register, Home),
    not field(Register, "ismsa/fieldTypes/progress", "compliance-score").

%
% The CRA question adds the CRA basics library
%

eucra_testHomeC(eucra_rmogranb).

eucra_testLibrary("the CRA basics library").

result(("FAIL test home C not found", Home)) :-
    eucra_testHomeC(Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

result(("FAIL the library is not a choice library of the CRA question")) :-
    eucra_testLibrary(Library),
    not ismsa_choiceLibrary(Library, "CRA basics").

result(("FAIL the CRA question does not add the library")) :-
    eucra_testLibrary(Library),
    not ismsa_questionAdds("cra", Library, _).

result(("FAIL another question adds the library", Question)) :-
    eucra_testLibrary(Library),
    ismsa_questionAdds(Question, Library, _),
    Question != "cra".

result(("FAIL the library has no coverage")) :-
    eucra_testLibrary(Library),
    not ismsa_libraryCoverage(Library, _, _).

% Home A: "yes", and the library is in the home.

result(("FAIL library not required in home A", Home)) :-
    eucra_testHomeA(Home),
    eucra_testLibrary(Library),
    not ismsa_libraryRequirement(Home, Library, "the CRA applies").

result(("FAIL library not added in home A", Home)) :-
    eucra_testHomeA(Home),
    eucra_testLibrary(Library),
    not ismsa_libraryAdded(Home, Library).

% Home B: no answer, so the library is neither required nor not needed.

result(("FAIL library decided in home B without an answer", Home)) :-
    eucra_testHomeB(Home),
    eucra_testLibrary(Library),
    ismsa_libraryRequired(Home, Library).

result(("FAIL library decided in home B without an answer", Home)) :-
    eucra_testHomeB(Home),
    eucra_testLibrary(Library),
    ismsa_libraryNotNeeded(Home, Library, _).

% Home C: "no", so the library is not needed.

result(("FAIL library not marked as not needed in home C", Home)) :-
    eucra_testHomeC(Home),
    eucra_testLibrary(Library),
    not ismsa_libraryNotNeeded(Home, Library, "The CRA does not apply.").

result(("FAIL library required in home C", Home)) :-
    eucra_testHomeC(Home),
    eucra_testLibrary(Library),
    ismsa_libraryRequired(Home, Library).

%
% The product portfolio
%

eucra_testPortfolioTemplate("eucra/templates/craProductPortfolio").
eucra_testPortfolioTemplate("eucra/templates/craPortfolioControl").

result(("FAIL portfolio part not installed", Home, Template)) :-
    eucra_testHome(Home),
    eucra_testPortfolioTemplate(Template),
    not ismsa_libraryPartInstalled(Home, Template).

result(("FAIL portfolio part in the wrong place", Home, Template, Target)) :-
    eucra_testHomeA(Home),
    ismsa_libraryPart(Home, _, Template, Target),
    eucra_testPortfolioTemplate(Template),
    eucra_testPartTarget(Template, Expected),
    not field(Target, "base/fieldTypes/identifier", Expected).

eucra_testPartTarget("eucra/templates/craProductPortfolio", "ismsa_home").
eucra_testPartTarget("eucra/templates/craPortfolioControl", "ismsa_register_central-controls").

eucra_testPortfolio(Home, Register) :-
    eucra_testHome(Home),
    field(Register, "base/fieldTypes/identifier", "eucra_register_cra-portfolio"),
    ismsa_closestHome(Register, Home).

eucra_testPortfolioControl(Home, Control) :-
    eucra_testHome(Home),
    field(Control, "base/fieldTypes/identifier", "eucra_control_analyse-product-portfolio"),
    ismsa_closestHome(Control, Home).

result(("FAIL portfolio register not found", Home)) :-
    eucra_testHome(Home),
    not eucra_testPortfolio(Home, _).

result(("FAIL portfolio control not found", Home)) :-
    eucra_testHome(Home),
    not eucra_testPortfolioControl(Home, _).

% The items of the register

eucra_testExpectedItems(eucra_34n4guw9, 2).
eucra_testExpectedItems(eucra_2lffm5ie, 1).

result(("FAIL wrong number of items in the portfolio register", Home, N)) :-
    eucra_testPortfolio(Home, Register),
    eucra_testExpectedItems(Home, Expected),
    N = #count { Item : secdeva_registerMember(Item, Register) },
    N != Expected.

% The register is the evidence of the control in the same home

result(("FAIL portfolio register is not the evidence of the control", Home)) :-
    eucra_testPortfolio(Home, Register),
    eucra_testPortfolioControl(Home, Control),
    not link(Register, Control, "ismsa/linkTypes/evidences").

result(("FAIL evidence link across homes", Register, Control)) :-
    eucra_testPortfolio(Home1, Register),
    eucra_testPortfolioControl(Home2, Control),
    Home1 != Home2,
    link(Register, Control, "ismsa/linkTypes/evidences").

% The assessments of the register and the control

eucra_testExpectedPortfolio(eucra_34n4guw9, "ok", "ok", "The activity is needed, and there is valid evidence").
eucra_testExpectedPortfolio(eucra_2lffm5ie, "notOk", "notOk", "The activity is needed, but the linked evidence needs attention").

result(("FAIL wrong assessment of the portfolio register", Home, Assessment)) :-
    eucra_testPortfolio(Home, Register),
    eucra_testExpectedPortfolio(Home, Expected, _, _),
    field(Register, "base/fieldTypes/assessment", Assessment),
    Assessment != Expected.

result(("FAIL portfolio register without an assessment", Home)) :-
    eucra_testPortfolio(Home, Register),
    not field(Register, "base/fieldTypes/assessment", _).

result(("FAIL wrong assessment of the portfolio control", Home, Assessment, Explanation)) :-
    eucra_testPortfolioControl(Home, Control),
    eucra_testExpectedPortfolio(Home, _, ExpectedAssessment, ExpectedExplanation),
    eucra_testAssessment(Control, Assessment, Explanation),
    (Assessment, Explanation) != (ExpectedAssessment, ExpectedExplanation).

result(("FAIL portfolio control without an assessment", Home)) :-
    eucra_testPortfolioControl(Home, Control),
    not eucra_testAssessment(Control, _, _).

%
% The dashboard of the home (E9-D11 and E9-D12)
%

% The CRA step is in both homes, and its control is the portfolio control of the home. The control
% is OK in home A, so the step is done. It is not OK in home B, so the step is open.

result(("FAIL CRA step has the wrong control", Home)) :-
    eucra_testPortfolioControl(Home, Control),
    not ismsa_homeStepControl(Home, "cra", 1, Control).

result(("FAIL CRA step not done in home A")) :-
    eucra_testHomeA(Home),
    not ismsa_homeStepDone(Home, "cra", 1).

result(("FAIL CRA step not open in home B")) :-
    eucra_testHomeB(Home),
    not ismsa_homeStepOpen(Home, "cra", 1).

% The CRA steps come after the central controls and before the assets.

result(("FAIL CRA steps in the wrong place", Rank)) :-
    ismsa_homeStepGroup("cra", Rank, _),
    ismsa_homeStepGroup("central", Central, _),
    Rank <= Central.

result(("FAIL CRA steps in the wrong place", Rank)) :-
    ismsa_homeStepGroup("cra", Rank, _),
    ismsa_homeStepGroup("assets", Assets, _),
    Rank >= Assets.

% The step counts in the tile "Foundation", and in no other tile.

result(("FAIL CRA step not in the foundation tile", Home)) :-
    eucra_testHome(Home),
    not eucra_testCraStepArea(Home, "foundation").

result(("FAIL CRA step in another tile", Home, Area)) :-
    eucra_testCraStepArea(Home, Area),
    Area != "foundation".

eucra_testCraStepArea(Home, Area) :-
    eucra_testHome(Home),
    ismsa_homeStepKey("cra", 1, Key),
    ismsa_homeAreaStep(Home, Area, Key).

% The area of the CRA group is one of the areas of ismsa, so the dashboard shows its tile.

result(("FAIL CRA group in an unknown area", Area)) :-
    ismsa_homeStepGroupArea("cra", Area),
    not ismsa_area(Area, _, _).

% The tile "CRA requirements": in home A, 1 of the 10 requirements is OK, and in home B none.

eucra_testExpectedTile(eucra_34n4guw9, 10).
eucra_testExpectedTile(eucra_2lffm5ie, 0).

result(("FAIL wrong CRA requirements tile", Home, Value)) :-
    eucra_testExpectedTile(Home, Expected),
    ismsa_homeRequirementsProgress(Home, "eucra_register_cra-organisation", Value),
    Value != Expected.

result(("FAIL CRA requirements tile missing", Home)) :-
    eucra_testExpectedTile(Home, _),
    not ismsa_homeRequirementsProgress(Home, "eucra_register_cra-organisation", _).

result(("FAIL CRA requirements tile in home C")) :-
    eucra_testHomeC(Home),
    ismsa_homeRequirementsProgress(Home, "eucra_register_cra-organisation", _).

%
% The CRA compliance score of a project (E9-D13)
%
% The test adds the facts of three portfolio items here, so that the items of the test homes do not
% change. One item has the real "CRA test project", with the register "CRA requirements"
% (eucra/templates/craRequirements). The other two have projects that exist only in this test: one
% with a score card that shows 40, and one without.

secdeva_portfolioItem(eucra_testItemReal).
link(eucra_testItemReal, eucra_9fjvpzlc, "secdeva/linkTypes/developedIn").

result(("FAIL no CRA score for the project with the CRA requirements")) :-
    not eucra_projectCraScore(eucra_9fjvpzlc, _).

result(("FAIL the CRA score is not the score of the register", Value)) :-
    eucra_projectCraScore(eucra_9fjvpzlc, Value),
    not ismsa_scoreProjectWork(eucra_hmaj4gsb, Value).

secdeva_portfolioItem(eucra_testItemScored).
secdeva_portfolioItem(eucra_testItemNotScored).
link(eucra_testItemScored, eucra_testProjectScored, "secdeva/linkTypes/developedIn").
link(eucra_testItemNotScored, eucra_testProjectNotScored, "secdeva/linkTypes/developedIn").
ancestor(eucra_testScoreCard, eucra_testProjectScored).
field(eucra_testScoreCard, "base/fieldTypes/identifier", "eucra_register_cra-requirements").
field(eucra_testScoreCard, "ismsa/fieldTypes/progress", "compliance-score").
field(eucra_testScoreCard, "base/fieldTypes/progress", 40).

% A card with the identifier but without the label of the compliance score does not count.

ancestor(eucra_testOtherCard, eucra_testProjectNotScored).
field(eucra_testOtherCard, "base/fieldTypes/identifier", "eucra_register_cra-requirements").
field(eucra_testOtherCard, "base/fieldTypes/progress", 70).

result(("FAIL wrong project score", Value)) :-
    eucra_projectCraScore(eucra_testProjectScored, Value),
    Value != 40.

result(("FAIL project score missing")) :-
    not eucra_projectCraScore(eucra_testProjectScored, _).

result(("FAIL score without a compliance score card", Value)) :-
    eucra_projectCraScore(eucra_testProjectNotScored, Value).

% A security project inside another project has its own score. The score does not count for the
% project above it. The outer project and the project inside it can have different card types,
% because the older card type of the project still works. The key of the inner score card comes
% first in the order of the keys, so a wrong rule would also pick it in place of the card of the
% outer project.
%
% eucra_testNesting(Outer, OuterType, Inner, InnerType, InnerCard)

eucra_testNesting(eucra_testOuterA, "project2", eucra_testInnerA, "project2", eucra_testInnerCardA).
eucra_testNesting(eucra_testOuterB, "project", eucra_testInnerB, "project2", eucra_testInnerCardB).
eucra_testNesting(eucra_testOuterC, "project2", eucra_testInnerC, "project", eucra_testInnerCardC).
eucra_testNesting(eucra_testOuterD, "project2", eucra_testInnerD, "project2", eucra_testInnerCardD).

base_projectCardType(Outer, @concatenate("secdeva/cardTypes/", Type)) :- eucra_testNesting(Outer, Type, _, _, _).
base_projectCardType(Inner, @concatenate("secdeva/cardTypes/", Type)) :- eucra_testNesting(_, _, Inner, Type, _).
ancestor(Inner, Outer) :- eucra_testNesting(Outer, _, Inner, _, _).
ancestor(Card, Outer) :- eucra_testNesting(Outer, _, _, _, Card).
ancestor(Card, Inner) :- eucra_testNesting(_, _, Inner, _, Card).
field(Card, "base/fieldTypes/identifier", "eucra_register_cra-requirements") :- eucra_testNesting(_, _, _, _, Card).
field(Card, "ismsa/fieldTypes/progress", "compliance-score") :- eucra_testNesting(_, _, _, _, Card).
field(Card, "base/fieldTypes/progress", 25) :- eucra_testNesting(_, _, _, _, Card).

secdeva_portfolioItem((eucra_testItem, Project)) :- eucra_testNesting(Project, _, _, _, _).
secdeva_portfolioItem((eucra_testItem, Project)) :- eucra_testNesting(_, _, Project, _, _).
link((eucra_testItem, Project), Project, "secdeva/linkTypes/developedIn") :-
    secdeva_portfolioItem((eucra_testItem, Project)).

% The outer project D has its own score card.

ancestor(eucra_testOwnCardD, eucra_testOuterD).
field(eucra_testOwnCardD, "base/fieldTypes/identifier", "eucra_register_cra-requirements").
field(eucra_testOwnCardD, "ismsa/fieldTypes/progress", "compliance-score").
field(eucra_testOwnCardD, "base/fieldTypes/progress", 60).

result(("FAIL the inner project has not its own CRA score", Inner)) :-
    eucra_testNesting(_, _, Inner, _, _),
    not eucra_projectCraScore(Inner, 25).

result(("FAIL the outer project has the CRA score of the project inside it", Outer, Value)) :-
    eucra_testNesting(Outer, _, _, _, _),
    eucra_projectCraScore(Outer, Value),
    Value != 60.

result(("FAIL the outer project has not its own CRA score")) :-
    not eucra_projectCraScore(eucra_testOuterD, 60).

result(("FAIL a project has a CRA score", Project, Value)) :-
    eucra_projectCraScore(Project, Value),
    not eucra_testNesting(_, _, Project, _, _),
    Project != eucra_testOuterD,
    Project != eucra_testProjectScored,
    Project != eucra_9fjvpzlc.
