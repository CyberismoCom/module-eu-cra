% The module documentation
%
% The documentation of the module is the tree of cards under a top-level card
% made from base/templates/moduleDocumentation. Only its top-level card has an
% owner and a classification. Each card in the tree that has the field gets
% the value of its parent, so that the cards do not fail the policy checks
% "Owner is a required field" and "Classification is a required field" of
% ismsa/calculations/basicPolicyCheck.
%
% The rule derives a value only for the cards of the documentation tree, and
% not for the test content: its fixtures leave out the owner or the
% classification on purpose. The other cards of the tree do not store an owner
% or a classification, so that each card has one value.

secdeva_documentationRoot(Root) :-
    field(Root, "templateCardKey", TemplateCard),
    parent(TemplateCard, "base/templates/moduleDocumentation"),
    not parent(Root, _).

secdeva_documentationCard(Card) :-
    secdeva_documentationRoot(Root),
    ancestor(Card, Root).

secdeva_inheritedDocumentationField("base/fieldTypes/owner").
secdeva_inheritedDocumentationField("base/fieldTypes/informationClassification").

field(Card, Field, Value) :-
    secdeva_documentationCard(Card),
    secdeva_inheritedDocumentationField(Field),
    base_projectCardType(Card, CardType),
    customField(CardType, Field),
    parent(Card, Parent),
    field(Parent, Field, Value).
