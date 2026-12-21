%* Assertion tests for the CRA requirements and the CRA compliance score

Run from the project root:

    cyberismo calc run tests/cra-compliance.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are under "Test content" > "CRA test home" > "CRA test project":
a development project (project2) inside an ISMS home with the security response
and compliance controls. The project has the template "CRA requirements" under
its compliance register, and the eucra activities of design2 and
implementation2. It does not have the secure development library. Three
requirements have changes:
- Article 19 (1) is out of scope, with a justification.
- Article 13 (10) is "Not needed", as the rule on creation leaves it.
- Article 13 (11) has no mapping. The team linked a closed task to it with
  "implements".

The tests cover:
- the mapping facts: each requirement and each implementation exists in a
  template, and each item of the template has the identifier of the old
  template,
- the items left out of the template,
- the links inside the project, and to the central controls of the home,
- a mapped control that is missing from the project,
- an item without a mapping,
- out of scope, and an item that is OK from a card that the team linked,
- the score on the CRA requirements card,
- the create buttons for the planned evidence of the eucra activities,
- the name and the templates of the EU CRA library,
- the CRA question of the guided set-up and the library that a yes requires,
- the automatic link to the only governance programme of the workspace,
- the requirements that are not needed by default (Article 13 (10)).

For the last item, "Test content" also has a project at the root of the
workspace, outside "CRA test home", and a project inside it. The workspace has
exactly one governance programme.
*%

eucra_test_fail(Text) :- not eucra_test_ok(Text), eucra_test(Text).
result((fail, Text)) :- eucra_test_fail(Text).

eucra_test_templateCard(Template, Card) :-
    templateCard(Card),
    ancestor(Card, Template),
    Template = "eucra/templates/craRequirements".

eucra_test_templateIdentifier(Identifier) :-
    templateCard(Card),
    field(Card, "base/fieldTypes/identifier", Identifier).

% Fixtures

eucra_test_project(Project) :-
    base_projectCardType(Project, "secdeva/cardTypes/project2"),
    field(Project, "title", "CRA test project").

eucra_test_requirement(Identifier, Card) :-
    eucra_test_project(Project),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement"),
    secdeva_closestProject(Card, Project),
    field(Card, "base/fieldTypes/identifier", Identifier).

eucra_test_assessment(Identifier, Assessment) :-
    eucra_test_requirement(Identifier, Card),
    field(Card, "base/fieldTypes/assessment", Assessment).

eucra_test_linked(Identifier, ImplementationIdentifier) :-
    eucra_test_requirement(Identifier, Card),
    link(Implementation, Card, "ismsa/linkTypes/implements"),
    field(Implementation, "base/fieldTypes/identifier", ImplementationIdentifier).

eucra_test_scoreCard(Card) :-
    eucra_test_project(Project),
    field(Card, "base/fieldTypes/identifier", "eucra_register_cra-requirements"),
    secdeva_closestProject(Card, Project).

% 1. Each mapping fact names a requirement of the template and an
% implementation of a template.

eucra_test("1 every mapped requirement is in the template").
eucra_test_badRequirement(Requirement) :-
    secdeva_implements(_, Requirement, _),
    eucra_test_inOld(Requirement),
    not eucra_test_templateRequirement(Requirement).
eucra_test_templateRequirement(Identifier) :-
    eucra_test_templateCard(_, Card),
    field(Card, "cardType", "ismsa/cardTypes/assessedComplianceRequirement"),
    field(Card, "base/fieldTypes/identifier", Identifier).
eucra_test_ok("1 every mapped requirement is in the template") :-
    not eucra_test_badRequirement(_).

eucra_test("2 every mapped implementation is in a template").
eucra_test_badImplementation(Implementation) :-
    secdeva_implements(Implementation, Requirement, _),
    eucra_test_templateRequirement(Requirement),
    not eucra_test_templateIdentifier(Implementation).
eucra_test_ok("2 every mapped implementation is in a template") :-
    not eucra_test_badImplementation(_).

% 2. The template keeps the identifiers of the old template and leaves out the
% items that do not oblige the manufacturer.

eucra_test("3 the template has 71 requirements").
eucra_test_ok("3 the template has 71 requirements") :-
    71 = #count { Card : eucra_test_templateCard(_, Card),
                         field(Card, "cardType", "ismsa/cardTypes/assessedComplianceRequirement") }.

eucra_test("4 each requirement of the template is in the old template").
eucra_test_notInOld(Identifier) :-
    eucra_test_templateRequirement(Identifier),
    not eucra_test_inOld(Identifier).
eucra_test_inOld(Identifier) :-
    templateCard(Card),
    ancestor(Card, "eucra/templates/compliance"),
    field(Card, "base/fieldTypes/identifier", Identifier).
eucra_test_ok("4 each requirement of the template is in the old template") :-
    not eucra_test_notInOld(_).

eucra_test("5 voluntary reporting (Article 15) is left out").
eucra_test_ok("5 voluntary reporting (Article 15) is left out") :-
    not eucra_test_templateRequirement("eucra_compliance-requirement_article-15-1").

% 3. Links inside the project, and to the central controls of the home

eucra_test("6 Article 13 (2) is linked to the risk control of the project").
eucra_test_ok("6 Article 13 (2) is linked to the risk control of the project") :-
    eucra_test_linked("eucra_compliance-requirement_article-13-2", "secdeva_control_high-level-risks").

eucra_test("7 Annex I Part II (5) is linked to the central control of the home").
eucra_test_ok("7 Annex I Part II (5) is linked to the central control of the home") :-
    eucra_test_requirement("eucra_compliance-requirement_annex-I-2-5", Card),
    link(Control, Card, "ismsa/linkTypes/implements"),
    field(Control, "base/fieldTypes/identifier", "ismsa_control_receive-security-issue-notifications"),
    not secdeva_closestProject(Control, _).

eucra_test("8 Article 13 (8) is linked to the eucra support period activity").
eucra_test_ok("8 Article 13 (8) is linked to the eucra support period activity") :-
    eucra_test_linked("eucra_compliance-requirement_article-13-8", "eucra_control_support-period").

% 4. A mapped control that the project does not have: the secure development
% library is not added, so "Review product documentation" is missing.

eucra_test("9 Article 13 (18) is not started, because its control is missing").
eucra_test_ok("9 Article 13 (18) is not started, because its control is missing") :-
    eucra_test_requirement("eucra_compliance-requirement_article-13-18", Card),
    ismsa_missingImplementation(Card, "secdeva_control_product-documentation-review"),
    eucra_test_assessment("eucra_compliance-requirement_article-13-18", "notStarted").

eucra_test("10 a central control in the home is not missing").
eucra_test_ok("10 a central control in the home is not missing") :-
    eucra_test_requirement("eucra_compliance-requirement_annex-I-2-5", Card),
    not ismsa_missingImplementation(Card, _).

% 5. An item without a mapping

eucra_test("11 Article 28 has nothing linked").
eucra_test_ok("11 Article 28 has nothing linked") :-
    eucra_test_requirement("eucra_compliance-requirement_article-28", Card),
    not link(_, Card, "ismsa/linkTypes/implements"),
    eucra_test_assessment("eucra_compliance-requirement_article-28", "notStarted").

% 6. Out of scope, and OK from a card that the team linked

eucra_test("12 Article 19 (1) is not applicable").
eucra_test_ok("12 Article 19 (1) is not applicable") :-
    eucra_test_assessment("eucra_compliance-requirement_article-19-1", "notApplicable").

eucra_test("13 Article 13 (11) is OK from the closed task").
eucra_test_ok("13 Article 13 (11) is OK from the closed task") :-
    eucra_test_assessment("eucra_compliance-requirement_article-13-11", "ok").

% 7. The score: the share of the requirements in scope that are OK

eucra_test("14 each requirement of the project has one assessment").
eucra_test_ok("14 each requirement of the project has one assessment") :-
    71 = #count { Card : eucra_test_requirement(_, Card), field(Card, "base/fieldTypes/assessment", _) },
    not eucra_test_twoAssessments.
eucra_test_twoAssessments :-
    eucra_test_requirement(_, Card),
    field(Card, "base/fieldTypes/assessment", A),
    field(Card, "base/fieldTypes/assessment", B),
    A != B.

eucra_test("15 the score is the share of OK requirements in scope").
eucra_test_ok("15 the score is the share of OK requirements in scope") :-
    eucra_test_scoreCard(Card),
    InScope = #count { R : eucra_test_requirement(_, R), ismsa_assessedRequirementInScope(R) },
    Ok = #count { R : eucra_test_requirement(_, R), ismsa_assessedRequirementInScope(R),
                      field(R, "base/fieldTypes/assessment", "ok") },
    InScope = 69,
    Ok >= 1,
    field(Card, "base/fieldTypes/progress", 100 * Ok / InScope).

% 8. Create buttons for the planned evidence of the eucra activities

eucra_test_activity("eucra_control_support-period", "eucra_document_support-period").
eucra_test_activity("eucra_control_technical-documentation-review", "eucra_review_technical-documentation").
eucra_test_activity("eucra_control_obligations-of-importers", "eucra_review_imported-products").
eucra_test_activity("eucra_control_obligations-of-distributors", "eucra_review_distributed-products").

eucra_test_projectActivity(Identifier, Control) :-
    eucra_test_activity(Identifier, _),
    field(Control, "base/fieldTypes/identifier", Identifier),
    secdeva_activity(Control),
    not templateCard(Control).

eucra_test_activityButton(Identifier) :-
    eucra_test_activity(Identifier, Evidence),
    eucra_test_projectActivity(Identifier, Control),
    secdeva_activityCreate(Control, Evidence, _, _, Phase),
    secdeva_closestProject(Control, Project),
    secdeva_closestProject(Phase, Project).

eucra_test("16 each eucra activity of the project has a create button for its evidence").
eucra_test_ok("16 each eucra activity of the project has a create button for its evidence") :-
    4 = #count { Identifier : eucra_test_activityButton(Identifier) }.

eucra_test_templateGivesEvidence(Evidence) :-
    eucra_test_activity(_, Evidence),
    secdeva_evidenceTemplate(Evidence, Template, _, _),
    templateCard(Card),
    ancestor(Card, Template),
    field(Card, "base/fieldTypes/identifier", Evidence).

eucra_test("17 each evidence template creates a card with the planned identifier").
eucra_test_ok("17 each evidence template creates a card with the planned identifier") :-
    4 = #count { Evidence : eucra_test_templateGivesEvidence(Evidence) }.

% 9. The EU CRA library

eucra_test("18 the EU CRA library has its name and not the deprecated template").
eucra_test_ok("18 the EU CRA library has its name and not the deprecated template") :-
    3 = #count { Template : secdeva_installableExtension(_, "the EU CRA library", Template, _) },
    not secdeva_installableExtension(_, _, "eucra/templates/essentialRequirements", _).

% 10. The question of the guided set-up
%
% The fixture project answers "yes". Two projects of facts only answer "yes"
% and "no". They have no registers, so no button can add the library.

field(Project, "secdeva/fieldTypes/projectCra", "yes") :- eucra_test_project(Project).

base_projectCardType(eucra_test_craYes, "secdeva/cardTypes/project2").
base_projectCardType(eucra_test_craNo, "secdeva/cardTypes/project2").
field(eucra_test_craYes, "secdeva/fieldTypes/projectCra", "yes").
field(eucra_test_craNo, "secdeva/fieldTypes/projectCra", "no").

eucra_test("19 the set-up asks the CRA question second, and a yes adds the EU CRA library").
eucra_test_ok("19 the set-up asks the CRA question second, and a yes adds the EU CRA library") :-
    secdeva_projectQuestion(2, "secdeva/fieldTypes/projectCra", "Must the product meet the EU Cyber Resilience Act (CRA)?"),
    1 = #count { Ordinal : secdeva_projectQuestion(Ordinal, "secdeva/fieldTypes/projectCra", _) },
    secdeva_projectQuestionAdds("secdeva/fieldTypes/projectCra", "the EU CRA library"),
    1 = #count { Library : secdeva_projectQuestionAdds("secdeva/fieldTypes/projectCra", Library) },
    secdeva_installableExtension(_, "the EU CRA library", _, _).

eucra_test("20 a yes requires the EU CRA library, and a no does not").
eucra_test_ok("20 a yes requires the EU CRA library, and a no does not") :-
    secdeva_projectLibraryRequired(eucra_test_craYes, "the EU CRA library"),
    not secdeva_projectLibraryRequired(eucra_test_craNo, "the EU CRA library").

eucra_test("21 a project that answers yes and has no registers misses the library").
eucra_test_ok("21 a project that answers yes and has no registers misses the library") :-
    secdeva_projectLibraryMissing(eucra_test_craYes),
    not secdeva_projectLibraryMissing(eucra_test_craNo).

eucra_test("22 the fixture project answers yes and has the whole EU CRA library").
eucra_test_ok("22 the fixture project answers yes and has the whole EU CRA library") :-
    eucra_test_project(Project),
    secdeva_projectQuestionAnswered(Project, "secdeva/fieldTypes/projectCra"),
    secdeva_projectLibraryRequired(Project, "the EU CRA library"),
    not secdeva_projectLibraryPartToAdd(Project, "eucra/templates/design2", _),
    not secdeva_projectLibraryPartToAdd(Project, "eucra/templates/implementation2", _).

% A yes also adds the CRA requirements, with the CRA compliance score.

eucra_test("23 the CRA requirements are a part of the EU CRA library").
eucra_test_ok("23 the CRA requirements are a part of the EU CRA library") :-
    secdeva_installableExtension("secdeva_register_compliance-controls", "the EU CRA library", "eucra/templates/craRequirements", _),
    eucra_test_project(Project),
    secdeva_projectHasLibraryPart(Project, "the EU CRA library"),
    secdeva_extensionAdded(Project, "eucra/templates/craRequirements").

% 11. The automatic link to the only governance programme (secdeva/calculations/projectProgramme)

eucra_test_programmeProject(Title, Project) :-
    Title = ("Programme test: project at the root of the workspace"; "Programme test: project inside a project at the root"),
    base_projectCardType(Project, "secdeva/cardTypes/project2"),
    field(Project, "title", Title).

eucra_test_home(Home) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "title", "CRA test home").

eucra_test("E21-1 the project at the root is governed by the only programme").
eucra_test_ok("E21-1 the project at the root is governed by the only programme") :-
    eucra_test_programmeProject("Programme test: project at the root of the workspace", Project),
    eucra_test_home(Home),
    link(Project, Home, "ismsa/linkTypes/governedBy"),
    ismsa_programmeOf(Project, Home).

eucra_test("E21-2 a project inside another project gets no link, and finds the programme through the project above it").
eucra_test_ok("E21-2 a project inside another project gets no link, and finds the programme through the project above it") :-
    eucra_test_programmeProject("Programme test: project inside a project at the root", Project),
    eucra_test_home(Home),
    not link(Project, _, "ismsa/linkTypes/governedBy"),
    ismsa_programmeOf(Project, Home).

eucra_test("E21-3 a project inside the programme gets no link").
eucra_test_ok("E21-3 a project inside the programme gets no link") :-
    eucra_test_project(Project),
    eucra_test_home(Home),
    not link(Project, _, "ismsa/linkTypes/governedBy"),
    ismsa_programmeOf(Project, Home).

eucra_test("E21-4 the linked project has no policy failure and no notification about the programme").
eucra_test_ok("E21-4 the linked project has no policy failure and no notification about the programme") :-
    eucra_test_programmeProject("Programme test: project at the root of the workspace", Project),
    not base_policyCheckFailure(Project, "Governance programme", _, _),
    not notification(Project, "Governance programme", _, _).

% The requirements that are not needed by default

eucra_test("24 Article 13 (10) is in the template with a justification").
eucra_test_ok("24 Article 13 (10) is in the template with a justification") :-
    eucra_test_templateCard(_, Card),
    field(Card, "base/fieldTypes/identifier", "eucra_compliance-requirement_article-13-10"),
    field(Card, "base/fieldTypes/justification", _).

eucra_test("25 a new Article 13 (10) card is marked as not needed, and a new Article 13 (9) card is not").
eucra_test_ok("25 a new Article 13 (10) card is marked as not needed, and a new Article 13 (9) card is not") :-
    eucra_test_templateCard(_, Card),
    field(Card, "base/fieldTypes/identifier", "eucra_compliance-requirement_article-13-10"),
    onTransitionExecuteTransition(Card, "Create", Card, "Mark as not needed"),
    eucra_test_templateCard(_, Other),
    field(Other, "base/fieldTypes/identifier", "eucra_compliance-requirement_article-13-9"),
    not onTransitionExecuteTransition(Other, "Create", Other, "Mark as not needed").

eucra_test("26 Article 13 (10) is not applicable in the project").
eucra_test_ok("26 Article 13 (10) is not applicable in the project") :-
    eucra_test_assessment("eucra_compliance-requirement_article-13-10", "notApplicable").
