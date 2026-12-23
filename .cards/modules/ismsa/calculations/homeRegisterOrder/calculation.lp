%
% The order of the registers of the ISMS home in the tree
%
% A button of a library creates its registers after the cards that the home already has. So
% the order in the tree would follow the order of the clicks. The buttons of the home card
% (the action macros in ismsa/reports/homeContent) also rank
% the registers, so that every home has the same order, whatever the libraries and the order
% of the clicks.
%
% The rules are only for the homes made from ismsa/templates/moduleHome2 (ismsa_newHome/1 in
% ismsa/calculations/homeControl).
%

%
% ismsa_homeRegisterOrder(Identifier, N): the place of a register among the cards directly
% under the home card. A register with a smaller N comes first.
%
% An extension module can give a place to its own register with a fact of its own, for example
% ismsa_homeRegisterOrder("mymodule_register_audits", 85). A card under the home card that has
% no fact is not moved.
%

% In a home with area cards, the area cards come first (E20-D12), and "Documents" is the last card,
% because it only sums up the documents of the areas. A home without top area cards keeps the
% order of 1.16.0 (ismsa_homeRegisterPlace below).

ismsa_homeRegisterOrder("ismsa_area_foundation", 11).
ismsa_homeRegisterOrder("ismsa_area_assets", 12).
ismsa_homeRegisterOrder("ismsa_area_risks", 13).
ismsa_homeRegisterOrder("ismsa_area_operations", 14).
ismsa_homeRegisterOrder("ismsa_area_evaluation", 15).
ismsa_homeRegisterOrder("ismsa_register_processes", 95).
ismsa_homeRegisterOrder("ismsa_register_assets", 20).
ismsa_homeRegisterOrder("ismsa_register_risks", 30).
ismsa_homeRegisterOrder("ismsa_register_own-controls", 31).
ismsa_homeRegisterOrder("ismsa_register_central-controls", 40).
ismsa_homeRegisterOrder("ismsa_register_security-roles", 42).
ismsa_homeRegisterOrder("ismsa_register_security-targets", 50).
ismsa_homeRegisterOrder("ismsa_register_security-reviews", 60).
ismsa_homeRegisterOrder("ismsa_register_improvements", 65).
ismsa_homeRegisterOrder("ismsa_register_isms-tasks", 70).
ismsa_homeRegisterOrder("ismsa_register_incidents", 80).
ismsa_homeRegisterOrder("ismsa_register_compliance", 90).

% Every list that ismsa_listArea puts under an area card has a place, also the lists of another
% module. A list without a place stays where the button moves it, so a new programme and a moved
% programme would show it in different places. Improvements comes after Security reviews, as in a
% new programme.
%
% Under an area card, the list "Activities" comes first. The list "Activities" of Foundation has the
% identifier of the old list "Activities" (40), which comes before the other lists of Foundation.

ismsa_homeRegisterOrder("ismsa_register_area-activities", 1).

%
% ismsa_parentOrderCard(Parent, Card, Key, Position): a card under Parent that has a place. Parent is
% the home card, or an area card of a home with area cards. Key is its place in the order to
% reach, and Position is its place in the tree now. Both are different for every card under the
% parent, and both are compared with "<". The card key breaks a tie, for example when two cards
% have the same identifier. The rules below order the cards of each parent apart.
%

ismsa_parentOrderCard(Home, Card, (N, Card), (Rank, Card)) :-
    ismsa_newHome(Home),
    parent(Card, Home),
    not ismsa_listToMove(Home, Card, _),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_homeRegisterPlace(Home, Identifier, _),
    N = #min { M : ismsa_homeRegisterPlace(Home, Identifier, M) },
    field(Card, "rank", Rank).

% The lists under an area card have the same places as on the home card. A button moves a list to
% its area card after the lists that are there (ismsa_listToMove in ismsa/calculations/homeStructure),
% so the later programs of the button rank it (E20 I7). So the lists of an area have the same order
% in a new programme and in a programme that is moved to the area cards. A list under the wrong area
% card has no place, because a program must not move and rank the same card.

ismsa_parentOrderCard(Area, Card, (N, Card), (Rank, Card)) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, _, Area),
    parent(Card, Area),
    not ismsa_listToMove(Home, Card, _),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_homeRegisterPlace(Home, Identifier, _),
    N = #min { M : ismsa_homeRegisterPlace(Home, Identifier, M) },
    field(Card, "rank", Rank).

% ismsa_homeRegisterPlace(Home, Identifier, N): a place of a register in the home. The smallest
% place of a register applies. In a home without top area cards, "Documents" holds the documents
% of the programme, and it keeps its first place (10).

ismsa_homeRegisterPlace(Home, Identifier, N) :-
    ismsa_newHome(Home),
    ismsa_homeRegisterOrder(Identifier, N).

ismsa_homeRegisterPlace(Home, "ismsa_register_processes", 10) :-
    ismsa_newHome(Home),
    not ismsa_homeHasTopAreaCards(Home).

%
% The cards that stay
%
% A rank effect places one card right after another card, or first under its parent. The app
% applies the ranks of one program in an order that the program cannot choose. So a program
% must not rank a card after a card that it also moves. The rules below choose the cards that
% stay where they are: a longest row of cards that are already in the right order. The other
% cards are moved.
%

ismsa_parentOrderFirst(Parent, Card) :-
    ismsa_parentOrderCard(Parent, Card, Key, _),
    Key = #min { K : ismsa_parentOrderCard(Parent, _, K, _) }.

% ismsa_parentOrderRun(Parent, Card, Length): a row of Length cards that are in the right order in
% the tree ends with Card. Other cards can be between the cards of the row.

ismsa_parentOrderRun(Parent, Card, 1) :-
    ismsa_parentOrderCard(Parent, Card, _, _).

ismsa_parentOrderRun(Parent, Card, Length + 1) :-
    ismsa_parentOrderRun(Parent, Before, Length),
    ismsa_parentOrderCard(Parent, Before, KeyBefore, PositionBefore),
    ismsa_parentOrderCard(Parent, Card, Key, Position),
    PositionBefore < Position,
    KeyBefore < Key.

ismsa_parentOrderLongest(Parent, Longest) :-
    ismsa_parentOrderFirst(Parent, _),
    Longest = #max { Length : ismsa_parentOrderRun(Parent, _, Length) }.

% ismsa_parentOrderStays(Parent, Card, Index): the card is the card number Index of the chosen
% longest row. When several rows are as long, the row with the last cards in the tree is
% chosen, from its end to its start.

ismsa_parentOrderStays(Parent, Card, Longest) :-
    ismsa_parentOrderLongest(Parent, Longest),
    Position = #max { P : ismsa_parentOrderRun(Parent, C, Longest), ismsa_parentOrderCard(Parent, C, _, P) },
    ismsa_parentOrderCard(Parent, Card, _, Position).

ismsa_parentOrderStays(Parent, Before, Index - 1) :-
    ismsa_parentOrderStays(Parent, Card, Index),
    Index > 1,
    ismsa_parentOrderCard(Parent, Card, Key, Position),
    PositionBefore = #max { P : ismsa_parentOrderRun(Parent, C, Index - 1), ismsa_parentOrderCard(Parent, C, K, P), P < Position, K < Key },
    ismsa_parentOrderCard(Parent, Before, _, PositionBefore).

ismsa_parentOrderInPlace(Parent, Card) :-
    ismsa_parentOrderStays(Parent, Card, _).

%
% The ranks of one program
%
% ismsa_parentOrderRank(Parent, Card, After): the button ranks Card right after After. Card is
% a card that is moved, and After is the card before it in the order to reach. The rank is
% given only when After stays. So each program ranks at most one card after each card that
% stays, and the result does not depend on the order of the ranks.
%
% ismsa_parentOrderRankFirst(Parent, Card): the button ranks Card first under Parent.
% Card is the first card of the order, and it is moved. No card is before it in the order to
% reach, so it goes before all the cards under Parent, also before the cards that have
% no place. This happens when the first register of the order is new, for example in a home
% that has no process register.
%
% A card whose card before it is also moved waits for the next program, which is solved after
% the ranks of this program. Each program puts at least one more card in place. The buttons of
% the libraries run the program three times with the creation of the missing parts, and then
% three times alone. The ranks of a program see only the cards that exist before the program,
% so the new registers are ranked in the later programs. In a new home, the new registers go
% after the compliance register, and "Documents" moves after them. A home with another order can
% need more programs. Then the click moves the registers
% nearer to the order, and the next click continues. The button that adds the area cards
% (ismsa/reports/homeContent) runs the program eight times, because the area cards and
% "Documents" change their places in every older programme, and the longest row of moved cards
% can have seven cards.
%

ismsa_parentOrderBefore(Parent, Card, Before) :-
    ismsa_parentOrderCard(Parent, Card, Key, _),
    KeyBefore = #max { K : ismsa_parentOrderCard(Parent, _, K, _), K < Key },
    ismsa_parentOrderCard(Parent, Before, KeyBefore, _).

ismsa_parentOrderRank(Parent, Card, After) :-
    ismsa_parentOrderBefore(Parent, Card, After),
    ismsa_parentOrderInPlace(Parent, After),
    not ismsa_parentOrderInPlace(Parent, Card).

ismsa_parentOrderRankFirst(Parent, Card) :-
    ismsa_parentOrderFirst(Parent, Card),
    not ismsa_parentOrderInPlace(Parent, Card).

%
% ismsa_homeRegisterRank(Home, Card, After) and ismsa_homeRegisterRankFirst(Home, Card): the ranks
% that the buttons of the home card give, under the home card and under its area cards. The rank
% programs of the buttons read these atoms.
%

ismsa_homeRegisterRank(Home, Card, After) :-
    ismsa_newHome(Home),
    ismsa_parentOrderRank(Home, Card, After).

ismsa_homeRegisterRank(Home, Card, After) :-
    ismsa_homeAreaCard(Home, _, Area),
    ismsa_parentOrderRank(Area, Card, After).

ismsa_homeRegisterRankFirst(Home, Card) :-
    ismsa_newHome(Home),
    ismsa_parentOrderRankFirst(Home, Card).

ismsa_homeRegisterRankFirst(Home, Card) :-
    ismsa_homeAreaCard(Home, _, Area),
    ismsa_parentOrderRankFirst(Area, Card).
