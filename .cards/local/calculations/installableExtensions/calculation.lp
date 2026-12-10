% The EU CRA library: the CRA controls of a project2. The deprecated template
% eucra/templates/essentialRequirements is not part of the library. The CRA
% requirements below replace it.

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

% The CRA requirements of a project, with the CRA compliance score. The
% compliance register of a project shows the button.

secdeva_installableExtension(
    "secdeva_register_compliance-controls",
    "the EU CRA library",
    "eucra/templates/craRequirements",
    "Add the CRA requirements",
    "eucra_register_cra-requirements"
).
