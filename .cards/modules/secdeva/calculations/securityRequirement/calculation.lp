% secdeva_securityRequirementCard(Card) means that Card is a security
% requirement: an assessed security requirement of ismsa, or a requirement of
% the deprecated card type secdeva/cardTypes/requirement. Reports and graph
% models read security requirements through this predicate, so that they show
% both card types. It reads field/3, so it holds for template cards too. Rules
% that must see only project cards use base_projectCardType/2 with
% secdeva_securityRequirementType/1.

secdeva_securityRequirementType("secdeva/cardTypes/requirement").
secdeva_securityRequirementType("ismsa/cardTypes/assessedSecurityRequirement").

secdeva_securityRequirementCard(Card) :-
  secdeva_securityRequirementType(CardType),
  field(Card, "cardType", CardType).

onTransitionExecuteTransition(Requirement, "Reopen", ReviewTask, "Reopen") :-
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  parent(ReviewTask, Requirement),
  base_projectCardType(ReviewTask, "base/cardTypes/task").

link(Requirement, Asset, "secdeva/linkTypes/appliesTo") :-
  secdeva_securityRequirementType(CardType),
  base_projectCardType(Requirement, CardType),
  link(Asset, Risk, "ismsa/linkTypes/presentsRisk"),
  link(Requirement, Risk, "ismsa/linkTypes/mitigates").

link(Requirement, Risk, "ismsa/linkTypes/mitigates") :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  secdeva_securityRequirementType(CardType),
  base_projectCardType(Requirement, CardType),
  parent(Requirement, Risk).

% A rejected requirement is closed, but it was not done. Other rules, for
% example the assessed security requirements and the assessed compliance
% requirements of ismsa, then do not count it as done work or as a complete
% verification.
closedNotApplicable(Requirement) :-
  base_projectCardType(Requirement, "secdeva/cardTypes/requirement"),
  field(Requirement, "workflowState", "Closed as rejected").

% The security requirement register lists every assessed security requirement
% of the project, but its "Requirement review" setting reaches only the
% requirements below the register: ismsa reads the setting from the cards above
% a requirement. A requirement elsewhere in the project that has another
% setting than the register fails a policy check, unless the requirement or a
% card above it overrides the setting.
policyCheckFailure(Requirement, "Security requirements", "Requirement review differs from the register", "The requirement is not below the security requirement register, so the \"Requirement review\" setting of the register does not apply to it. Move the requirement below the register, or set \"Requirement review\" on the requirement.", "ismsa/fieldTypes/requirementReview") :-
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedSecurityRequirement"),
  secdeva_registerMember(Requirement, Register),
  field(Register, "base/fieldTypes/identifier", "secdeva_register_security-requirements"),
  field(Register, "ismsa/fieldTypes/requirementReview", RegisterSetting),
  field(Requirement, "ismsa/fieldTypes/requirementReview", Setting),
  Setting != RegisterSetting,
  not fieldOverride(Requirement, "ismsa/fieldTypes/requirementReview", _),
  not fieldOverride(Above, "ismsa/fieldTypes/requirementReview", _) : ancestor(Requirement, Above).
