secdeva_installableExtension(
    "secdeva_register_design-controls",
    "Cyberismo EU CRA Essentials Module",
    "eucra/templates/design2",
    "Add new design controls"
).

secdeva_installableExtension(
    "secdeva_register_implementation-controls",
    "Cyberismo EU CRA Essentials Module",
    "eucra/templates/implementation2",
    "Add new implementation controls"
).

secdeva_installableExtension(
    "secdeva_register_security-requirements",
    "Cyberismo EU CRA Essentials Module",
    "eucra/templates/essentialRequirements",
    "Add new essential security requirements"
).

% The CRA requirements of a project, with the CRA compliance score. The
% compliance register of a project shows the button.

secdeva_installableExtension(
    "secdeva_register_compliance-controls",
    "Cyberismo EU CRA Essentials Module",
    "eucra/templates/craRequirements",
    "Add the CRA requirements",
    "eucra_register_cra-requirements"
).
