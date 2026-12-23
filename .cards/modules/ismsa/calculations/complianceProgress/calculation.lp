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
% The programme part of a requirement
%
% A requirement of a security project can have two parts: the work of the
% project, and the work of its governance programme. The score of the project
% work counts only the part that the project can influence.
%
% ismsa_requirementProject(Requirement, Project): Project is the card with the
% nearest "governed by" link that applies to the requirement, the same card that
% gives the requirement its programme in ismsa_programmeOf. Only a requirement of
% a project that is linked to its programme has a project. A project inside its
% programme (the original structure) has none, and neither has a register of the
% home: their requirements have no programme part here.
%
% ismsa_requirementProgrammeImplementation(Requirement, Card): a linked
% implementation in the programme of the requirement and not inside its project,
% for example a planned control or a shared activity of secdeva. A card of the
% project with the same identifier stays project work.
%
% ismsa_missingProgrammeImplementation(Requirement, Identifier): a missing
% implementation that belongs to the programme: a planned control, or a card
% whose identifier is a programme implementation (ismsa_programmeImplementation).
%
% ismsa_assessedRequirementProgrammePart(Requirement): the requirement is needed,
% and the programme has a part of it: linked, missing, or external
% (ismsa_externalImplementation, assessed in another workspace).
%
% ismsa_assessedRequirementWhollyProgramme(Requirement): the requirement has a
% programme part and nothing of the project that counts: no included, failing,
% or missing project implementation. As for
% ismsa_assessedRequirementWhollyExternal, an overridden assessment or a policy
% failure of the requirement itself keeps it in the project work.
%
% ismsa_assessedRequirementProjectPartOk(Requirement): the project part of a
% needed requirement is OK. A requirement without a programme part, or with an
% overridden assessment, is OK when its assessment is OK. Otherwise no project
% implementation is failing, pending, or missing, and at least one is complete.
%

ismsa_requirementProject(Requirement, Project) :-
    ismsa_assessedRequirementInScope(Requirement),
    ismsa_governedByCandidate(Requirement, Project),
    not ismsa_governedByFarther(Requirement, Project),
    not ismsa_governedByConflict(Project),
    not ismsa_closestHome(Requirement, _).

ismsa_requirementProgrammeImplementation(Requirement, Card) :-
    ismsa_requirementProject(Requirement, Project),
    ismsa_requirementImplementation(Requirement, Card),
    ismsa_programmeOf(Requirement, Home),
    ismsa_closestHome(Card, Home),
    Card != Project,
    not ancestor(Card, Project).

ismsa_missingProgrammeImplementation(Requirement, Identifier) :-
    ismsa_requirementProject(Requirement, _),
    ismsa_missingPlannedControl(Requirement, Identifier).

ismsa_missingProgrammeImplementation(Requirement, Identifier) :-
    ismsa_requirementProject(Requirement, _),
    ismsa_missingImplementation(Requirement, Identifier),
    ismsa_programmeImplementation(Identifier).

ismsa_assessedRequirementProgrammePart(Requirement) :-
    ismsa_assessedRequirementExternalImplementation(Requirement).

ismsa_assessedRequirementProgrammePart(Requirement) :-
    ismsa_requirementProgrammeImplementation(Requirement, _).

ismsa_assessedRequirementProgrammePart(Requirement) :-
    ismsa_missingProgrammeImplementation(Requirement, _).

ismsa_requirementProjectImplementation(Requirement, Card) :-
    ismsa_assessedRequirementProgrammePart(Requirement),
    ismsa_requirementImplementation(Requirement, Card),
    not ismsa_requirementProgrammeImplementation(Requirement, Card).

ismsa_requirementProjectImplementationIncluded(Requirement) :-
    ismsa_requirementProjectImplementation(Requirement, Card),
    not ismsa_requirementImplementationExcluded(Requirement, Card).

ismsa_requirementProjectImplementationFailing(Requirement) :-
    ismsa_requirementProjectImplementation(Requirement, Card),
    ismsa_requirementImplementationFailing(Requirement, Card).

ismsa_requirementProjectImplementationPending(Requirement) :-
    ismsa_requirementProjectImplementation(Requirement, Card),
    ismsa_requirementImplementationPending(Requirement, Card).

ismsa_requirementProjectImplementationComplete(Requirement) :-
    ismsa_requirementProjectImplementation(Requirement, Card),
    ismsa_requirementImplementationComplete(Requirement, Card).

ismsa_missingProjectImplementation(Requirement) :-
    ismsa_assessedRequirementProgrammePart(Requirement),
    ismsa_missingImplementation(Requirement, Identifier),
    not ismsa_missingProgrammeImplementation(Requirement, Identifier).

ismsa_assessedRequirementWhollyProgramme(Requirement) :-
    ismsa_assessedRequirementProgrammePart(Requirement),
    not ismsa_requirementProjectImplementationIncluded(Requirement),
    not ismsa_requirementProjectImplementationFailing(Requirement),
    not ismsa_missingProjectImplementation(Requirement),
    not fieldOverride(Requirement, "base/fieldTypes/assessment", _),
    not base_policyCheckFailure(Requirement, _, _, _).

ismsa_assessedRequirementProjectPartOk(Requirement) :-
    ismsa_assessedRequirementInScope(Requirement),
    not ismsa_assessedRequirementProgrammePart(Requirement),
    field(Requirement, "base/fieldTypes/assessment", "ok").

ismsa_assessedRequirementProjectPartOk(Requirement) :-
    ismsa_assessedRequirementProgrammePart(Requirement),
    fieldOverride(Requirement, "base/fieldTypes/assessment", _),
    field(Requirement, "base/fieldTypes/assessment", "ok").

ismsa_assessedRequirementProjectPartOk(Requirement) :-
    ismsa_assessedRequirementProgrammePart(Requirement),
    not fieldOverride(Requirement, "base/fieldTypes/assessment", _),
    not base_policyCheckFailure(Requirement, _, _, _),
    not ismsa_requirementProjectImplementationFailing(Requirement),
    not ismsa_requirementProjectImplementationPending(Requirement),
    not ismsa_missingProjectImplementation(Requirement),
    ismsa_requirementProjectImplementationComplete(Requirement).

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
% There are two scores:
%
% - ismsa_scoreProjectWork(Card, Percent): the score of the project work, what
%   the project can influence. A requirement counts by its project part
%   (ismsa_assessedRequirementProjectPartOk). A requirement with only programme
%   work (ismsa_assessedRequirementWhollyProgramme) is left out. The score exists
%   in every topology.
% - ismsa_scoreTotal(Card, Percent): the total score. A requirement counts by its
%   assessment, with the work of the project and of the programme. The total
%   exists when the assessment of every requirement is complete, that is when no
%   requirement has a part that a governance programme in another workspace
%   assesses. The two scores are the same number when no requirement has a
%   programme part.
%
% ismsa_scoreProgrammePartCount(Card, Count) is the number of requirements with a
% programme part, and ismsa_scoreExternalPartCount(Card, Count) the number of
% requirements with an external part. The progress in the tree is the total when
% it exists, and otherwise the score of the project work.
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

ismsa_scoreProgrammePartCount(Card, Count) :-
    ismsa_scoredCard(Card),
    Count = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        ismsa_assessedRequirementProgrammePart(Requirement)
    }.

ismsa_scoreProjectWork(Card, 100 * Ok / Counted) :-
    ismsa_scoredCard(Card),
    Counted = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        not ismsa_assessedRequirementWhollyProgramme(Requirement)
    },
    Counted > 0,
    Ok = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        not ismsa_assessedRequirementWhollyProgramme(Requirement),
        ismsa_assessedRequirementProjectPartOk(Requirement)
    }.

ismsa_scoreTotal(Card, 100 * Ok / Counted) :-
    ismsa_scoreExternalPartCount(Card, 0),
    Counted = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement)
    },
    Counted > 0,
    Ok = #count {
        Requirement :
        ismsa_scoredRequirement(Card, Requirement),
        field(Requirement, "base/fieldTypes/assessment", "ok")
    }.

field(Card, "base/fieldTypes/progress", Percent) :-
    field(Card, "ismsa/fieldTypes/progress", "compliance-score"),
    ismsa_scoreTotal(Card, Percent).

% The condition is the external part count, not "not ismsa_scoreTotal": the
% total reads the assessments, so a negation of it in a field rule makes the
% field facts depend on themselves through a negation, and grounding grows.

field(Card, "base/fieldTypes/progress", Percent) :-
    field(Card, "ismsa/fieldTypes/progress", "compliance-score"),
    ismsa_scoreProjectWork(Card, Percent),
    ismsa_scoreExternalPartCount(Card, Count),
    Count > 0.
