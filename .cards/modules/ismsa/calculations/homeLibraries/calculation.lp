%
% Libraries of the ISMS home (ismsa/templates/moduleHome2)
%
% This calculation holds facts only. The rules that use them are in
% ismsa/calculations/centralControls (evidence, evidence locations, and scoping),
% ismsa/calculations/extensions (installation), and
% ismsa/calculations/assessedComplianceRequirement (planned implementation).
%
% An extension module adds a library with the same facts, for example the CRA programme
% library of eucra or the ISO/IEC 27001 library of ismsb.
%

%
% Installation
%
% Each part of a library is a template. A part is in the home when a card with the example
% identifier is in the home.
%

% A library brings its controls to the control register and its registers to the home card.
% The planned evidence, such as the processes, is created with the buttons in the controls.
% A library has one button on the home card of the new home. The button adds all parts of the
% library that are missing, each to its extension point (the action macro, since 2026-12-02).
% The report ismsa/reports/homeContent shows the buttons of the libraries that the answers
% on the home card require (ismsa/calculations/libraryChoice). The button label of a fact is
% used only by ismsa/reports/installExtension, on the registers of the old home.

% The security response and compliance basics library has the six basic central controls. A
% team under an existing ISMS that already does them can leave this library out.

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the security response and compliance basics library",
    "ismsa/templates/securityResponseAndComplianceControls",
    "Add the security response and compliance basics activities",
    "ismsa_control_receive-security-issue-notifications"
).

% The list "Security roles" and its five roles are two parts (E20-D62). In a programme made before the
% list, the roles are under the review of the role assignments. The button then adds only the
% list, and moves the existing roles to it (ismsa_roleToMove in ismsa/calculations/homeStructure).
% Any of the five roles in the programme means that the part is there.

ismsa_installableExtension(
    "ismsa_home",
    "the security response and compliance basics library",
    "ismsa/templates/securityRoleList",
    "Add the Security roles list",
    "ismsa_register_security-roles"
).

ismsa_installableExtension(
    "ismsa_register_security-roles",
    "the security response and compliance basics library",
    "ismsa/templates/centralSecurityRoles",
    "Add the security roles",
    "ismsa_role_security-lead"
).

ismsa_libraryPartIdentifier("ismsa/templates/centralSecurityRoles", "ismsa_role_product-security-operations").
ismsa_libraryPartIdentifier("ismsa/templates/centralSecurityRoles", "ismsa_role_incident-response-lead").
ismsa_libraryPartIdentifier("ismsa/templates/centralSecurityRoles", "ismsa_role_external-communications").
ismsa_libraryPartIdentifier("ismsa/templates/centralSecurityRoles", "ismsa_role_compliance").

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the information security management basics library",
    "ismsa/templates/informationSecurityManagementControls",
    "Add the information security management activities",
    "ismsa_control_isms-scope-and-context"
).

ismsa_installableExtension(
    "ismsa_home",
    "the information security management basics library",
    "ismsa/templates/informationSecurityManagementRegisters",
    "Add the information security management lists",
    "ismsa_register_security-targets"
).

% The activity for the nonconformities and the improvements came in version 1.17.0 (E20-D20). It
% is a part of its own, so that the button of the library adds it also to a programme that has the
% earlier parts of the library. Its list "Improvements" is in the template of a new programme
% (ismsa/templates/moduleHome2). The list is the planned evidence of the activity, so in an older
% programme the button of the library creates it (ismsa_libraryListToAdd in
% ismsa/calculations/extensions, E20-D30), and so does the button of the activity.

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the information security management basics library",
    "ismsa/templates/improvementActivity",
    "Add the activity for nonconformities and improvements",
    "ismsa_control_handle-nonconformities-and-improvements"
).

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the asset and risk management library",
    "ismsa/templates/assetAndRiskManagementControls",
    "Add the asset and risk management activities",
    "ismsa_control_manage-assets"
).

ismsa_installableExtension(
    "ismsa_home",
    "the asset and risk management library",
    "ismsa/templates/assetAndRiskRegisters",
    "Add the Assets and Risks lists",
    "ismsa_register_assets"
).

% The list "Own controls" (2026-12-22, review of Suvi) is a part of its own, so that the button of the
% library adds it also to a programme that has the Assets and Risks lists.

ismsa_installableExtension(
    "ismsa_home",
    "the asset and risk management library",
    "ismsa/templates/ownControlList",
    "Add the Own controls list",
    "ismsa_register_own-controls"
).

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the security operations basics library",
    "ismsa/templates/securityOperations",
    "Add the security operations activities",
    "ismsa_control_operate-security-monitoring"
).

ismsa_installableExtension(
    "ismsa_register_compliance",
    "the NIS2 basics library",
    "ismsa/templates/nis2Requirements",
    "Add the NIS2 requirements",
    "ismsa_register_nis2"
).

% The AI use basics library (2026-11-25) has its controls, the register "AI tools", and the EU AI
% Act requirements. The register goes under the supporting assets of the asset register. So the
% library includes the asset and risk management library, which brings the asset register
% (2026-12-06).

ismsa_libraryIncludes("the AI use basics library", "the asset and risk management library").

% The information security management basics library includes the security response and compliance
% basics library (2026-12-21, review of Suvi). An ISMS needs the security roles (ISO/IEC 27001
% clause 5.3), the incident management process, and the protection of records (clause 7.5). The
% information security policy and the risk management process refer to the security roles and
% to the incident management process. In an older programme without the included library, the
% notice of the guided set-up names the missing activities, and the library button adds them.

ismsa_libraryIncludes("the information security management basics library",
    "the security response and compliance basics library").

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the AI use basics library",
    "ismsa/templates/aiUseControls",
    "Add the AI use activities",
    "ismsa_control_manage-ai-tools"
).

ismsa_installableExtension(
    "ismsa_register_supporting-assets",
    "the AI use basics library",
    "ismsa/templates/aiToolRegister",
    "Add the AI tools list",
    "ismsa_register_ai-tools"
).

% The list for the risks of the AI tools goes under the supporting asset risks (2026-12-22, review of
% Suvi). A programme made before version 1.17.0 has no identifier in its list "Supporting asset
% risks", so the part is not offered there, and the library is not shown as partly added.

ismsa_installableExtension(
    "ismsa_register_supporting-asset-risks",
    "the AI use basics library",
    "ismsa/templates/aiToolRiskList",
    "Add the list for the risks of the AI tools",
    "ismsa_register_ai-tool-risks"
).

ismsa_installableExtension(
    "ismsa_register_compliance",
    "the AI use basics library",
    "ismsa/templates/aiActRequirements",
    "Add the EU AI Act requirements",
    "ismsa_register_ai-act"
).

% The order of the libraries on the home card. A library without this fact comes after them.

ismsa_libraryRank("the security response and compliance basics library", 1).
ismsa_libraryRank("the information security management basics library", 2).
ismsa_libraryRank("the asset and risk management library", 3).
ismsa_libraryRank("the security operations basics library", 4).
ismsa_libraryRank("the NIS2 basics library", 5).
ismsa_libraryRank("the AI use basics library", 6).

% What each library covers, and where the rest comes from. The home card shows these in the
% section "Libraries", so that the user knows the limits of the home before choosing.
%
% ismsa_libraryCoverage(Library, Covers, NotCovered)

ismsa_libraryCoverage("the security response and compliance basics library",
    "The security roles, the channel for vulnerability reports, the notifications of vulnerabilities and incidents, the authority contacts, the records, and the changes in regulation. These are the duties of the organisation for the CRA and the reporting of NIS2.",
    "The duties for each product under the CRA, for example risk assessment, SBOM, technical documentation, and conformity assessment. Do them in the security projects of the secure development and EU CRA modules.").

ismsa_libraryCoverage("the information security management basics library",
    "A foundation for an ISMS: the scope and context, the security policy, the cryptography rules, the training, human resources security, the security targets, the security metrics, the security reviews, an annual security review with the top management, and the nonconformities and improvements. The library includes the security response and compliance basics library, with the security roles, the incident management process, and the protection of records.",
    "Certification to ISO/IEC 27001: the Statement of Applicability, the internal audit, the full management review, and the full Annex A. Add the ISO/IEC 27001 library for these.").

ismsa_libraryCoverage("the asset and risk management library",
    "The Assets, Risks, and Own controls lists, the processes for the assets and the risks, the yearly reviews of the lists, and the security of the suppliers.",
    "The controls of ISO/IEC 27001 Annex A to choose in the risk treatment, and the supplier agreements and the monitoring of supplier services (Annex A 5.20 and 5.22). These are in the ISO/IEC 27001 library.").

ismsa_libraryCoverage("the security operations basics library",
    "Basic security practices, vulnerabilities and updates, security monitoring, incident response exercises, business continuity and recovery, and access control with the access rights reviews.",
    "The full technical controls of ISO/IEC 27001 Annex A. These are in the ISO/IEC 27001 library.").

ismsa_libraryCoverage("the NIS2 basics library",
    "A checklist of the requirements of NIS2 Articles 20, 21(2), and 23, at a basic level, linked to the activities of the governance programme. A requirement stays open until its activities are in the programme.",
    "The extra duties of the national law, for example the sector rules and the details of the registration. Check the national law.").

ismsa_libraryCoverage("the AI use basics library",
    "The safe use of AI tools: the AI policy, the AI tools list with the assessment of each tool, a yearly review, AI literacy, and a checklist of the EU AI Act obligations for an organisation that uses AI (Articles 4, 5, 26, and 50). The AI tools are in the Assets list, so the library comes with asset and risk management.",
    "AI in the products of the organisation, and the obligations of the providers of AI systems. Do them in the security projects. The AI management system of ISO/IEC 42001 is not covered.").

% ismsa_libraryCoverageWithFramework(Library, Framework, NotCovered): the text "Does not cover" of the
% library in a programme that has the library of the framework (ismsa_frameworkLibrary/3 in
% ismsa/calculations/libraryChoice). ismsb gives the library for "iso27001". So the home card does
% not ask to add a library that the programme already has.

ismsa_libraryCoverageWithFramework("the information security management basics library", "iso27001",
    "The Statement of Applicability, the internal audit, the full management review, and the full Annex A of ISO/IEC 27001. The ISO/IEC 27001 library of this programme covers these. Certification also needs an audit by a certification body.").

ismsa_libraryCoverageWithFramework("the asset and risk management library", "iso27001",
    "The controls of ISO/IEC 27001 Annex A to choose in the risk treatment, and the supplier agreements and the monitoring of supplier services (Annex A 5.20 and 5.22). The ISO/IEC 27001 library of this programme covers these.").

ismsa_libraryCoverageWithFramework("the security operations basics library", "iso27001",
    "The full technical controls of ISO/IEC 27001 Annex A. The ISO/IEC 27001 library of this programme covers these.").

% ismsa_homeFrameworkAdded(Home, Framework): the programme has the library of the framework.

ismsa_homeFrameworkAdded(Home, Framework) :-
    ismsa_frameworkLibrary(Framework, Library, _),
    ismsa_libraryAdded(Home, Library).

% ismsa_homeLibraryNotCovered(Home, Library, NotCovered): the text "Does not cover" of the library
% in the programme (ismsa/reports/homeContent).

ismsa_homeLibraryNotCovered(Home, Library, NotCovered) :-
    ismsa_libraryCoverageWithFramework(Library, Framework, NotCovered),
    ismsa_homeFrameworkAdded(Home, Framework).

ismsa_homeLibraryNotCovered(Home, Library, NotCovered) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    ismsa_libraryCoverage(Library, _, NotCovered),
    not ismsa_libraryCoverageWithFramework(Library, Framework, _) : ismsa_homeFrameworkAdded(Home, Framework).

% The compliance register of the old home template has the same identifier as in the new home.
% A library that needs the controls of the new home is offered only in a home that has the
% control register of the new home ("ismsa_register_central-controls"), so that the old homes
% do not change.

ismsa_libraryForNewHomes("ismsa/templates/securityRoleList").
ismsa_libraryForNewHomes("ismsa/templates/centralSecurityRoles").
ismsa_libraryForNewHomes("ismsa/templates/nis2Requirements").
ismsa_libraryForNewHomes("ismsa/templates/ownControlList").
ismsa_libraryForNewHomes("ismsa/templates/aiUseControls").
ismsa_libraryForNewHomes("ismsa/templates/aiToolRegister").
ismsa_libraryForNewHomes("ismsa/templates/aiToolRiskList").
ismsa_libraryForNewHomes("ismsa/templates/aiActRequirements").


ismsa_libraryOfferedInHome(Template, Home) :-
    ismsa_installableExtension(_, _, Template, _, _),
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    not ismsa_libraryForNewHomes(Template).

ismsa_libraryOfferedInHome(Template, Home) :-
    ismsa_libraryForNewHomes(Template),
    ismsa_homeWithCentralControls(Home).

%
% The internal controls of the home
%
% ismsa_libraryControl(ControlIdentifier, Title, Library) names each control of the libraries,
% and the library that brings it. The report ismsa/reports/plannedImplementation
% uses these facts to tell which library is missing from a home.
%

ismsa_libraryControl("ismsa_control_assign-central-security-roles", "Assign the security roles", "the security response and compliance basics library").
ismsa_libraryControl("ismsa_control_receive-security-issue-notifications", "Receive notifications of security issues", "the security response and compliance basics library").
ismsa_libraryControl("ismsa_control_notify-about-vulnerabilities-and-incidents", "Notify about vulnerabilities and incidents", "the security response and compliance basics library").
ismsa_libraryControl("ismsa_control_contact-with-authorities", "Contact with authorities", "the security response and compliance basics library").
ismsa_libraryControl("ismsa_control_protect-records", "Protect records", "the security response and compliance basics library").
ismsa_libraryControl("ismsa_control_follow-changes-in-regulation", "Follow changes in regulation", "the security response and compliance basics library").

ismsa_libraryControl("ismsa_control_isms-scope-and-context", "Define the scope and context of the ISMS", "the information security management basics library").
ismsa_libraryControl("ismsa_control_information-security-policy", "Set the information security policy", "the information security management basics library").
ismsa_libraryControl("ismsa_control_training-and-awareness", "Run security training and awareness", "the information security management basics library").
ismsa_libraryControl("ismsa_control_plan-and-review-isms", "Plan and review the ISMS", "the information security management basics library").
ismsa_libraryControl("ismsa_control_human-resources-security", "Manage human resources security", "the information security management basics library").
ismsa_libraryControl("ismsa_control_measure-security-effectiveness", "Measure the effectiveness of security", "the information security management basics library").
ismsa_libraryControl("ismsa_control_handle-nonconformities-and-improvements", "Handle nonconformities and improvements", "the information security management basics library").

ismsa_libraryControl("ismsa_control_manage-assets", "Manage the assets of the organisation", "the asset and risk management library").
ismsa_libraryControl("ismsa_control_manage-risks", "Manage information security risks", "the asset and risk management library").
ismsa_libraryControl("ismsa_control_manage-supplier-security", "Manage the security of suppliers", "the asset and risk management library").

ismsa_libraryControl("ismsa_control_operate-security-monitoring", "Operate security monitoring", "the security operations basics library").
ismsa_libraryControl("ismsa_control_exercise-incident-response", "Exercise incident response", "the security operations basics library").
ismsa_libraryControl("ismsa_control_continuity-and-recovery", "Plan business continuity and recovery", "the security operations basics library").
ismsa_libraryControl("ismsa_control_review-access-rights", "Review access rights", "the security operations basics library").
ismsa_libraryControl("ismsa_control_apply-basic-security-practices", "Apply basic security practices", "the security operations basics library").
ismsa_libraryControl("ismsa_control_manage-vulnerabilities-and-updates", "Manage vulnerabilities and updates", "the security operations basics library").

ismsa_libraryControl("ismsa_control_ai-policy", "Set the AI policy", "the AI use basics library").
ismsa_libraryControl("ismsa_control_manage-ai-tools", "Manage the AI tools in use", "the AI use basics library").
ismsa_libraryControl("ismsa_control_ai-literacy", "Give AI literacy training", "the AI use basics library").

% Installing a library is the decision to use its controls, so they are in scope when they are
% created. A home that does not need one of them marks it out of scope, with a justification.

ismsa_controlInScopeByDefault(Control) :-
    ismsa_libraryControl(Control, _, _).

%
% Planned evidence of the library controls, and where it is created
%
% Without an ismsa_evidenceLocation fact, the evidence is created in the process register of
% the home.
%

ismsa_centralEvidence("ismsa_control_isms-scope-and-context", "ismsa_document_business-context-analysis", "Business context analysis").
ismsa_centralEvidence("ismsa_control_information-security-policy", "ismsa_document_information-security-policy", "Information security policy").
ismsa_centralEvidence("ismsa_control_information-security-policy", "ismsa_document_cryptography-rules", "Cryptography rules").
ismsa_centralEvidence("ismsa_control_training-and-awareness", "ismsa_document_training-and-awareness-plan", "Training and awareness plan").
ismsa_centralEvidence("ismsa_control_plan-and-review-isms", "ismsa_review_management-review", "Annual security review").
ismsa_evidenceLocation("ismsa_review_management-review", "ismsa_register_security-reviews").
ismsa_centralEvidence("ismsa_control_human-resources-security", "ismsa_review_human-resources-security", "Human resources security review").
ismsa_evidenceLocation("ismsa_review_human-resources-security", "ismsa_register_security-reviews").
ismsa_centralEvidence("ismsa_control_measure-security-effectiveness", "ismsa_review_security-metrics", "Security metrics report").
ismsa_evidenceLocation("ismsa_review_security-metrics", "ismsa_register_security-targets").
ismsa_centralEvidence("ismsa_control_handle-nonconformities-and-improvements", "ismsa_register_improvements", "Improvements list").

ismsa_centralEvidence("ismsa_control_manage-assets", "ismsa_document_asset-management-process", "Asset management process").
ismsa_centralEvidence("ismsa_control_manage-assets", "ismsa_review_asset-register", "Review of the Assets list").
ismsa_evidenceLocation("ismsa_review_asset-register", "ismsa_register_assets").

ismsa_centralEvidence("ismsa_control_manage-risks", "ismsa_document_risk-management-process", "Risk management process").
ismsa_centralEvidence("ismsa_control_manage-risks", "ismsa_review_risk-register", "Review of the Risks list").
ismsa_evidenceLocation("ismsa_review_risk-register", "ismsa_register_risks").

ismsa_centralEvidence("ismsa_control_manage-supplier-security", "ismsa_review_supplier-security", "Supplier security review").
ismsa_evidenceLocation("ismsa_review_supplier-security", "ismsa_register_assets").

ismsa_centralEvidence("ismsa_control_operate-security-monitoring", "ismsa_document_security-monitoring-plan", "Security monitoring plan").
ismsa_centralEvidence("ismsa_control_exercise-incident-response", "ismsa_review_incident-response-exercise", "Incident response exercise").
ismsa_evidenceLocation("ismsa_review_incident-response-exercise", "ismsa_register_incidents").
ismsa_centralEvidence("ismsa_control_continuity-and-recovery", "ismsa_document_continuity-and-recovery-plan", "Business continuity and recovery plan").
ismsa_centralEvidence("ismsa_control_continuity-and-recovery", "ismsa_review_recovery-test", "Recovery test").
ismsa_centralEvidence("ismsa_control_review-access-rights", "ismsa_document_access-control-policy", "Access control and acceptable use policy").
ismsa_centralEvidence("ismsa_control_review-access-rights", "ismsa_review_access-rights", "Access rights review").
ismsa_centralEvidence("ismsa_control_apply-basic-security-practices", "ismsa_review_basic-security-practices", "Basic security practices review").
ismsa_centralEvidence("ismsa_control_manage-vulnerabilities-and-updates", "ismsa_document_vulnerability-and-update-management-process", "Process for managing vulnerabilities and updates").

% The training and awareness plan is the evidence of two controls, so that it is written once.

ismsa_centralEvidence("ismsa_control_ai-policy", "ismsa_document_ai-policy", "AI policy").
ismsa_centralEvidence("ismsa_control_manage-ai-tools", "ismsa_review_ai-tools", "Review of the AI tools").
ismsa_evidenceLocation("ismsa_review_ai-tools", "ismsa_register_ai-tools").
ismsa_centralEvidence("ismsa_control_ai-literacy", "ismsa_document_training-and-awareness-plan", "Training and awareness plan").

%
% Planned implementation of the NIS2 requirements
%
% ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier): the control implements
% the requirement. Every NIS2 requirement of the library has a planned control (E10-D12,
% 2026-11-23). The organisation can also link its own controls to a requirement.
%

ismsa_plannedImplementation("ismsa_nis2_art-20-1", "ismsa_control_information-security-policy").
ismsa_plannedImplementation("ismsa_nis2_art-20-1", "ismsa_control_plan-and-review-isms").
ismsa_plannedImplementation("ismsa_nis2_art-20-2", "ismsa_control_training-and-awareness").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-a", "ismsa_control_manage-risks").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-a", "ismsa_control_information-security-policy").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-b", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-b", "ismsa_control_operate-security-monitoring").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-b", "ismsa_control_exercise-incident-response").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-c", "ismsa_control_continuity-and-recovery").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-d", "ismsa_control_manage-supplier-security").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-e", "ismsa_control_receive-security-issue-notifications").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-e", "ismsa_control_manage-vulnerabilities-and-updates").
% The planned controls cover only the vulnerability reports and the updates. The organisation
% links its own implementation of secure acquisition and development.
ismsa_plannedImplementationPartial("ismsa_nis2_art-21-2-e").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-f", "ismsa_control_plan-and-review-isms").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-f", "ismsa_control_measure-security-effectiveness").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-g", "ismsa_control_training-and-awareness").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-g", "ismsa_control_apply-basic-security-practices").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-g", "ismsa_control_manage-vulnerabilities-and-updates").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-h", "ismsa_control_apply-basic-security-practices").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-h", "ismsa_control_information-security-policy").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-i", "ismsa_control_review-access-rights").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-i", "ismsa_control_manage-assets").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-i", "ismsa_control_human-resources-security").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-j", "ismsa_control_apply-basic-security-practices").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-j", "ismsa_control_review-access-rights").
ismsa_plannedImplementation("ismsa_nis2_art-21-2-j", "ismsa_control_continuity-and-recovery").
ismsa_plannedImplementation("ismsa_nis2_art-23", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_plannedImplementation("ismsa_nis2_art-23", "ismsa_control_contact-with-authorities").

%
% Planned implementation of the EU AI Act requirements (2026-11-25)
%

ismsa_plannedImplementation("ismsa_aiact_art-4", "ismsa_control_ai-literacy").
ismsa_plannedImplementation("ismsa_aiact_art-5", "ismsa_control_ai-policy").
ismsa_plannedImplementation("ismsa_aiact_art-5", "ismsa_control_manage-ai-tools").
ismsa_plannedImplementation("ismsa_aiact_art-26", "ismsa_control_manage-ai-tools").
ismsa_plannedImplementation("ismsa_aiact_art-50", "ismsa_control_ai-policy").
