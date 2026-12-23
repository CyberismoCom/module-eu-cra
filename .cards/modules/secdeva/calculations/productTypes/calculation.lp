%
% Product types of a project
%
% The security requirement register of a project has the field
% secdeva/fieldTypes/productTypes. Each baseline security requirement shows
% notes for the selected product types (secdeva/reports/baselineSecurityRequirement).
%

% secdeva_productType(Type, DisplayName)
secdeva_productType("device", "Device").
secdeva_productType("cloudService", "Cloud service").
secdeva_productType("mobileApp", "Mobile app").
secdeva_productType("desktopApp", "Desktop app").
secdeva_productType("otSolution", "OT solution").

% secdeva_productTypeRegister(Project, Register): a security requirement
% register of the project. It holds the product types.
secdeva_productTypeRegister(Project, Register) :-
    base_projectCardType(Register, "secdeva/cardTypes/securityRequirementRegister"),
    secdeva_closestProject(Register, Project).

% secdeva_projectProductType(Project, Type): a product type of the project
secdeva_projectProductType(Project, Type) :-
    secdeva_productTypeRegister(Project, Register),
    field(Register, "secdeva/fieldTypes/productTypes", Type).

% secdeva_projectHasBaselineRequirements(Project): the project has the baseline requirements. The
% first baseline requirement stands for the set, as on the install button of the register.
secdeva_projectHasBaselineRequirements(Project) :-
    field(Card, "base/fieldTypes/identifier", "secdeva_security-requirement_no-known-exploitable-vulnerabilities"),
    secdeva_closestProject(Card, Project).

notification(Register, "Security requirements", "Product types not selected",
    "The project has the baseline security requirements, but no product type is selected. Select the product types in the section \"Product types\", so that each baseline requirement shows how it applies to the product.") :-
    secdeva_productTypeRegister(Project, Register),
    secdeva_projectHasBaselineRequirements(Project),
    not secdeva_projectProductType(Project, _).
