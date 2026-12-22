%
% Updating a development project to the current template
%
% A project keeps the cards of the template version it was created from. The
% content of most cards comes from reports, so it changes with the module.
% These rules find the rest, in a project2 that was created from an earlier
% version of the template:
%
% - the changes that need no decision, which the button of
%   secdeva/reports/projectUpdate does in one click: the phase registers move
%   under their phases, the default titles that changed, the empty settings
%   of the security issue register, the order of the registers
%   (secdeva_registerRank in secdeva/calculations/registerPlaces), and the
%   content of the project card, whose earlier text the button keeps on a
%   page,
% - the changes that need a decision of the user, which the skill
%   secdeva/skills/projectUpdate guides an assistant through: the page with
%   the earlier text, and the cards that the template no longer has,
% The register card types of the template before v1.6.1, which no action
% can change, are found only by the query of the skill.
%

%
% The phase registers
%
% In a project from an earlier template, the phase registers are under the
% internal controls register. secdeva_phaseRegisterToMove(Project, Register,
% Phase) pairs such a phase register with the phase of the same project. The
% button moves it under the phase and renames it "Activities". A phase
% register with no phase, or with two phases of the same identifier, does not
% move.
%
% A phase register that contains a subproject moves too. The subproject moves
% with it, and its parent project stays the same, because the phase is in the
% same project. The tree still shows the subproject, now under the phase.
%

% A project inside a project of the other card type
%
% secdeva_closestProject has one set of rules for secdeva/cardTypes/project
% and one for secdeva/cardTypes/project2, and each set ignores the other card
% type. A card in a project of one type inside a project of the other type
% therefore has two closest projects. The inner one is the real one. The rules
% of the update do not count the card in the outer project. This predicate has
% atoms only in such mixed projects.

secdeva_outerProject(Card, Outer) :-
  secdeva_closestProject(Card, Inner),
  secdeva_closestProject(Card, Outer),
  Inner != Outer,
  ancestor(Inner, Outer).

secdeva_phaseOfProject(Project, PhaseIdentifier, Phase) :-
  secdeva_copyProgressMetric(_, PhaseIdentifier),
  field(Phase, "base/fieldTypes/identifier", PhaseIdentifier),
  projectCard(Phase),
  secdeva_closestProject(Phase, Project),
  not secdeva_outerProject(Phase, Project).

secdeva_phaseOfProjectNotUnique(Project, PhaseIdentifier) :-
  secdeva_phaseOfProject(Project, PhaseIdentifier, Phase),
  secdeva_phaseOfProject(Project, PhaseIdentifier, OtherPhase),
  Phase != OtherPhase.

secdeva_phaseRegisterToMove(Project, Register, Phase) :-
  base_projectCardType(ControlRegister, "secdeva/cardTypes/internalControlRegister"),
  parent(Register, ControlRegister),
  projectCard(Register),
  field(Register, "base/fieldTypes/identifier", Identifier),
  secdeva_copyProgressMetric(Identifier, PhaseIdentifier),
  secdeva_closestProject(Register, Project),
  not secdeva_outerProject(Register, Project),
  secdeva_project2(Project),
  secdeva_phaseOfProject(Project, PhaseIdentifier, Phase),
  not secdeva_phaseOfProjectNotUnique(Project, PhaseIdentifier).

%
% The titles
%
% secdeva_templateTitleChange(Identifier, OldTitle, NewTitle): the template
% changed the title of the card with the identifier. The button changes only a
% title that is still the old title of the template, so the titles that users
% wrote stay.
%

secdeva_templateTitleChange("secdeva_control_scope-secure-development-activities", "Scope secure development activities", "Decide which activities are needed").
secdeva_templateTitleChange("secdeva_control_scope-secure-development-activities", "Scope the security activities", "Decide which activities are needed").
secdeva_templateTitleChange("secdeva_control_3rd-party-technologies", "Manage 3rd party technologies", "Manage third-party technologies").
secdeva_templateTitleChange("secdeva_control_software-update-management", "Manage 3rd party software updates", "Manage third-party software updates").
secdeva_templateTitleChange("secdeva_control_vulnerability-management", "Manage 3rd party vulnerabilities", "Manage third-party vulnerabilities").

secdeva_titleToUpdate(Project, Card, NewTitle) :-
  secdeva_templateTitleChange(Identifier, OldTitle, NewTitle),
  field(Card, "base/fieldTypes/identifier", Identifier),
  field(Card, "title", OldTitle),
  projectCard(Card),
  secdeva_closestProject(Card, Project),
  not secdeva_outerProject(Card, Project),
  secdeva_project2(Project).

%
% The settings
%
% secdeva_templateSetting(CardType, Field, Value): the template sets the field
% of the card type to the value. The template before v1.6.1 did not set the
% severities of the security issue register. The button sets a field that has
% no value to the value of the template.
%

secdeva_templateSetting("secdeva/cardTypes/securityIssueRegister", "secdeva/fieldTypes/acceptableSeverity", "low").
secdeva_templateSetting("secdeva/cardTypes/securityIssueRegister", "secdeva/fieldTypes/deferrableSeverity", "medium").

secdeva_fieldHasValue(Card, Field) :-
  secdeva_templateSetting(_, Field, _),
  field(Card, Field, Value),
  Value != "".

secdeva_fieldToSet(Project, Card, Field, Value) :-
  secdeva_templateSetting(CardType, Field, Value),
  base_projectCardType(Card, CardType),
  not secdeva_fieldHasValue(Card, Field),
  secdeva_closestProject(Card, Project),
  not secdeva_outerProject(Card, Project),
  secdeva_project2(Project).

secdeva_projectButtonUpdate(Project) :- secdeva_phaseRegisterToMove(Project, _, _).
secdeva_projectButtonUpdate(Project) :- secdeva_titleToUpdate(Project, _, _).
secdeva_projectButtonUpdate(Project) :- secdeva_fieldToSet(Project, _, _, _).
secdeva_projectButtonUpdate(Project) :- secdeva_projectCardOutdated(Project).
secdeva_projectButtonUpdate(Project) :- secdeva_registerOutOfOrder(Project, _).

%
% The project card
%
% In the current template, the project card shows the guided set-up and then
% the dashboard, from reports. In the earlier templates, it has text that the
% users completed. New projects get the field "Guided set-up" from the
% template, so a project2 without the field has the earlier content.
%
% The button keeps that text: it creates a page under the project card,
% copies the content of the project card to the page, and then copies the
% content of the project card of the template (secdeva_project2TemplateCard)
% to the project card, and sets "Guided set-up" to false. The skill helps the
% user to tidy the page: secdeva_earlierDescriptionPage(Project, Page). The
% project needs an update while it has the page with this title under the
% project card. A user who keeps the page gives it another title.
%

secdeva_projectCardOutdated(Project) :-
  secdeva_project2(Project),
  not field(Project, "secdeva/fieldTypes/guidedSetUp", _).

secdeva_project2TemplateCard(secdeva_hfh3g4u2).

secdeva_earlierDescriptionTitle("Earlier project description").

secdeva_earlierDescriptionPage(Project, Page) :-
  secdeva_earlierDescriptionTitle(Title),
  base_projectCardType(Page, "base/cardTypes/page"),
  field(Page, "title", Title),
  parent(Page, Project),
  secdeva_project2(Project).

%
% The cards that the template no longer has
%
% The current template has no "Getting started" page, and the project card
% shows what the "Status & next steps" page showed. Removing a card is a
% decision of the user, and no action can remove a card, so the skill asks.
%

secdeva_templateRemovedCard("secdeva_getting-started").
secdeva_templateRemovedCard("secdeva_status-and-next-steps").

secdeva_removedTemplateCard(Project, Card) :-
  secdeva_templateRemovedCard(Identifier),
  field(Card, "base/fieldTypes/identifier", Identifier),
  projectCard(Card),
  secdeva_closestProject(Card, Project),
  not secdeva_outerProject(Card, Project),
  secdeva_project2(Project).

%
% The skill
%
% The skill is enabled for each project that needs an update, and for the
% whole project while one of them does, so that an assistant finds it. The
% register card types do not enable it, because the skill cannot change
% them. The skill names them when it is enabled for other reasons.
%

secdeva_projectNeedsUpdate(Project) :- secdeva_projectButtonUpdate(Project).
secdeva_projectNeedsUpdate(Project) :- secdeva_removedTemplateCard(Project, _).
secdeva_projectNeedsUpdate(Project) :- secdeva_earlierDescriptionPage(Project, _).

enableSkill("secdeva/skills/projectUpdate") :- secdeva_projectNeedsUpdate(_).
enableSkill("secdeva/skills/projectUpdate", Project) :- secdeva_projectNeedsUpdate(Project).
