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

% ismsa_activityOwnFailure(Control): a policy check of the activity itself fails, and the activity
% is in a governance programme (ismsa_activity in ismsa/calculations/activityStatus). Such an
% activity needs attention also while its evidence is missing (E20-D30). So the area card, the
% block "Needs attention", and the requirements give it the same state. The internal controls of
% other modules keep the assessment "Not started" or "In progress" while evidence is missing.
%
% A check of an empty list (ismsa_emptyListCheck in ismsa/calculations/libraryControlChecks) is
% not a failure of this kind while planned evidence of the activity is missing. An empty list
% then means that the work has not started, so a new programme does not need attention only
% because its lists are empty. When all planned evidence is there and the list is still empty,
% the activity needs attention, and the chip of the check is "notOk" too.
%
% ismsa_activityFailureAssessment(Control, Title, Message, Assessment): the policy check of the
% activity itself with the title Title and the message Message fails, and the status block and the
% area card show it with the chip of Assessment. A check of an empty list has "notStarted", and
% another check "notOk" (E20-D34). So the explanation of the activity has no red chip that the
% assessment and the dashboard do not have.

ismsa_activityFailureAssessment(Control, Title, Message, "notOk") :-
  ismsa_activity(Control),
  base_policyCheckFailure(Control, _, Title, Message),
  not ismsa_emptyListCheck(Title).

ismsa_activityFailureAssessment(Control, Title, Message, "notStarted") :-
  ismsa_activity(Control),
  base_policyCheckFailure(Control, _, Title, Message),
  ismsa_emptyListCheck(Title),
  ismsa_activityWorkNotDone(Control).

ismsa_activityFailureAssessment(Control, Title, Message, "notOk") :-
  ismsa_activity(Control),
  base_policyCheckFailure(Control, _, Title, Message),
  ismsa_emptyListCheck(Title),
  not ismsa_activityWorkNotDone(Control).

% ismsa_activityWorkNotDone(Control): planned evidence of the activity is missing, or none of its
% evidence counts.

ismsa_activityWorkNotDone(Control) :-
  ismsa_activity(Control),
  ismsa_internalControlMissingEvidence(Control).

ismsa_activityWorkNotDone(Control) :-
  ismsa_activity(Control),
  not ismsa_internalControlHasCountedEvidence(Control).

ismsa_activityOwnFailure(Control) :-
  ismsa_activityFailureAssessment(Control, _, _, "notOk").

% Open

ismsa_internalControlAssessment(Control, "open", "It is not decided yet whether the activity is needed") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Open").

% Not applicable

ismsa_internalControlAssessment(Control, "notApplicable", "The activity has been marked as not needed") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Not needed").

% Not started, because no evidence has been linked yet

ismsa_internalControlAssessment(Control, "notStarted", "The activity is needed, but no evidence has been linked yet") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  not link(_, Control, "ismsa/linkTypes/evidences"),
  not ismsa_activityOwnFailure(Control).

% Not started, because evidence has been linked, but none of it applies. For example,
% the only linked document has been archived. The control is assessed as if it had no
% evidence.

ismsa_internalControlAssessment(Control, "notStarted", "The activity is needed, but none of its linked evidence applies") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  link(_, Control, "ismsa/linkTypes/evidences"),
  not ismsa_internalControlHasCountedEvidence(Control),
  not ismsa_activityOwnFailure(Control).

% In progress, because some, but not all, of the planned evidence has been linked. Other
% calculations declare this case with ismsa_internalControlMissingEvidence, for example
% ismsa/calculations/centralControls.

ismsa_internalControlAssessment(Control, "inProgress", "The activity is needed, but some of its planned evidence is missing") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  ismsa_internalControlHasCountedEvidence(Control),
  ismsa_internalControlMissingEvidence(Control),
  not ismsa_activityOwnFailure(Control).

% Not OK because the internal control itself has failed policy checks. In a governance programme,
% this is so also while evidence is missing.

ismsa_internalControlAssessment(Control, "notOk", "The activity has failed policy checks") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control).

ismsa_internalControlAssessment(Control, "notOk", "The activity has failed policy checks") :-
  field(Control, "workflowState", "Needed"),
  ismsa_activityOwnFailure(Control),
  ismsa_internalControlMissingEvidence(Control).

ismsa_internalControlEvidenceNotOk(Control) :-
  ismsa_internalControlCountedEvidence(Control, Evidence),
  field(Evidence, "base/fieldTypes/assessment", "notOk").

% Not OK because counted evidence has been assessed as Not OK

ismsa_internalControlAssessment(Control, "notOk", "The activity is needed, but the linked evidence needs attention") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  ismsa_internalControlEvidenceNotOk(Control).

% In progress, because there is evidence that is not ready yet, and none of it is Not OK

ismsa_internalControlAssessment(Control, "inProgress", "The activity is needed, but the linked evidence is not ready yet") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  not ismsa_internalControlEvidenceNotOk(Control),
  ismsa_internalControlCountedEvidence(Control, Evidence),
  not field(Evidence, "base/fieldTypes/assessment", "ok").

% Not OK because there is evidence and all evidence is ready, but there are policy check failures

ismsa_internalControlAssessment(Control, "notOk", "The activity is needed, but the linked evidence has failed policy checks") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
  not base_policyCheckFailure(Control, _, _, _),
  not ismsa_internalControlMissingEvidence(Control),
  ismsa_internalControlEvidenceFailure(Control),
  field(Evidence, "base/fieldTypes/assessment", "ok") :
  ismsa_internalControlCountedEvidence(Control, Evidence).

% OK because there is evidence and all counted evidence is ok

ismsa_internalControlAssessment(Control, "ok", "The activity is needed, and there is valid evidence") :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "workflowState", "Needed"),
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

policyCheckSuccess(Control, "Activity assessment", @concatenate("Activity is acceptable: ", Explanation)) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "base/fieldTypes/assessment", "ok"),
  field(Control, "base/fieldTypes/assessmentExplanation", Explanation).

policyCheckSuccess(Control, "Activity assessment", @concatenate("Activity is acceptable: ", Explanation)) :-
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  field(Control, "base/fieldTypes/assessment", "notApplicable"),
  field(Control, "base/fieldTypes/assessmentExplanation", Explanation).

%
% Justification is required if the control is out of scope
%

transitionDenied(
  Control,
  "Mark as not needed",
  "To mark this activity as not needed, you must first provide a justification. Fill in the field 'Justification of the need'."
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    not field(Control, "base/fieldTypes/justification", _).

policyCheckFailure(
  Control,
  "Activity",
  "Justification missing",
  "A justification of the need is mandatory for activities that have been marked as not needed. Set this field",
  "base/fieldTypes/justification"
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "workflowState", "Not needed"),
    not field(Control, "base/fieldTypes/justification", _).

%
% Policy check: Assessment has been overridden but the explanation has not been updated
%

policyCheckFailure(
  Control,
  "Activity",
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
  "Activity",
  "All linked reviews have expired",
  "All linked review evidence for this activity has expired. Complete a new review."
) :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "workflowState", "Needed"),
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
