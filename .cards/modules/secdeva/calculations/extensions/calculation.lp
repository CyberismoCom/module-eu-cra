% Extension modules can define installable extensions to cards with following kinds of facts:

% This is the legacy format, for secdeva/cardTypes/project:
%
% secdeva_installableExtension(
%     ExtensibleCardIdentifier,   % identifier of the card that can be extended
%     ModuleDescription,          % display name of the module that introduces an extension
%     Template,                   % the template that includes the extensions
%     ButtonLabel,                % button label for instantiating the extensions
%     ExampleIdentifier           % an example of an identifier of an extension, for checking whether the extension has been installed
% ).

% This is the new format, for secdeva/cardTypes/project2. 
% The checking is done based on the templateCard fields
%
% secdeva_installableExtension(
%     ExtensibleCardIdentifier,   % identifier of the card that can be extended
%     ModuleDescription,          % display name of the module that introduces an extension
%     Template,                   % the template that includes the extensions
%     ButtonLabel                 % button label for instantiating the extensions
% ).

% The secure development library: controls for teams that write or change
% software. The core controls are in secdeva/templates/project2. The control
% "Manage development tools" is in a template of its own, so that a project
% that was created before the control existed gets a button that adds it.

secdeva_installableExtension(
    "secdeva_register_design-controls",
    "the secure development library",
    "secdeva/templates/secureDevelopmentDesign",
    "Add the secure development design activities"
).

secdeva_installableExtension(
    "secdeva_register_implementation-controls",
    "the secure development library",
    "secdeva/templates/secureDevelopmentImplementation",
    "Add the secure development implementation activities"
).

secdeva_installableExtension(
    "secdeva_register_releases-controls",
    "the secure development library",
    "secdeva/templates/secureDevelopmentReleases",
    "Add the secure development release activities"
).

secdeva_installableExtension(
    "secdeva_register_verification-controls",
    "the secure development library",
    "secdeva/templates/secureDevelopmentVerification",
    "Add the secure development verification activities"
).

secdeva_installableExtension(
    "secdeva_register_design-controls",
    "the secure development library",
    "secdeva/templates/secureDevelopmentTools",
    "Add the activity Manage development tools"
).

% The baseline security requirements: one card for each baseline requirement, with the
% identifiers that compliance modules (for example eucra and the ENISA
% playbooks) map their requirements to. The register shows the button until a
% card with the identifier of the first baseline requirement is below it.

secdeva_installableExtension(
    "secdeva_register_security-requirements",
    "the baseline security requirements",
    "secdeva/templates/baselineSecurityRequirements",
    "Add the baseline security requirements",
    "secdeva_security-requirement_no-known-exploitable-vulnerabilities"
).

%
% Extensions in a project (the format with four arguments)
%
% secdeva_extensionPoint(Project, Template, Card): the card of the project
% that the template extends.
% secdeva_extensionAdded(Project, Template): a card of the project under the
% extension point was created from the template. A card of a subproject under
% the extension point does not count. The "templateCardKey" field holds the key as
% a constant, like the card keys in ancestor/2 (cyberismo 1.5.0 and later).
% secdeva_extensionToAdd(Project, Template, Card): the template is not added,
% and a button can create it under Card.
%

secdeva_extensionPoint(Project, Template, Card) :-
    secdeva_installableExtension(Identifier, _, Template, _),
    field(Card, "base/fieldTypes/identifier", Identifier),
    secdeva_closestProject(Card, Project).

secdeva_extensionAdded(Project, Template) :-
    secdeva_extensionPoint(Project, Template, Point),
    ancestor(Card, Point),
    secdeva_closestProject(Card, Project),
    field(Card, "templateCardKey", TemplateCard),
    ancestor(TemplateCard, Template).

secdeva_extensionToAdd(Project, Template, Card) :-
    secdeva_extensionPoint(Project, Template, Card),
    not secdeva_extensionAdded(Project, Template).

% secdeva_libraryPartToAdd(Project, Library, Template, Card): a part of a
% library that the project does not have. One button adds all parts of a
% library.

secdeva_libraryPartToAdd(Project, Library, Template, Card) :-
    secdeva_installableExtension(_, Library, Template, _),
    secdeva_extensionToAdd(Project, Template, Card).
