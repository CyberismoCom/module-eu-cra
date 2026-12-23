%
% The CRA basics library of the ISMS home (ismsa/templates/moduleHome2)
%
% This calculation holds facts only. The rules that use them are in ismsa:
% ismsa/calculations/extensions (installation), ismsa/calculations/centralControls (the CRA
% guidance in the central controls), and ismsa/calculations/assessedComplianceRequirement
% (planned implementation and assessment).
%

% The central controls of the home show their CRA guidance when this module is installed.

ismsa_craGuidance.

%
% Installation
%
% The CRA requirements of the organisation go to the compliance register of the home. The
% part is offered only in a home with the control register of the new home, because the
% requirements need its central controls.
%

ismsa_installableExtension(
    "ismsa_register_compliance",
    "the CRA basics library",
    "eucra/templates/craOrganisationRequirements",
    "Add the CRA requirements of the organisation",
    "eucra_register_cra-organisation"
).

ismsa_libraryForNewHomes("eucra/templates/craOrganisationRequirements").

% The product portfolio: the register, and its control in the control register. The button creates
% the register on the home card, and then moves it under its area card (ismsa_listArea below).

ismsa_installableExtension(
    "ismsa_home",
    "the CRA basics library",
    "eucra/templates/craProductPortfolio",
    "Add the CRA product portfolio",
    "eucra_register_cra-portfolio"
).

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the CRA basics library",
    "eucra/templates/craPortfolioControl",
    "Add the activity for the CRA product portfolio",
    "eucra_control_analyse-product-portfolio"
).

ismsa_libraryForNewHomes("eucra/templates/craProductPortfolio").
ismsa_libraryForNewHomes("eucra/templates/craPortfolioControl").

ismsa_libraryRank("the CRA basics library", 6).

% The register goes under the area card Foundation, as its activity does. Its place is before
% Compliance requirements (90), which has the CRA requirements of the organisation. In a programme
% without area cards, the register stays on the home card, in the same order.

ismsa_listArea("eucra_register_cra-portfolio", "foundation").
ismsa_homeRegisterOrder("eucra_register_cra-portfolio", 88).

%
% The dashboard of the home (E9-D11 and E9-D12)
%
% The kick-off of the CRA work is a group of steps on the dashboard of the home, after the shared
% activities of ismsa (rank 20). The step is done when the control "Analyse the product portfolio for
% the CRA" is OK or out of scope. The group belongs to the area Foundation, as the shared activities
% of ismsa do. So the step counts in the tile "Foundation", and its activity goes under the area card
% Foundation. The rules are in ismsa/calculations/homeSteps.
%

ismsa_homeStepGroup("cra", 25, "Prepare for the CRA").

ismsa_homeStep("cra", 1, "eucra_control_analyse-product-portfolio", "Analyse the product portfolio for the CRA, and decide the scope of each product").

ismsa_homeStepGroupArea("cra", "foundation").

% The tile "CRA requirements" shows the share of the CRA requirements of the organisation in
% scope that are OK.

ismsa_homeRequirementsTile("eucra_register_cra-organisation", 10, "CRA requirements").

%
% The CRA question of the home
%
% A "yes" to the CRA question adds this library, and a "no" makes it not needed. The rules are
% in ismsa/calculations/libraryChoice. The coverage shows in the section "Libraries" of the
% home card.
%

ismsa_frameworkLibrary("cra", "the CRA basics library", "CRA basics").

ismsa_libraryCoverage("the CRA basics library",
    "The duties of the organisation under the CRA: the notifications of actively exploited vulnerabilities and severe incidents, the information to the users, the reports to the maintainers of components, the policy for coordinated vulnerability disclosure, the single point of contact, the records for ten years, and the cooperation with the market surveillance authorities. Each requirement links to the activities of the governance programme that implement it. The product portfolio shows the CRA scope, the supply chain role, and the product category of each product.",
    "The duties for each product, for example the risk assessment, the SBOM, the technical documentation, and the conformity assessment. Do them in the security projects of the EU CRA module. The portfolio has a button that creates a security project for a product in the CRA scope.").

%
% Planned implementation of the CRA requirements of the organisation
%
% ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier): the control implements
% the requirement. The controls are in the library "Security response and compliance basics"
% of ismsa. While a planned control is not in the home, the requirement stays open.
%

ismsa_plannedImplementation("eucra_organisation_art-14-1", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-14-1", "ismsa_control_contact-with-authorities").
ismsa_plannedImplementation("eucra_organisation_art-14-3", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-14-3", "ismsa_control_contact-with-authorities").
ismsa_plannedImplementation("eucra_organisation_art-14-8", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-13-6", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_annex-I-2-5", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_annex-I-2-6", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_art-13-17", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_art-13-13", "ismsa_control_protect-records").
ismsa_plannedImplementation("eucra_organisation_art-13-22", "ismsa_control_contact-with-authorities").
ismsa_plannedImplementation("eucra_organisation_portfolio", "eucra_control_analyse-product-portfolio").

%
% The control "Analyse the product portfolio for the CRA"
%
% It is a central control of this library. Its evidence is the register "CRA product portfolio"
% in the same home. The register is a secdeva register, so its assessment follows from the
% policy checks of its items (secdeva/calculations/registers): it is open while the register is
% empty, not OK while an item fails a policy check, and OK when every item is analysed. The
% policy checks of the items are in secdeva/calculations/portfolioItem.
%

ismsa_libraryControl("eucra_control_analyse-product-portfolio", "Analyse the product portfolio for the CRA", "the CRA basics library").

ismsa_centralEvidence(
    "eucra_control_analyse-product-portfolio",
    "eucra_register_cra-portfolio",
    "CRA product portfolio"
).

% The items of the register are the portfolio items under it.

secdeva_registerMember(Item, Register) :-
    field(Register, "base/fieldTypes/identifier", "eucra_register_cra-portfolio"),
    ancestor(Item, Register),
    secdeva_portfolioItem(Item).

% The CRA compliance score of a security project (E9-D13). The portfolio shows it for each item
% that has a project. The score is the progress of a card of the project that has the progress
% label "compliance-score" of ismsa and one of the identifiers below. The register "CRA
% requirements" (eucra/templates/craRequirements) is such a card. A project without the register,
% or in its guided set-up, has no score, and the portfolio shows "No CRA score yet". The register of
% a security project inside the project does not count, because it is the score of that project.
%
% eucra_craScoreCard(Identifier): the identifiers of the cards that hold the CRA score of a project

eucra_craScoreCard("eucra_register_cra-requirements").

eucra_projectScoreCard(Project, Card) :-
    link(Item, Project, "secdeva/linkTypes/developedIn"),
    secdeva_portfolioItem(Item),
    ancestor(Card, Project),
    field(Card, "base/fieldTypes/identifier", Identifier),
    eucra_craScoreCard(Identifier),
    field(Card, "ismsa/fieldTypes/progress", "compliance-score"),
    not eucra_scoreCardOfInnerProject(Project, Card).

% The two card types of a security project can be inside each other, so secdeva_closestProject,
% which looks at one card type at a time, is not enough here.

eucra_scoreProjectType("secdeva/cardTypes/project"; "secdeva/cardTypes/project2").

eucra_scoreCardOfInnerProject(Project, Card) :-
    link(Item, Project, "secdeva/linkTypes/developedIn"),
    secdeva_portfolioItem(Item),
    ancestor(Inner, Project),
    eucra_scoreProjectType(Type),
    base_projectCardType(Inner, Type),
    ancestor(Card, Inner),
    field(Card, "base/fieldTypes/identifier", Identifier),
    eucra_craScoreCard(Identifier).

% If a project has two such cards, the first card key is used.

eucra_projectCraScore(Project, Value) :-
    eucra_projectScoreCard(Project, _),
    Card = #min { C : eucra_projectScoreCard(Project, C) },
    field(Card, "base/fieldTypes/progress", Value).
