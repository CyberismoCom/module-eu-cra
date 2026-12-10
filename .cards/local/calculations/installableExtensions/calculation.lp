% The EU CRA library: the CRA controls and the CRA requirements of a project2.
% The deprecated template eucra/templates/essentialRequirements is not part of
% the library. The CRA requirements below replace it.

secdeva_installableExtension(
    "secdeva_register_design-controls",
    "the EU CRA library",
    "eucra/templates/design2",
    "Add new design controls"
).

secdeva_installableExtension(
    "secdeva_register_implementation-controls",
    "the EU CRA library",
    "eucra/templates/implementation2",
    "Add new implementation controls"
).

% The CRA requirements of a project, with the CRA compliance score. The fact
% with four arguments makes the template a part of the library, so the
% guided set-up and the library button add it. The fact with five arguments
% gives the compliance register of a project its button
% (secdeva/reports/installableExtensions).

secdeva_installableExtension(
    "secdeva_register_compliance-controls",
    "the EU CRA library",
    "eucra/templates/craRequirements",
    "Add the CRA requirements"
).

secdeva_installableExtension(
    "secdeva_register_compliance-controls",
    "the EU CRA library",
    "eucra/templates/craRequirements",
    "Add the CRA requirements",
    "eucra_register_cra-requirements"
).

% The question of the guided set-up of a project2
% (secdeva/calculations/projectSteps). A "yes" requires the EU CRA library.
% The field secdeva/fieldTypes/projectCra is in secdeva/cardTypes/project2,
% because a module cannot add a field to a card type of another module.
% secdeva asks the question about software with the ordinal 1.

secdeva_projectQuestion(2, "secdeva/fieldTypes/projectCra",
    "Must the product meet the EU Cyber Resilience Act (CRA)?").
secdeva_projectQuestionAdds("secdeva/fieldTypes/projectCra",
    "the EU CRA library").
