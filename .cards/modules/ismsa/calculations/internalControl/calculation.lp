%
% Rules for calculating the Assessment and Assessment explanation
%
% ismsa_internalControlAssessment(Control, Assessment, Explanation) pairs an assessment
% value with the explanation that belongs to it, so that the two can never drift apart.
% The bodies of these rules are mutually exclusive, so that each control gets exactly
% one assessment. The two fields are derived from this predicate at the end of this
% section.
%

% ismsa_internalControlCountedEvidence(Control, Evidence): the evidence that the
% assessment of the control reads. It is all linked evidence without the superseded
% reviews (see ismsa/calculations/supersededReview) and without the evidence that has
% the assessment "notApplicable", for example an archived document. Other calculations
% that check the evidence of a control read this predicate, so that evidence that does
% not apply is never a part of the assessment.

ismsa_internalControlCountedEvidence(Control, Evidence) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  link(Evidence, Control, "ismsa/linkTypes/evidences"),
  not ismsa_supersededReview(Control, Evidence),
  not field(Evidence, "base/fieldTypes/assessment", "notApplicable").

ismsa_internalControlHasCountedEvidence(Control) :-
  ismsa_internalControlCountedEvidence(Control, _).

% A control without counted evidence misses its evidence. This is true also when all
% linked evidence is "notApplicable".

ismsa_internalControlMissingEvidence(Control) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  not ismsa_internalControlHasCountedEvidence(Control).

ismsa_internalControlEvidenceFailure(Control) :-
  ismsa_internalControlCountedEvidence(Control, Evidence),
  base_policyCheckFailure(Evidence, _, _, _).

% Open

ismsa_internalControlAssessment(Control, "open", "The control has not been scoped yet") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Open").

% Not applicable

ismsa_internalControlAssessment(Control, "notApplicable", "The control has been marked out of scope") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Out of scope").

% Not started, because no evidence has been linked yet

ismsa_internalControlAssessment(Control, "notStarted", "The control is in scope, but no evidence has been linked yet") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  not link(_, Control, "ismsa/linkTypes/evidences").

% Not started, because evidence has been linked, but none of it applies. For example,
% the only linked document has been archived. The control is assessed as if it had no
% evidence.

ismsa_internalControlAssessment(Control, "notStarted", "The control is in scope, but none of its linked evidence applies") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  link(_, Control, "ismsa/linkTypes/evidences"),
  not ismsa_internalControlHasCountedEvidence(Control).

% In progress, because some, but not all, of the planned evidence has been linked. Other
% calculations declare this case with ismsa_internalControlMissingEvidence, for example
% ismsa/calculations/centralControls.

ismsa_internalControlAssessment(Control, "inProgress", "The control is in scope, but some of its planned evidence is missing") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  ismsa_internalControlHasCountedEvidence(Control),
  ismsa_internalControlMissingEvidence(Control).

% Not OK because the internal control itself has failed policy checks

ismsa_internalControlAssessment(Control, "notOk", "The control has failed policy checks") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control).

ismsa_internalControlEvidenceNotOk(Control) :-
  ismsa_internalControlCountedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/assessment", "notOk").

% Not OK because counted evidence has been assessed as Not OK

ismsa_internalControlAssessment(Control, "notOk", "The control is in scope but the linked evidence is not OK") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  ismsa_internalControlEvidenceNotOk(Control).

% In progress, because there is evidence that is not ready yet, and none of it is Not OK

ismsa_internalControlAssessment(Control, "inProgress", "The control is in scope, but the linked evidence is not ready yet") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  not ismsa_internalControlEvidenceNotOk(Control),
  ismsa_internalControlCountedEvidence(Control, Evidence),
  not field(Evidence, "base/fieldTypes/assessment", "ok").

% Not OK because there is evidence and all evidence is ready, but there are policy check failures

ismsa_internalControlAssessment(Control, "notOk", "The control is in scope but the linked evidence has failed policy checks") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  ismsa_internalControlEvidenceFailure(Control),
  field(Evidence, "base/fieldTypes/assessment", "ok") :
  ismsa_internalControlCountedEvidence(Control, Evidence).

% OK because there is evidence and all counted evidence is ok

ismsa_internalControlAssessment(Control, "ok", "The control is in scope and there is valid evidence") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "In scope"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  not ismsa_internalControlEvidenceFailure(Control),
  ismsa_internalControlHasCountedEvidence(Control),
  field(Evidence, "base/fieldTypes/assessment", "ok"):
  ismsa_internalControlCountedEvidence(Control, Evidence).

%
% The calculated fields
%

fieldCalculated(Control, "base/fieldTypes/assessment", Assessment) :-
  ismsa_internalControlAssessment(Control, Assessment, _).

% The calculated explanation explains the calculated assessment. Once the assessment has
% been overridden, no calculated explanation applies: explaining an overridden assessment
% is the author's job, and the policy check below asks for it. Without this condition the
% card would show the overridden assessment next to an explanation of a different one.

fieldCalculated(Control, "base/fieldTypes/assessmentExplanation", Explanation) :-
  ismsa_internalControlAssessment(Control, _, Explanation),
  not fieldOverride(Control, "base/fieldTypes/assessment", _).

policyCheckSuccess(Control, "Internal control assessment", @concatenate("Control is acceptable: ", Explanation)) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "base/fieldTypes/assessment", "ok"),
  field(Control, "base/fieldTypes/assessmentExplanation", Explanation).

policyCheckSuccess(Control, "Internal control assessment", @concatenate("Control is acceptable: ", Explanation)) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "base/fieldTypes/assessment", "notApplicable"),
  field(Control, "base/fieldTypes/assessmentExplanation", Explanation).

%
% Justification is required if the control is out of scope
%

transitionDenied(
  Control,
  "Mark out of scope",
  "To mark this control as out of scope, you must first provide a justification. Fill in the scoping justification field."
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    not field(Control, "base/fieldTypes/justification", _).

policyCheckFailure(
  Control,
  "Internal control",
  "Justification missing",
  "A scoping justification is mandatory for controls that have been marked out of scope. Set this field",
  "base/fieldTypes/justification"
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "workflowState", "Out of scope"),
    not field(Control, "base/fieldTypes/justification", _).

%
% Policy check: Assessment has been overridden but the explanation has not been updated
%

policyCheckFailure(
  Control,
  "Internal control",
  "Assessment explanation not given for overridden assessment",
  "The assessment field has been overridden, but the assessment explanation has not been updated. Explain the assessment by overriding the assessment explanation field.",
  "base/fieldTypes/assessmentExplanation"
) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  fieldOverride(Control, "base/fieldTypes/assessment", _),
  not fieldOverride(Control, "base/fieldTypes/assessmentExplanation", _).

%
% Policy check: All linked review evidence has expired
%

policyCheckFailure(
  Control,
  "Internal control",
  "All linked reviews have expired",
  "All linked review evidence for this control has expired. Complete a new review."
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "workflowState", "In scope"),
    ismsa_internalControlCountedEvidence(Control, SomeReview),
    base_projectCardType(SomeReview, "base/cardTypes/review"),
    field(SomeReview, "base/fieldTypes/lastReviewed", SomeLastReviewed),
    field(SomeReview, "base/fieldTypes/reviewPeriod", SomeReviewPeriod),
    @daysSince(SomeLastReviewed) > SomeReviewPeriod,
    @daysSince(LastReviewed) > ReviewPeriod :
    ismsa_internalControlCountedEvidence(Control, Review),
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
    field(Review, "base/fieldTypes/reviewPeriod", ReviewPeriod).
