transitionDenied(Card, "Content ready", "Fix policy failures for this register before marking content ready" ):-
    base_projectCardType(Card, "ismsa/cardTypes/register"),
    base_policyCheckFailure(Card, _, _, _).

% ismsa_registerItem(Register, Card): the card is an item of the list. The items are the
% children of the list, the activities on the area pages under the list (in a programme of a
% development version before 1.17.0), and, in the document list of a programme with area cards
% or area pages, the current documents of the programme wherever they are
% (ismsa_homeCurrentDocument in ismsa/calculations/homeStructure).

ismsa_registerItem(Register, Card) :-
    base_projectCardType(Register, "ismsa/cardTypes/register"),
    parent(Card, Register).

ismsa_registerItem(Register, Card) :-
    base_projectCardType(Register, "ismsa/cardTypes/register"),
    parent(Page, Register),
    base_projectCardType(Page, "ismsa/cardTypes/areaPage"),
    parent(Card, Page).

ismsa_registerItem(Register, Document) :-
    ismsa_homeDocumentList(Home, Register),
    ismsa_homeCurrentDocument(Home, Document).

% The tree hides the activities of the area cards and area pages, and the records of activities,
% but they still count as content (ismsa_countedCard in ismsa/calculations/activityStatus).

ismsa_registerHasContent(Register) :-
    ismsa_registerItem(Register, Card),
    ismsa_countedCard(Card).

transitionDenied(Card, "Content ready", "Register should contain at least one item before marking content ready" ):-
    base_projectCardType(Card, "ismsa/cardTypes/register"),
    not ismsa_registerHasContent(Card).

transitionDenied(Card, "Content ready", "Fix policy failures in child cards before marking content ready" ):-
    ismsa_registerItem(Card, SubCard),
    base_policyCheckFailure(SubCard, _, _, _).
