%
% The places of the registers in a project2
%
% All registers of a project2 are under the card "Registers" (E18-D19), because
% most of them are used in more than one phase. Each phase page shows the
% registers that the phase uses (E18-D20), so that the user does the work of a
% phase from its page. The tree shows the registers in the order in which the
% lifecycle first uses them.
%

%
% The registers of each phase
%
% secdeva_registerPhase(RegisterIdentifier, PhaseIdentifier, Order): the phase
% uses the register. The phase page shows its registers in the order of Order
% (secdeva/reports/phase2). An extension module can show its own register,
% or a register of secdeva, on a phase page with a fact of its own.
%
% secdeva_registerPhaseText(RegisterIdentifier, PhaseIdentifier, Text): what the
% register is for in the phase. A register without a text shows only its title.
%
% secdeva_registerCreate(RegisterIdentifier, Template, ButtonLabel): the phase
% page shows a button that creates a card from the template in the register.
% Registers whose cards have several card types or go into groups, such as
% Assets and Solution structure, have no button: their register page has the
% buttons.
%

secdeva_registerPhase("secdeva_register_compliance-controls", "secdeva_phase_foundation", 10).

secdeva_registerPhase("secdeva_register_assets", "secdeva_phase_design", 10).
secdeva_registerPhase("secdeva_register_solution-structure", "secdeva_phase_design", 20).
secdeva_registerPhase("secdeva_register_technology-assessments", "secdeva_phase_design", 30).
secdeva_registerPhase("secdeva_register_risks", "secdeva_phase_design", 40).
secdeva_registerPhase("secdeva_register_security-requirements", "secdeva_phase_design", 50).
secdeva_registerPhase("secdeva_register_decisions", "secdeva_phase_design", 60).

secdeva_registerPhase("secdeva_register_security-issues", "secdeva_phase_implementation", 10).
secdeva_registerPhase("secdeva_register_solution-structure", "secdeva_phase_implementation", 20).
secdeva_registerPhase("secdeva_register_decisions", "secdeva_phase_implementation", 30).

secdeva_registerPhase("secdeva_register_security-requirements", "secdeva_phase_verification", 10).
secdeva_registerPhase("secdeva_register_risks", "secdeva_phase_verification", 20).
secdeva_registerPhase("secdeva_register_security-issues", "secdeva_phase_verification", 30).

secdeva_registerPhase("secdeva_register_security-issues", "secdeva_phase_releases", 10).
secdeva_registerPhase("secdeva_register_compliance-controls", "secdeva_phase_releases", 20).
secdeva_registerPhase("secdeva_register_solution-structure", "secdeva_phase_releases", 30).

secdeva_registerPhase("secdeva_register_solution-structure", "secdeva_phase_operations", 10).
secdeva_registerPhase("secdeva_register_security-issues", "secdeva_phase_operations", 20).
secdeva_registerPhase("secdeva_register_assets", "secdeva_phase_operations", 30).

secdeva_registerPhaseText("secdeva_register_compliance-controls", "secdeva_phase_foundation",
    "The laws, regulations, standards, and customer requirements that the project must meet.").

secdeva_registerPhaseText("secdeva_register_assets", "secdeva_phase_design",
    "The data, devices, systems, and suppliers to protect, and the elements of the threat models.").
secdeva_registerPhaseText("secdeva_register_solution-structure", "secdeva_phase_design",
    "The own products and the third-party products that the solution is built from.").
secdeva_registerPhaseText("secdeva_register_technology-assessments", "secdeva_phase_design",
    "Assess a third-party technology before the team starts to use it.").
secdeva_registerPhaseText("secdeva_register_risks", "secdeva_phase_design",
    "The risks that the threat models and the design reviews find.").
secdeva_registerPhaseText("secdeva_register_security-requirements", "secdeva_phase_design",
    "The requirements that the product must meet, also the requirements that mitigate the risks.").
secdeva_registerPhaseText("secdeva_register_decisions", "secdeva_phase_design",
    "Record the decisions on architecture and design.").

secdeva_registerPhaseText("secdeva_register_security-issues", "secdeva_phase_implementation",
    "Record the weaknesses that code reviews and analysis tools find.").
secdeva_registerPhaseText("secdeva_register_solution-structure", "secdeva_phase_implementation",
    "Keep the third-party components that the code uses up to date.").
secdeva_registerPhaseText("secdeva_register_decisions", "secdeva_phase_implementation",
    "Record the decisions that change the design.").

secdeva_registerPhaseText("secdeva_register_security-requirements", "secdeva_phase_verification",
    "Test that the product meets its security requirements.").
secdeva_registerPhaseText("secdeva_register_risks", "secdeva_phase_verification",
    "Test that the mitigations of the risks work.").
secdeva_registerPhaseText("secdeva_register_security-issues", "secdeva_phase_verification",
    "Record the weaknesses that the tests, the scans, and the penetration tests find.").

secdeva_registerPhaseText("secdeva_register_security-issues", "secdeva_phase_releases",
    "Check the open issues before each release.").
secdeva_registerPhaseText("secdeva_register_compliance-controls", "secdeva_phase_releases",
    "Check that the release meets its compliance requirements.").
secdeva_registerPhaseText("secdeva_register_solution-structure", "secdeva_phase_releases",
    "The third-party components of the release, for the attribution and the software bill of materials.").

secdeva_registerPhaseText("secdeva_register_solution-structure", "secdeva_phase_operations",
    "Follow the vulnerabilities and the updates of the third-party products.").
secdeva_registerPhaseText("secdeva_register_security-issues", "secdeva_phase_operations",
    "Record and fix the vulnerabilities that are found after a release.").
secdeva_registerPhaseText("secdeva_register_assets", "secdeva_phase_operations",
    "Protect the environments and the systems that the product runs on.").

secdeva_registerCreate("secdeva_register_technology-assessments", "secdeva/templates/technology", "Create a technology assessment").
secdeva_registerCreate("secdeva_register_risks", "secdeva/templates/productRisk2", "Create a risk").
secdeva_registerCreate("secdeva_register_security-requirements", "secdeva/templates/securityRequirement", "Create a security requirement").
secdeva_registerCreate("secdeva_register_decisions", "base/templates/decision", "Create a decision").
secdeva_registerCreate("secdeva_register_security-issues", "secdeva/templates/securityIssue", "Create a security issue").

% secdeva_phasePageRegister(Phase, Register, Order): the register of the same
% project that the phase card Phase uses. A card inside a legacy project that is
% inside a project2 has both projects as its closest project: such a card is
% not a register of the project2 (secdeva_outerProject in
% secdeva/calculations/projectUpdate).

secdeva_phasePageRegister(Phase, Register, Order) :-
    base_projectCardType(Phase, "secdeva/cardTypes/phase"),
    field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
    secdeva_registerPhase(RegisterIdentifier, PhaseIdentifier, Order),
    secdeva_closestProject(Phase, Project),
    secdeva_project2(Project),
    not secdeva_outerProject(Phase, Project),
    field(Register, "base/fieldTypes/identifier", RegisterIdentifier),
    secdeva_closestProject(Register, Project),
    not secdeva_outerProject(Register, Project).

%
% The order of the registers
%
% secdeva_registerOrder(Identifier, N): the place of the register under the card
% "Registers". A register with a smaller N comes first. The order follows the
% lifecycle: the registers of the Design phase first, then the security issues,
% and the registers of the whole project last. An extension module can give a
% place to its own register with a fact of its own. A card without a place is
% not moved.
%

secdeva_registerOrder("secdeva_register_assets", 10).
secdeva_registerOrder("secdeva_register_solution-structure", 20).
secdeva_registerOrder("secdeva_register_technology-assessments", 30).
secdeva_registerOrder("secdeva_register_risks", 40).
secdeva_registerOrder("secdeva_register_security-requirements", 50).
secdeva_registerOrder("secdeva_register_decisions", 60).
secdeva_registerOrder("secdeva_register_security-issues", 70).
secdeva_registerOrder("secdeva_register_compliance-controls", 80).
secdeva_registerOrder("secdeva_register_periodic-reviews", 90).
secdeva_registerOrder("secdeva_register_internal-controls", 100).

% secdeva_registerPlace(Project, Card, Key, Position): a register with a place,
% directly under the card "Registers" of the project. Key is its place in the
% order to reach, and Position its place in the tree now. The card key breaks a
% tie, so both are different for each card.

secdeva_registerPlace(Project, Card, (N, Card), (Rank, Card)) :-
    secdeva_project2(Project),
    field(Registers, "base/fieldTypes/identifier", "secdeva_registers"),
    secdeva_closestProject(Registers, Project),
    not secdeva_outerProject(Registers, Project),
    parent(Card, Registers),
    field(Card, "base/fieldTypes/identifier", Identifier),
    secdeva_registerOrder(Identifier, N),
    field(Card, "rank", Rank).

% secdeva_registerOutOfOrder(Project, Card): a register with an earlier place is
% after Card in the tree.

secdeva_registerOutOfOrder(Project, Card) :-
    secdeva_registerPlace(Project, Card, Key, Position),
    secdeva_registerPlace(Project, _, OtherKey, OtherPosition),
    OtherKey < Key,
    OtherPosition > Position.

% secdeva_registerRank(Project, Card, After): the button of
% secdeva/reports/projectUpdate ranks Card right after After, the register that
% comes before it in the order. It ranks only a register that is out of order
% after a register that is in order. The app applies the ranks of one program
% in an order that the program cannot choose, so a program must not rank a card
% after a card that it also ranks. A register in order stays in order, and each
% ranked register is in order after the program. So each program puts at least
% one more register in place. The button runs the program four times. That
% is enough for the order of the earlier templates, which needs three. A project
% with another order can need more programs: the button then shows again, and
% the next click continues.

secdeva_registerBefore(Project, Card, Before) :-
    secdeva_registerPlace(Project, Card, Key, _),
    KeyBefore = #max { K : secdeva_registerPlace(Project, _, K, _), K < Key },
    secdeva_registerPlace(Project, Before, KeyBefore, _).

secdeva_registerRank(Project, Card, After) :-
    secdeva_registerOutOfOrder(Project, Card),
    secdeva_registerBefore(Project, Card, After),
    not secdeva_registerOutOfOrder(Project, After).

%
% The items of the registers on the phase pages
%
% secdeva_phasePageRegisterItems(Register, Items): the register on a phase page
% has Items items that still apply (secdeva_registerItem in
% secdeva/calculations/registers). secdeva_phasePageRegisterOpenItems(Register,
% Open): Open of them are not in a closed state. Two rules, because two
% aggregates in one rule ground each pair of their values.
%
% secdeva_registerFailedItem(Register, Item, Failures): an item of a register on a
% phase page needs attention (secdeva_registerItemNotOk in
% secdeva/calculations/registers) and fails Failures policy checks. The phase
% page lists at most five of them, in the order of their titles, and a link to
% the register gives the number of the others. The report template picks the
% first five (secdeva/reports/phase2): a rule that counts the items before each
% item would ground a rule for each pair of items, because the policy checks are
% not known when the program is grounded.
%

secdeva_phasePageRegisterShown(Register) :- secdeva_phasePageRegister(_, Register, _).

secdeva_phasePageRegisterItems(Register, Items) :-
    secdeva_phasePageRegisterShown(Register),
    Items = #count { Item : secdeva_registerItem(Item, Register) }.

secdeva_phasePageRegisterOpenItems(Register, Open) :-
    secdeva_phasePageRegisterShown(Register),
    Open = #count { Item :
        secdeva_registerItem(Item, Register),
        not field(Item, "workflowStateCategory", "closed") }.

secdeva_registerItemFailure(Register, Item, Title, Message) :-
    secdeva_phasePageRegisterShown(Register),
    secdeva_registerItemNotOk(Item, Register),
    base_policyCheckFailure(Item, _, Title, Message).

secdeva_registerFailedItem(Register, Item, Failures) :-
    secdeva_registerItemFailure(Register, Item, _, _),
    Failures = #count { Title, Message : secdeva_registerItemFailure(Register, Item, Title, Message) }.
