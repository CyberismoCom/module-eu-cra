% A card that is out of scope, or closed without its work being done
% (closedNotApplicable), needs no owner and no classification. Without this
% exception, a requirement or control marked out of scope without an owner
% fails a policy check, and every compliance requirement that it implements
% becomes "Not OK". base derives closedNotApplicable for "Closed as not
% applicable", and other modules for their own states, for example secdeva for
% "Closed as rejected".
ismsa_requiredFieldsExempt(Card) :-
    closedNotApplicable(Card).

ismsa_requiredFieldsExempt(Card) :-
    card(Card),
    field(Card, "workflowState", "Out of scope").

policyCheckFailure(Card, "ISMS", "Owner is a required field", "Owner has not been defined for this card. Set the owner field.", "base/fieldTypes/owner") :-
    card(Card),
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/owner"),
    CardType != "base/cardTypes/controlledDocument",
    not field(Card, "workflowStateCategory", "initial"),
    not ismsa_requiredFieldsExempt(Card),
    not field(Card, "base/fieldTypes/owner", _).

policyCheckFailure(Card, "ISMS", "Classification is a required field", "Classification has not been defined for this card. Set the Classification field.", "base/fieldTypes/informationClassification") :-
    card(Card),
    base_projectCardType(Card, CardType),
    customField(CardType, "base/fieldTypes/informationClassification"),
    not field(Card, "workflowStateCategory", "initial"),
    not ismsa_requiredFieldsExempt(Card),
    not field(Card, "base/fieldTypes/informationClassification", _).