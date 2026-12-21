% secdeva_evidence declares that a certain identifier is evidence of a certain task:
% secdeva_evidence(TaskIdentifier, EvidenceIdentifier, EvidenceTitle)
%
% A register is evidence only when it has an item (secdeva_emptyRegister in
% secdeva/calculations/registers).

link(Evidence, Task, "ismsa/linkTypes/evidences") :-
  secdeva_closestProject(Task, Project),
  secdeva_closestProject(Evidence, Project),
  secdeva_evidence(TaskIdentifier, EvidenceIdentifier, _),
  field(Task, "base/fieldTypes/identifier", TaskIdentifier),
  field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier),
  not secdeva_emptyRegister(Evidence).

% TODO: the secdeva_legacyEvidence facts support backwards compatibility to content
% that has been created from old versions of the development project template.
% These facts and the corresponding rule below can be removed, once there are no more users for the old content

link(Evidence, Task, "ismsa/linkTypes/evidences") :-
  secdeva_closestProject(Task, Project),
  secdeva_closestProject(Evidence, Project),
  secdeva_legacyEvidence(TaskIdentifier, EvidenceIdentifier, _),
  base_projectCardType(Project, "secdeva/cardTypes/project"),
  field(Task, "base/fieldTypes/identifier", TaskIdentifier),
  field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier).

secdeva_evidence("secdeva_control_management-plan", "secdeva_document_management-plan", "Management plan").
secdeva_evidence("secdeva_control_threat-models", "secdeva_document_threat-model", "Threat model").
secdeva_evidence("secdeva_control_high-level-risks", "secdeva_review_risk-management", "Review of risk management").
secdeva_evidence("secdeva_control_high-level-risks", "secdeva_register_risks", "Risks").
secdeva_legacyEvidence("secdeva_control_assign-people-to-project-roles", "secdeva_document_project-role-assignments", "Project role assignments").
secdeva_evidence("secdeva_control_assign-people-to-project-roles", "secdeva_review_project-role-assignments", "Project role assignments").
secdeva_evidence("secdeva_control_ensure-competence", "secdeva_review_competence", "Competence review").
secdeva_legacyEvidence("secdeva_control_analyse-business-context", "secdeva_document_business-context-analysis", "Business context analysis").
secdeva_evidence("secdeva_control_security-context", "secdeva_document_security-context", "Security context").
% The interfaces control moved to the Secure Development Extended module (secdevb).
% These facts remain only for the deprecated secdeva/templates/project (v1), which still
% ships the "Write interface specifications" control card.
secdeva_legacyEvidence("secdeva_control_interface-specifications", "secdeva_document_interface", "Interface description").
secdeva_legacyEvidence("secdeva_control_interface-specifications", "secdeva_review_interfaces", "Review of interfaces").
secdeva_evidence("secdeva_control_subprojects", "secdeva_review_project-structure", "Project structure review").
secdeva_evidence("secdeva_control_static-code-analysis", "secdeva_review_static-code-analysis", "Review of \nstatic code analysis").
secdeva_evidence("secdeva_control_manual-code-review", "secdeva_review_manual-code-review", "Review of \nmanual code review practices").
secdeva_evidence("secdeva_control_threat-mitigation-testing", "secdeva_test_threat-mitigation", "Review of \nthreat mitigation testing").
secdeva_evidence("secdeva_control_risk-mitigation-testing", "secdeva_review_risk-mitigation-testing", "Review of \nrisk mitigation testing").
secdeva_legacyEvidence("secdeva_control_security-requirements", "secdeva_document_security-requirement-specification", "Security requirements specification").
secdeva_evidence("secdeva_control_security-requirements", "secdeva_review_requirement-management", "Review of \nsecurity requirement management").
secdeva_evidence("secdeva_control_security-requirements", "secdeva_register_security-requirements", "Security requirements").
secdeva_legacyEvidence("secdeva_control_security-requirement-testing", "secdeva_test_security-requirements", "Review of \nsecurity requirement testing").
secdeva_evidence("secdeva_control_security-requirement-testing", "secdeva_review_security-requirement-testing", "Review of \nsecurity requirement testing").
secdeva_evidence("secdeva_control_3rd-party-technologies", "secdeva_register_technology-assessments", "Technology assessments").
secdeva_evidence("secdeva_control_3rd-party-technologies", "secdeva_review_3rd-party-technologies", "Review of third-party technologies").
secdeva_evidence("secdeva_control_vulnerability-management", "secdeva_review_vulnerability-management", "Review of \nvulnerability management").
secdeva_evidence("secdeva_control_software-update-management", "secdeva_review_software-update-management", "Review of \nsoftware update management").
secdeva_legacyEvidence("secdeva_control_use-of-cryptography", "secdeva_review_use-of-cryptography", "Review of \nthe use of cryptography").
secdeva_evidence("secdeva_control_use-of-cryptography", "secdeva_document_use-of-cryptography", "Use of cryptography document").
secdeva_evidence("secdeva_control_manage-development-tools", "secdeva_document_development-tools", "Development tools").
secdeva_evidence("secdeva_control_protect-environments", "secdeva_review_protect-environments", "Review of\nprotecting environments").
secdeva_evidence("secdeva_control_known-vulnerability-scanning", "secdeva_test_known-vulnerability", "Review of \nknown vulnerability scanning").
secdeva_evidence("secdeva_control_basic-input-validation-testing", "secdeva_test_basic-input-validation", "Review of \nbasic input validation testing").
secdeva_evidence("secdeva_control_error-handling-testing", "secdeva_test_error-handling", "Review of \nerror handling testing").
secdeva_evidence("secdeva_control_manage-defects", "secdeva_review_manage-defects", "Review of \nsecurity issue management").
secdeva_legacyEvidence("secdeva_control_configuration-management-plan", "secdeva_document_configuration-management-plan", "Configuration management plan").

secdeva_evidence("secdeva_control_scope-secure-development-activities", "secdeva_review_process-scoping", "Review of the choice of activities").

secdeva_evidence("secdeva_control_security-design-review", "secdeva_review_security-design", "Security design review").
secdeva_evidence("secdeva_control_privacy-by-design-review", "secdeva_review_privacy-by-design", "Privacy by design review").
secdeva_evidence("secdeva_control_document-attack-surface", "secdeva_document_attack-surface", "Attack surface specification").
secdeva_evidence("secdeva_control_product-documentation-review", "secdeva_review_product-documentation", "Product documentation review").
secdeva_evidence("secdeva_control_integrity-protection-of-release", "secdeva_review_integrity-protection-of-release", "Review of \nrelease integrity protection").
secdeva_evidence("secdeva_control_attack-surface-analysis", "secdeva_review_attack-surface", "Attack surface analysis").
secdeva_evidence("secdeva_control_penetration-testing", "secdeva_test_penetration", "Penetration test").


% TODO: the rule about individual role assignments "base/cardTypes/roleAssignment" supports backwards
% compatibility to content that has been created from old versions of the development project template.
% In the old content format, role assignments were created directly under the control
% This rule can be removed, once there are no more users for the old content
link(RoleAssignment, Task, "ismsa/linkTypes/evidences") :-
  secdeva_closestProject(Task, Project),
  secdeva_closestProject(RoleAssignment, Project),
  field(Task, "base/fieldTypes/identifier", "secdeva_control_assign-people-to-project-roles"),
  base_projectCardType(RoleAssignment, "base/cardTypes/roleAssignment"),
  parent(RoleAssignment, RoleAssignments),
  field(RoleAssignments, "base/fieldTypes/identifier", "secdeva_control_assign-people-to-project-roles").


% TODO: the following rule supports backwards compatibility to legacy content
link(Evidence, Task, "ismsa/linkTypes/evidences") :-
  secdeva_closestProject(Task, Project),
  secdeva_closestProject(Evidence, Project),
  base_projectCardType(Project, "secdeva/cardTypes/project"),
  field(Task, "base/fieldTypes/identifier", "secdeva_control_high-level-risks"),
  base_projectCardType(Evidence, "ismsa/cardTypes/risk").

% A control with linked evidence misses evidence when some of its planned evidence is not
% counted. Evidence that does not apply, for example an archived document or threat model,
% does not count. ismsa/calculations/internalControl covers the case of no links.
% ismsa_internalControlCountedEvidence leaves out superseded reviews. A newer ismsa also
% leaves out the evidence with the assessment "notApplicable". secdeva_countedEvidence
% leaves it out too, so that the rule works also with an older ismsa.

secdeva_countedEvidence(Task, Evidence) :-
  ismsa_internalControlCountedEvidence(Task, Evidence),
  not field(Evidence, "base/fieldTypes/assessment", "notApplicable").

ismsa_internalControlMissingEvidence(Task) :-
  secdeva_evidence(TaskIdentifier, EvidenceIdentifier, _),
  field(Task, "base/fieldTypes/identifier", TaskIdentifier),
  link(_, Task, "ismsa/linkTypes/evidences"),
  not field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier) :
  secdeva_countedEvidence(Task, Evidence).
