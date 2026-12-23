% The CRA requirements of a development project and what implements them.
%
% secdeva_implements(Implementation, Requirement, Description) facts for the
% requirements of eucra/templates/craRequirements. secdeva links the cards
% inside the project, and the central controls of the closest ISMS home
% (secdeva/calculations/requirementMapping). A mapped card that is missing
% keeps the requirement "Not started".
%
% The identifiers are the identifiers of the old template
% eucra/templates/compliance, so the facts link its cards too.
%
% Annex I Part I (2) (a) to (m) map to the essential security requirements of
% secdeva later. Articles 13(11), 13(15), 13(16), 13(21), 13(23), 28, 29, and
% 30 have no control yet. Until then, a team links its own cards to them.
% Article 13(10) is an option that is not needed by default, and it has no
% control. A team that uses the option links its own cards to it.

secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-6", "The risk assessment decides which essential requirements apply").
secdeva_implements("secdeva_control_security-requirements", "eucra_compliance-requirement_article-6", "The security requirements state how the product meets them").
secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_annex-I-1-1-1", "The risk assessment sets the level of cybersecurity").
secdeva_implements("secdeva_control_threat-models", "eucra_compliance-requirement_annex-I-1-1-1", "The threat models find the threats to the product").
secdeva_implements("secdeva_control_risk-mitigation-testing", "eucra_compliance-requirement_annex-I-1-1-1", "The tests show that the mitigations work").
secdeva_implements("secdeva_control_3rd-party-technologies", "eucra_compliance-requirement_annex-I-2-1", "The record of the third-party components, the basis of the SBOM").
secdeva_implements("secdeva_control_vulnerability-management", "eucra_compliance-requirement_annex-I-2-1", "The vulnerabilities of the components are identified").
secdeva_implements("secdeva_control_known-vulnerability-scanning", "eucra_compliance-requirement_annex-I-2-1", "The scans find known vulnerabilities").
secdeva_implements("secdeva_control_manage-defects", "eucra_compliance-requirement_annex-I-2-2", "The security issues are fixed without delay").
secdeva_implements("secdeva_control_vulnerability-management", "eucra_compliance-requirement_annex-I-2-2", "The vulnerabilities of the components are remediated").
secdeva_implements("secdeva_control_software-update-management", "eucra_compliance-requirement_annex-I-2-2", "The components are updated").
secdeva_implements("secdeva_control_security-requirement-testing", "eucra_compliance-requirement_annex-I-2-3", "The security requirements are tested").
secdeva_implements("secdeva_control_risk-mitigation-testing", "eucra_compliance-requirement_annex-I-2-3", "The risk mitigations are tested").
secdeva_implements("secdeva_control_penetration-testing", "eucra_compliance-requirement_annex-I-2-3", "The product is tested by penetration testing").
secdeva_implements("secdeva_control_known-vulnerability-scanning", "eucra_compliance-requirement_annex-I-2-3", "The product is scanned for known vulnerabilities").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_annex-I-2-4", "The fixed vulnerabilities are disclosed").
secdeva_implements("secdeva_control_manage-defects", "eucra_compliance-requirement_annex-I-2-4", "The fixed vulnerabilities are recorded").
secdeva_implements("ismsa_control_receive-security-issue-notifications", "eucra_compliance-requirement_annex-I-2-5", "The policy on coordinated vulnerability disclosure").
secdeva_implements("ismsa_control_receive-security-issue-notifications", "eucra_compliance-requirement_annex-I-2-6", "The contact address for vulnerability reports").
secdeva_implements("secdeva_control_integrity-protection-of-release", "eucra_compliance-requirement_annex-I-2-7", "The updates are distributed securely").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_annex-I-2-8", "The security updates are announced with advisory messages").
secdeva_implements("secdeva_control_manage-defects", "eucra_compliance-requirement_annex-I-2-8", "The security updates are made without delay").

secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-13-1", "The risk assessment decides how the product meets Annex I Part I").
secdeva_implements("secdeva_control_security-requirements", "eucra_compliance-requirement_article-13-1", "The security requirements of the product").
secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-13-2", "The cybersecurity risk assessment").
secdeva_implements("secdeva_control_threat-models", "eucra_compliance-requirement_article-13-2", "The threat models of the product").
secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-13-3", "The risk assessment is kept up to date").
secdeva_implements("secdeva_control_threat-models", "eucra_compliance-requirement_article-13-3", "The threat models are kept up to date").
secdeva_implements("secdeva_control_security-context", "eucra_compliance-requirement_article-13-3", "The intended use and the operational environment").
secdeva_implements("secdeva_control_security-requirements", "eucra_compliance-requirement_article-13-3", "The security requirements of the product").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-13-4", "The risk assessment is in the technical documentation").
secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-13-4", "The cybersecurity risk assessment").
secdeva_implements("secdeva_control_3rd-party-technologies", "eucra_compliance-requirement_article-13-5", "Due diligence for the third-party components").
secdeva_implements("secdeva_control_vulnerability-management", "eucra_compliance-requirement_article-13-5", "The vulnerabilities of the components are followed").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-13-6", "The vulnerabilities are reported to the maintainers of the components").
secdeva_implements("secdeva_control_vulnerability-management", "eucra_compliance-requirement_article-13-6", "The vulnerabilities of the components are identified").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-13-7", "The cybersecurity aspects are documented").
secdeva_implements("secdeva_control_high-level-risks", "eucra_compliance-requirement_article-13-7", "The risk assessment is updated").
secdeva_implements("eucra_control_support-period", "eucra_compliance-requirement_article-13-8", "The support period is determined").
secdeva_implements("secdeva_control_vulnerability-management", "eucra_compliance-requirement_article-13-8", "The vulnerabilities are handled during the support period").
secdeva_implements("secdeva_control_manage-defects", "eucra_compliance-requirement_article-13-8", "The security issues are handled during the support period").
secdeva_implements("eucra_control_support-period", "eucra_compliance-requirement_article-13-9", "The security updates stay available after their release").
secdeva_implements("secdeva_control_manage-defects", "eucra_compliance-requirement_article-13-9", "The security updates are made").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-13-12", "The technical documentation").
secdeva_implements("ismsa_control_protect-records", "eucra_compliance-requirement_article-13-13", "The technical documentation and the declaration of conformity are kept for ten years").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-13-14", "The production stays in conformity").
secdeva_implements("ismsa_control_receive-security-issue-notifications", "eucra_compliance-requirement_article-13-17", "The single point of contact for users").
secdeva_implements("secdeva_control_product-documentation-review", "eucra_compliance-requirement_article-13-18", "The information and instructions to the user").
secdeva_implements("eucra_control_support-period", "eucra_compliance-requirement_article-13-19", "The end date of the support period").
secdeva_implements("secdeva_control_product-documentation-review", "eucra_compliance-requirement_article-13-19", "The end date is in the information to the user").
secdeva_implements("secdeva_control_product-documentation-review", "eucra_compliance-requirement_article-13-20", "The declaration of conformity is supplied with the product").
secdeva_implements("ismsa_control_contact-with-authorities", "eucra_compliance-requirement_article-13-22", "The cooperation with the market surveillance authorities").

secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-1", "Actively exploited vulnerabilities are notified").
secdeva_implements("ismsa_control_contact-with-authorities", "eucra_compliance-requirement_article-14-1", "The contact with the CSIRT and ENISA").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-2", "The early warning, the notification, and the final report").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-3", "Severe incidents are notified").
secdeva_implements("ismsa_control_contact-with-authorities", "eucra_compliance-requirement_article-14-3", "The contact with the CSIRT and ENISA").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-4", "The criteria of a severe incident").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-5", "The early warning, the notification, and the final report").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-6", "The intermediate report on request").
secdeva_implements("ismsa_control_contact-with-authorities", "eucra_compliance-requirement_article-14-7", "The CSIRT of the main establishment").
secdeva_implements("ismsa_control_notify-about-vulnerabilities-and-incidents", "eucra_compliance-requirement_article-14-8", "The users are informed").

secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-1", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-2", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-3", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-4", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-5", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-6", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-7", "").
secdeva_implements("eucra_control_obligations-of-importers", "eucra_compliance-requirement_article-19-8", "").
secdeva_implements("eucra_control_obligations-of-distributors", "eucra_compliance-requirement_article-20", "").

secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-31-1", "The technical documentation").
secdeva_implements("secdeva_control_security-requirements", "eucra_compliance-requirement_article-31-1", "How the essential requirements are met").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-31-2", "The technical documentation is kept up to date").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-31-3", "One set of technical documentation").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_article-31-4", "The language of the technical documentation").
secdeva_implements("secdeva_control_product-documentation-review", "eucra_compliance-requirement_annex-II", "The information and instructions to the user").
secdeva_implements("eucra_control_technical-documentation-review", "eucra_compliance-requirement_annex-VII", "The contents of the technical documentation").
