%* Assertion tests for the owner and the classification of the module
documentation (secdeva/calculations/moduleDocumentation)

Run from the project root:

    cyberismo calc run tests/module-documentation.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the cards of the documentation tree "EU Cyber Resilience Act
module". The rule of the secure development essentials module gives each card
of the tree the owner and the classification of its top-level card.
*%

% The documentation tree has cards
eucra_test_docFailure("documentation", "the documentation tree has no cards") :-
    not secdeva_documentationCard(_).

% No card of the documentation tree fails a policy check
eucra_test_docFailure(Title, Check) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    base_policyCheckFailure(Card, _, Check, _).

% A card of the documentation tree that has the field gets a value
eucra_test_docFailure(Title, Field) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    base_projectCardType(Card, CardType),
    secdeva_inheritedDocumentationField(Field),
    customField(CardType, Field),
    not field(Card, Field, _).

% A card of the documentation tree has one value of each field
eucra_test_docFailure(Title, Field) :-
    secdeva_documentationCard(Card),
    field(Card, "title", Title),
    secdeva_inheritedDocumentationField(Field),
    field(Card, Field, Value1),
    field(Card, Field, Value2),
    Value1 != Value2.

result((Subject, Reason)) :- eucra_test_docFailure(Subject, Reason).
