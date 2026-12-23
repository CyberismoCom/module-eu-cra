%
% Mapping facts for security requirements, compliance requirements, and controls.
%
% Extension modules (for example eucra, enisasbd, or a PBRA module) give facts
% by identifier. These rules turn the facts into links inside the development
% project, so that the cards of one project are linked to each other and not to
% the cards of another project.
%
% secdeva_partOf(PartIdentifier, RequirementIdentifier)
%   A detailed security requirement is a part of a more general one, for example
%   an own component capability is a part of an essential security requirement.
%
% secdeva_implements(ImplementationIdentifier, RequirementIdentifier, Description)
%   A control or a security requirement implements a compliance requirement, for
%   example an essential security requirement implements an ENISA playbook.
%   Description says which part of the requirement it implements. It can be "".
%

%
% Parts of requirements
%
% The link type is ismsa/linkTypes/partOfRequirement. In ismsa, a part is a
% condition of the requirement that it is a part of, and not a verification. A
% part that is open or failing holds the general requirement back. A part that
% is OK does not verify it: the general requirement needs a verification of its
% own.

link(Part, Requirement, "ismsa/linkTypes/partOfRequirement") :-
  secdeva_partOf(PartIdentifier, RequirementIdentifier),
  field(Part, "base/fieldTypes/identifier", PartIdentifier),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  secdeva_closestProject(Part, Project),
  secdeva_closestProject(Requirement, Project).

%
% Implementations
%

% Inside one development project

link(Implementation, Requirement, "ismsa/linkTypes/implements") :-
  secdeva_implements(ImplementationIdentifier, RequirementIdentifier, _),
  field(Implementation, "base/fieldTypes/identifier", ImplementationIdentifier),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  secdeva_closestProject(Implementation, Project),
  secdeva_closestProject(Requirement, Project).

% A central control is not in the project, but in the governance programme of
% the project: the programme that contains the project, or the programme that
% the project is linked to (ismsa_programmeOf). If the project has no card with
% the identifier, the control of that programme implements the requirement.

secdeva_implementationInProject(Project, ImplementationIdentifier) :-
  secdeva_implements(ImplementationIdentifier, _, _),
  field(Card, "base/fieldTypes/identifier", ImplementationIdentifier),
  secdeva_closestProject(Card, Project).

link(Implementation, Requirement, "ismsa/linkTypes/implements") :-
  secdeva_implements(ImplementationIdentifier, RequirementIdentifier, _),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  secdeva_closestProject(Requirement, Project),
  not secdeva_implementationInProject(Project, ImplementationIdentifier),
  ismsa_programmeOf(Requirement, Home),
  field(Implementation, "base/fieldTypes/identifier", ImplementationIdentifier),
  ismsa_closestHome(Implementation, Home),
  not secdeva_closestProject(Implementation, _).

% A mapped implementation is missing when a compliance requirement of the
% project has no card with the identifier, neither in the project nor in the
% closest home. This happens when a team deletes a security requirement, or
% creates the compliance requirements without it. ismsa then keeps the
% compliance requirement "Not started", so that it is not OK on the rest of its
% implementation. The fact gives the identifier of the missing card, and ismsa
% names it in the explanation.

secdeva_implementationLinked(Requirement, ImplementationIdentifier) :-
  link(Implementation, Requirement, "ismsa/linkTypes/implements"),
  field(Implementation, "base/fieldTypes/identifier", ImplementationIdentifier).

ismsa_missingImplementation(Requirement, ImplementationIdentifier) :-
  secdeva_implements(ImplementationIdentifier, RequirementIdentifier, _),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedComplianceRequirement"),
  secdeva_closestProject(Requirement, _),
  not secdeva_implementationLinked(Requirement, ImplementationIdentifier),
  not ismsa_externalImplementation(Requirement, ImplementationIdentifier).

% A governance programme in another workspace assesses the programme
% implementations (ismsa_programmeImplementation) of the requirements of the
% project. They are external, not missing. A card of the project with the same
% identifier still wins. ismsa_programmeExternal(Requirement) holds when a
% project above the requirement declares the programme in another workspace,
% and the requirement has no programme in this workspace. ismsa uses the same
% predicate for its planned controls, so the two mappings agree. A legacy
% project (secdeva/cardTypes/project) inside a project2 that is linked to a
% programme here keeps its requirements out.

ismsa_externalImplementation(Requirement, ImplementationIdentifier) :-
  secdeva_implements(ImplementationIdentifier, RequirementIdentifier, _),
  ismsa_programmeImplementation(ImplementationIdentifier),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedComplianceRequirement"),
  ismsa_programmeExternal(Requirement),
  not secdeva_implementationLinked(Requirement, ImplementationIdentifier).
