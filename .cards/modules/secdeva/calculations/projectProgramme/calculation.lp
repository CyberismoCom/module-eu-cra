%
% The governance programme of a security project
%
% A security project gets the shared activities of its governance programme (see
% ismsa/calculations/programme and secdeva/calculations/requirementMapping). The
% project finds its programme in one of these ways:
%
% 1. The project is inside the programme.
% 2. The project is not inside a programme, and the workspace has exactly one
%    programme. The project is linked to it automatically with
%    ismsa/linkTypes/governedBy.
% 3. The field "Governance programme" (secdeva/fieldTypes/governanceProgramme)
%    says "In another workspace", or the field is empty and the closest project
%    above says so. The programme there assesses the shared activities.
%
% With no programme, or with several programmes and no programme above the
% project, the shared activities that the project needs are missing.
%

secdeva_securityProject(Project) :-
  secdeva_closestProject(Project, Project).

secdeva_programmeCount(Count) :-
  Count = #count { Home : base_projectCardType(Home, "ismsa/cardTypes/moduleHome") }.

% A project inside another project gets the programme of the outer project, so
% only the outermost project is linked.

secdeva_outermostProject(Project) :-
  secdeva_securityProject(Project),
  not secdeva_securityProject(Outer) : ancestor(Project, Outer).

link(Project, Home, "ismsa/linkTypes/governedBy") :-
  secdeva_outermostProject(Project),
  not ismsa_closestHome(Project, _),
  secdeva_programmeCount(1),
  base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

% A programme in another workspace. secdeva declares it from the field, and
% ismsa_programmeExternal holds when the project has no programme in this
% workspace. A project inside another project, with the field empty, has the
% setting of the closest project above it.

ismsa_programmeExternalDeclared(Project) :-
  secdeva_securityProject(Project),
  field(Project, "secdeva/fieldTypes/governanceProgramme", "elsewhere").

ismsa_programmeExternalDeclared(Project) :-
  secdeva_securityProject(Project),
  not field(Project, "secdeva/fieldTypes/governanceProgramme", _),
  parent(Project, Parent),
  secdeva_closestProject(Parent, Outer),
  ismsa_programmeExternalDeclared(Outer).

%
% Checks of the field "Governance programme"
%

policyCheckFailure(
  Project,
  "Governance programme",
  "Governance programme not found",
  "The field says that the governance programme is in this workspace, but the workspace has no governance programme. Create the governance programme, or change the field.",
  "secdeva/fieldTypes/governanceProgramme"
) :-
  secdeva_securityProject(Project),
  field(Project, "secdeva/fieldTypes/governanceProgramme", "here"),
  not ismsa_programmeOf(Project, _),
  secdeva_programmeCount(0).

policyCheckFailure(
  Project,
  "Governance programme",
  "Governance programme not found",
  "The field says that the governance programme is in this workspace, but the workspace has several governance programmes. Move the project into its governance programme.",
  "secdeva/fieldTypes/governanceProgramme"
) :-
  secdeva_securityProject(Project),
  field(Project, "secdeva/fieldTypes/governanceProgramme", "here"),
  not ismsa_programmeOf(Project, _),
  secdeva_programmeCount(Count),
  Count > 1.

notification(
  Project,
  "Governance programme",
  "Several governance programmes",
  "The workspace has several governance programmes, so the project is not linked to one. Move the project into its governance programme."
) :-
  secdeva_outermostProject(Project),
  not ismsa_programmeOf(Project, _),
  not field(Project, "secdeva/fieldTypes/governanceProgramme", "elsewhere"),
  not field(Project, "secdeva/fieldTypes/governanceProgramme", "here"),
  secdeva_programmeCount(Count),
  Count > 1.

notification(
  Project,
  "Governance programme",
  "Governance programme in this workspace",
  "This project is in a governance programme or linked to one. The scores use that programme, not the one in another workspace."
) :-
  secdeva_securityProject(Project),
  field(Project, "secdeva/fieldTypes/governanceProgramme", "elsewhere"),
  ismsa_programmeOf(Project, _).
