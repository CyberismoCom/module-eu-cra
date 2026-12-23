% The CRA requirements that are not needed by default
%
% Some items of the CRA are options of the manufacturer, not obligations. The
% template eucra/templates/craRequirements has them so that a team can choose
% them, but a new card is marked "Not needed" right after it is created. The
% justification of the template card says when the requirement is needed.
%
% eucra_requirementNotNeededByDefault(Identifier)

eucra_requirementNotNeededByDefault("eucra_compliance-requirement_article-13-10").

onTransitionExecuteTransition(Requirement, "Create", Requirement, "Mark as not needed") :-
  field(Requirement, "cardType", "ismsa/cardTypes/assessedComplianceRequirement"),
  field(Requirement, "base/fieldTypes/identifier", Identifier),
  eucra_requirementNotNeededByDefault(Identifier).
