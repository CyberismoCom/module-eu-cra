%
% The governance programme of a card
%
% ismsa_programmeOf(Card, Home) says that the governance programme Home does the
% central work for Card. A card has a programme in two ways:
%
% 1. Card is inside the programme (ismsa_closestHome).
% 2. Card is, or is inside, a card that is linked to the programme with
%    ismsa/linkTypes/governedBy. For example a security project at the root of
%    the workspace. The link can be a calculated link: secdeva links a security
%    project to the only programme of the workspace.
%
% The tree wins: a card inside a programme does not get a second programme
% through a link. Among the links, the nearest one wins: the link of the card
% itself, or else the link of the closest card above it that has one. A card with
% links to several programmes is a conflict: it gets a policy check failure, and
% neither it nor the cards inside it get a programme through those links.
%
% Use ismsa_programmeOf, and not ismsa_closestHome, in rules that connect a card
% of a project to the programme, for example a central control that implements a
% requirement of the project. Rules that connect the cards of one programme to
% each other keep ismsa_closestHome.
%

ismsa_programmeOf(Card, Home) :-
  ismsa_closestHome(Card, Home).

ismsa_governedByLink(Card, Home) :-
  link(Card, Home, "ismsa/linkTypes/governedBy"),
  base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

ismsa_governedByConflict(Card) :-
  ismsa_governedByLink(Card, Home),
  ismsa_governedByLink(Card, Other),
  Home != Other.

% ismsa_governedByCandidate(Card, Linked): Linked is Card itself or a card above
% it, and Linked has a "governed by" link.

ismsa_governedByCandidate(Linked, Linked) :-
  ismsa_governedByLink(Linked, _).

ismsa_governedByCandidate(Card, Linked) :-
  ismsa_governedByLink(Linked, _),
  ancestor(Card, Linked).

% ismsa_governedByFarther(Card, Linked): another candidate is between Linked and
% Card, so the link of Linked does not apply to Card.

ismsa_governedByFarther(Card, Linked) :-
  ismsa_governedByCandidate(Card, Linked),
  ismsa_governedByCandidate(Card, Nearer),
  ancestor(Nearer, Linked).

ismsa_programmeOf(Card, Home) :-
  ismsa_governedByCandidate(Card, Linked),
  not ismsa_governedByFarther(Card, Linked),
  not ismsa_governedByConflict(Linked),
  ismsa_governedByLink(Linked, Home),
  not ismsa_closestHome(Card, _).

policyCheckFailure(
  Card,
  "Governance programme",
  "Several governance programmes linked",
  "The card is linked to several governance programmes with 'governed by'. A card can have only one governance programme. Remove the links that are not right."
) :-
  ismsa_governedByConflict(Card).

%
% Programme implementations
%
% ismsa_programmeImplementation(Identifier) says that the card with the
% identifier belongs to the governance programme and not to a project. The
% central evidence of ismsa (ismsa_centralEvidence) belongs to the programme.
% Other modules can add facts for their own shared activities.
%

ismsa_programmeImplementation(ControlIdentifier) :-
  ismsa_centralEvidence(ControlIdentifier, _, _).

%
% A programme in another workspace
%
% ismsa_programmeExternalDeclared(Card) says that the module that owns Card
% declares the governance programme of Card to be in another workspace. For
% example secdeva derives it from the field "Governance programme" of a security
% project.
%
% ismsa_programmeExternal(Card) says that the governance programme of Card is in
% another workspace: Card, or a card above it, has the declaration, and Card has
% no programme in this workspace, because a programme here wins. It covers the
% cards inside a declared card in the same way as ismsa_programmeOf covers the
% cards inside a linked card. The programme implementations of a requirement
% with ismsa_programmeExternal are assessed in the other workspace. Rules read
% ismsa_programmeExternal, not the declaration.
%
% ismsa_externalImplementation(Requirement, Identifier) says that the programme
% implementation with the identifier implements the requirement, and that the
% programme in another workspace assesses it. The module that maps the
% requirement derives the fact in place of ismsa_missingImplementation: ismsa for
% its planned controls (ismsa/calculations/assessedComplianceRequirement), and
% secdeva for its shared activities (secdeva/calculations/requirementMapping).
% ismsa decides the effect (see
% ismsa/calculations/assessedComplianceRequirement): the requirement is assessed
% on the rest of its implementation, and a requirement with nothing else is
% assessed in the other workspace as a whole.
%

ismsa_programmeExternal(Card) :-
  ismsa_programmeExternalDeclared(Card),
  not ismsa_programmeOf(Card, _).

ismsa_programmeExternal(Card) :-
  ismsa_programmeExternalDeclared(Declared),
  ancestor(Card, Declared),
  not ismsa_programmeOf(Card, _).
