% Legacy content
secdeva_evidence(
    "eucra_control_attack-surface-analysis",
    "eucra_review_attack-surface",
    "Attack surface analysis"
).

% Legacy content
secdeva_evidence(
    "eucra_control_document-attack-surface",
    "eucra_document_attack-surface",
    "Attack surface documentation"
).

% Legacy content
secdeva_evidence(
    "eucra_control_penetration-testing",
    "eucra_test_penetration",
    "Review of penetration testing"
).

% Legacy content
secdeva_evidence(
    "eucra_control_privacy-by-design-review",
    "eucra_review_privacy-by-design",
    "Privacy by design review"
).

secdeva_evidence(
    "eucra_control_technical-documentation-review",
    "eucra_review_technical-documentation",
    "Technical documentation review"
).

secdeva_evidence(
    "eucra_control_support-period",
    "eucra_document_support-period",
    "Support period documentation"
).

% Legacy content
secdeva_evidence(
    "eucra_control_product-documentation-review",
    "eucra_review_product-documentation",
    "Product documentation review"
).

% Legacy content
secdeva_evidence(
    "eucra_control_security-design-review",
    "eucra_review_security-design",
    "Security design review"
).

% Legacy content
secdeva_evidence(
    "eucra_control_integrity-protection-of-release",
    "eucra_review_integrity-protection-of-release",
    "Review of release integrity protection"
).

secdeva_evidence(
    "eucra_control_obligations-of-importers",
    "eucra_review_imported-products",
    "Review of imported products"
).

secdeva_evidence(
    "eucra_control_obligations-of-distributors",
    "eucra_review_distributed-products",
    "Review of distributed products"
).

% Evidence for backward compatibility of legacy content: 
secdeva_evidence(
    "eucra_control_obligations-of-importers-and-distributors",
    "eucra_review_distributed-products",
    "Review of distributed products"
).

% Legacy content
secdeva_evidence(
    "eucra_control_obligations-of-importers-and-distributors",
    "eucra_review_imported-products",
    "Review of imported products"
).

%secdeva_evidence("eucra_control_eu-conformity-assessment", "eucra_TODO", "TODO: Evidence to be planned").

%
% Templates for creating planned evidence
%
% secdeva_evidenceTemplate(EvidenceIdentifier, Template, ButtonLabel, PhaseIdentifier)
% gives a create button for missing evidence on the activity and phase pages.
% See secdeva/calculations/activityStatus.
%

secdeva_evidenceTemplate("eucra_document_support-period", "eucra/templates/supportPeriod", "Create a support period document", "secdeva_phase_design").
secdeva_evidenceTemplate("eucra_review_technical-documentation", "eucra/templates/technicalDocumentationReview", "Create a technical documentation review", "secdeva_phase_implementation").
secdeva_evidenceTemplate("eucra_review_imported-products", "eucra/templates/reviewOfImportedProducts", "Create a review of imported products", "secdeva_phase_implementation").
secdeva_evidenceTemplate("eucra_review_distributed-products", "eucra/templates/reviewOfDistributedProducts", "Create a review of distributed products", "secdeva_phase_implementation").
