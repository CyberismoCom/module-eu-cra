%
% The CRA programme library of the ISMS home (ismsa/templates/moduleHome2)
%
% This calculation holds facts only. The rules that use them are in ismsa:
% ismsa/calculations/extensions (installation), ismsa/calculations/centralControls (the CRA
% guidance in the central controls), and ismsa/calculations/assessedComplianceRequirement
% (planned implementation and assessment).
%

% The central controls of the home show their CRA guidance when this module is installed.

ismsa_craGuidance.

%
% Installation
%
% The CRA requirements of the organisation go to the compliance register of the home. The
% part is offered only in a home with the control register of the new home, because the
% requirements need its central controls.
%

ismsa_installableExtension(
    "ismsa_register_compliance",
    "the CRA programme library",
    "eucra/templates/craOrganisationRequirements",
    "Add the CRA requirements of the organisation",
    "eucra_register_cra-organisation"
).

ismsa_libraryForNewHomes("eucra/templates/craOrganisationRequirements").

ismsa_libraryRank("the CRA programme library", 6).

%
% Planned implementation of the CRA requirements of the organisation
%
% ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier): the control implements
% the requirement. The controls are in the library "Security response and compliance basics"
% of ismsa. While a planned control is not in the home, the requirement stays open.
%

ismsa_plannedImplementation("eucra_organisation_art-14-1", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-14-1", "ismsa_control_contact-with-authorities").
ismsa_plannedImplementation("eucra_organisation_art-14-3", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-14-3", "ismsa_control_contact-with-authorities").
ismsa_plannedImplementation("eucra_organisation_art-14-8", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_art-13-6", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("eucra_organisation_annex-I-2-5", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_annex-I-2-6", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_art-13-17", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("eucra_organisation_art-13-13", "ismsa_control_protect-records").
ismsa_plannedImplementation("eucra_organisation_art-13-22", "ismsa_control_contact-with-authorities").
