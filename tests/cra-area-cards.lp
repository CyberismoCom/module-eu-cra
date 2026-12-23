% The place of the CRA product portfolio in a governance programme with area cards.
%
% Run from the module root:
%
%    cyberismo calc run tests/cra-area-cards.lp
%
% The test passes when the "results" array is empty. Each result is one failed assertion.
%
% The test homes A (eucra_34n4guw9) and B (eucra_2lffm5ie) have no area cards. This file adds the
% area cards Foundation and Operations to home A as facts. Home B stays as it is.

eucra_testAreaCard(eucra_testFoundation, "ismsa_area_foundation").
eucra_testAreaCard(eucra_testOperations, "ismsa_area_operations").

card(Card) :- eucra_testAreaCard(Card, _).
projectCard(Card) :- eucra_testAreaCard(Card, _).
parent(Card, eucra_34n4guw9) :- eucra_testAreaCard(Card, _).
field(Card, "cardType", "ismsa/cardTypes/areaPage") :- eucra_testAreaCard(Card, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- eucra_testAreaCard(Card, Identifier).

eucra_testPortfolioOf(Home, Register) :-
    Home = (eucra_34n4guw9; eucra_2lffm5ie),
    field(Register, "base/fieldTypes/identifier", "eucra_register_cra-portfolio"),
    ismsa_closestHome(Register, Home).

result(("FAIL portfolio register not found", Home)) :-
    Home = (eucra_34n4guw9; eucra_2lffm5ie),
    not eucra_testPortfolioOf(Home, _).

result("FAIL home A has no area cards") :-
    not ismsa_homeHasTopAreaCards(eucra_34n4guw9).

% Home A: the buttons of the programme move the register under Foundation, and to no other card.

result("FAIL portfolio register does not move under Foundation") :-
    eucra_testPortfolioOf(eucra_34n4guw9, Register),
    not ismsa_listToMove(eucra_34n4guw9, Register, eucra_testFoundation).

result(("FAIL portfolio register moves to another card", Card)) :-
    eucra_testPortfolioOf(eucra_34n4guw9, Register),
    ismsa_listToMove(eucra_34n4guw9, Register, Card),
    Card != eucra_testFoundation.

% Home B: the register stays on the home card.

result("FAIL portfolio register moves in a home without area cards") :-
    eucra_testPortfolioOf(eucra_2lffm5ie, Register),
    ismsa_listToMove(eucra_2lffm5ie, Register, _).

% The register has one place, after Security roles and before Compliance requirements. No other
% list has the same place.

result(("FAIL wrong number of places of the portfolio register", N)) :-
    N = #count { Place : ismsa_homeRegisterOrder("eucra_register_cra-portfolio", Place) },
    N != 1.

result(("FAIL portfolio register in the wrong place", Place)) :-
    ismsa_homeRegisterOrder("eucra_register_cra-portfolio", Place),
    ismsa_homeRegisterOrder("ismsa_register_security-roles", Roles),
    ismsa_homeRegisterOrder("ismsa_register_compliance", Compliance),
    not Roles < Place < Compliance.

result(("FAIL another list has the place of the portfolio register", Identifier)) :-
    ismsa_homeRegisterOrder("eucra_register_cra-portfolio", Place),
    ismsa_homeRegisterOrder(Identifier, Place),
    Identifier != "eucra_register_cra-portfolio".
