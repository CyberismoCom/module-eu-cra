field(X, "base/fieldTypes/progress", (100 * (Ok + NotRequired) + 95 * ToBeVerified + 50 * Adopting + 25 * Planned ) / Total) :-
    field(X, "ismsa/fieldTypes/progress", "compliance-progress"),
    Total = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        not hiddenInTreeView(Requirement)
    },
    Total > 0,
    Ok = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        field(Requirement, "workflowState", "Closed as compliant"),
        not hiddenInTreeView(Requirement)
    },
    Planned = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        field(Requirement, "workflowState", "Planned"),
        not hiddenInTreeView(Requirement)
    },
    Adopting = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        field(Requirement, "workflowState", "Adopting"),
        not hiddenInTreeView(Requirement)
    },
    ToBeVerified = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        field(Requirement, "workflowState", "To be verified"),
        not hiddenInTreeView(Requirement)
    },
    NotRequired = #count {
        card(Requirement):
        base_projectCardType(Requirement, "ismsa/cardTypes/complianceRequirement"),
        ancestor(Requirement, X),
        field(Requirement, "workflowState", "Closed as not applicable"),
        not hiddenInTreeView(Requirement)
    }.

%
% The compliance scores
%
% ismsa_scoredCard(Card) is a card that has compliance scores: a card whose
% progress label is "compliance-score". A report can add its own card, for
% example ismsa_scoredCard({{cardKey}}). The scores count the assessed compliance
% requirements in scope below the card.
%
% Requirements that have been marked out of scope are left out altogether, rather
% than counted as compliant: descoping a requirement must not raise the score.
% Requirements that are still open are counted in the denominator only.
%
% A governance programme in another workspace can assess a part of a requirement
% (ismsa_assessedRequirementExternalImplementation). There are then two scores:
%
% - ismsa_scoreProjectWork(Card, Percent): the score of the project work. A
%   requirement that is external as a whole is left out. A requirement with an
%   external part counts with the assessment of its other implementation.
% - ismsa_scoreTotal(Card, Percent): the total score. It exists only when no
%   requirement has an external part, and it is then the same number.
%
% ismsa_scoreExternalPartCount(Card, Count) is the number of requirements with an
% external part. The progress in the tree is the score of the project work, so it
% is the total when the total exists.
%

ismsa_scoredCard(Card) :-
    field(Card, "ismsa/fieldTypes/progress", "compliance-score").

ismsa_scoredRequirement(Card, Requirement) :-
    ismsa_scoredCard(Card),
    ismsa_assessedRequirementInScope(Requirement),
    ancestor(Requirement, Card),
    not hiddenInTreeView(Requirement).

ismsa_scoreExternalPartCount(Card, Count) :-
    ismsa_scoredCard(Card),
    Count = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        ismsa_assessedRequirementExternalImplementation(Requirement)
    }.

ismsa_scoreProjectWork(Card, 100 * Ok / Counted) :-
    ismsa_scoredCard(Card),
    Counted = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        not ismsa_assessedRequirementWhollyExternal(Requirement)
    },
    Counted > 0,
    Ok = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        not ismsa_assessedRequirementWhollyExternal(Requirement),
        field(Requirement, "base/fieldTypes/assessment", "ok")
    }.

ismsa_scoreTotal(Card, Percent) :-
    ismsa_scoreProjectWork(Card, Percent),
    ismsa_scoreExternalPartCount(Card, 0).

field(Card, "base/fieldTypes/progress", Percent) :-
    field(Card, "ismsa/fieldTypes/progress", "compliance-score"),
    ismsa_scoreProjectWork(Card, Percent).
