selectAll.

% The development projects that need an update
% (secdeva/calculations/projectUpdate)

result(Project) :- secdeva_projectNeedsUpdate(Project).

childResult(Project, Register, "registersToMove") :-
  result(Project),
  secdeva_phaseRegisterToMove(Project, Register, _).
childObject(Register, Phase, "phase") :-
  secdeva_phaseRegisterToMove(_, Register, Phase).

childResult(Project, Card, "titlesToUpdate") :-
  result(Project),
  secdeva_titleToUpdate(Project, Card, _).
resultField(Card, "newTitle", Title, "shortText") :-
  secdeva_titleToUpdate(_, Card, Title).

childResult(Project, (Card, Field), "fieldsToSet") :-
  result(Project),
  secdeva_fieldToSet(Project, Card, Field, _).
resultField((Card, Field), "card", Card, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, _).
resultField((Card, Field), "field", Field, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, _).
resultField((Card, Field), "value", Value, "shortText") :-
  secdeva_fieldToSet(_, Card, Field, Value).

resultField(Project, "projectCardOutdated", "true", "shortText") :-
  result(Project),
  secdeva_projectCardOutdated(Project).

childResult(Project, Card, "removedTemplateCards") :-
  result(Project),
  secdeva_removedTemplateCard(Project, Card).

% The register card types
%
% Before v1.6.1, these registers of the template had the card type
% secdeva/cardTypes/register. No action and no tool changes the card type of a
% card, so the rules that use the current card types do not see these
% registers. For example, the phase registers do not move, because the
% internal controls register is not found. The skill names them.

secdevaSkill_templateRegisterType("secdeva_register_internal-controls", "secdeva/cardTypes/internalControlRegister").
secdevaSkill_templateRegisterType("secdeva_register_assets", "secdeva/cardTypes/assetRegister").
secdevaSkill_templateRegisterType("secdeva_register_security-requirements", "secdeva/cardTypes/securityRequirementRegister").
secdevaSkill_templateRegisterType("secdeva_register_compliance-controls", "secdeva/cardTypes/complianceControlRegister").
secdevaSkill_templateRegisterType("secdeva_register_technology-assessments", "secdeva/cardTypes/technologyAssessmentRegister").
secdevaSkill_templateRegisterType("secdeva_register_solution-structure", "secdeva/cardTypes/solutionStructureRegister").

secdevaSkill_oldCardType(Project, Register, CardType) :-
  result(Project),
  secdevaSkill_templateRegisterType(Identifier, CardType),
  field(Register, "base/fieldTypes/identifier", Identifier),
  projectCard(Register),
  not base_projectCardType(Register, CardType),
  secdeva_closestProject(Register, Project),
  not secdeva_outerProject(Register, Project).

childResult(Project, Register, "oldCardTypes") :-
  secdevaSkill_oldCardType(Project, Register, _).
% selectAll gives each register its stored card type in the field cardType.
% templateCardType is the card type that the current template uses.
resultField(Register, "templateCardType", CardType, "shortText") :-
  secdevaSkill_oldCardType(_, Register, CardType).

childResult(Project, Page, "earlierDescription") :-
  result(Project),
  secdeva_earlierDescriptionPage(Project, Page).

% The registers under "Registers", in the order in which the phases use them
% (secdeva_registerPlace in secdeva/calculations/registerPlaces). The skill
% lists them only when a register is out of order.

childResult(Project, Register, "registerOrder") :-
  result(Project),
  secdeva_registerOutOfOrder(Project, _),
  secdeva_registerPlace(Project, Register, _, _).
resultField(Register, "placeOrder", N, "integer") :-
  childResult(Project, Register, "registerOrder"),
  secdeva_registerPlace(Project, Register, (N, _), _).

order(2, "registerOrder", 1, "placeOrder", "ASC").
