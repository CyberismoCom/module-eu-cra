%
% The Assessment field of a risk
%
% ismsa_riskStatus(Risk, Assessment, Explanation) pairs a value of the Assessment field with the
% explanation that belongs to it. The bodies of the rules are mutually exclusive, so that
% each risk gets exactly one assessment.
%
% - A risk closed as a duplicate or as not applicable is "notApplicable".
% - An open risk is "notStarted". It fails the checks of the required fields until
%   somebody analyses it, so these failures do not make it "notOk".
% - Any other risk that fails a policy check is "notOk". The failures show on the risk.
% - An analysed risk whose treatment is not complete is "inProgress".
% - A treated, monitored, accepted, transferred, or avoided risk is "ok". The policy
%   checks of ismsa/calculations/riskControl catch a risk that is accepted above the
%   acceptable risk level.
%

ismsa_riskState("Closed as duplicate", "notApplicable", "The risk is closed as a duplicate of another risk").
ismsa_riskState("Closed as not applicable", "notApplicable", "The risk is closed as not applicable").
ismsa_riskState("Open", "notStarted", "The risk has not been analysed yet").

% The states that keep their assessment when the risk fails a policy check

ismsa_riskStateBeforeChecks("notApplicable").
ismsa_riskStateBeforeChecks("notStarted").
ismsa_riskState("Analysed", "inProgress", "The risk is analysed, but its treatment is not planned yet").
ismsa_riskState("Treatment planned", "inProgress", "The treatment of the risk is planned, but it is not approved yet").
ismsa_riskState("Treatment in progress", "inProgress", "The treatment of the risk is in progress").
ismsa_riskState("Treatment complete", "ok", "The treatment of the risk is complete").
ismsa_riskState("Needs monitoring", "ok", "The risk is treated, and it is monitored").
ismsa_riskState("Closed as accepted", "ok", "The risk is accepted").
ismsa_riskState("Closed as transferred", "ok", "The risk is transferred").
ismsa_riskState("Closed as avoided", "ok", "The risk is avoided").

ismsa_riskStatus(Risk, Assessment, Explanation) :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  field(Risk, "workflowState", State),
  ismsa_riskState(State, Assessment, Explanation),
  ismsa_riskStateBeforeChecks(Assessment).

ismsa_riskStatus(Risk, "notOk", "The risk fails a policy check. Fix the failures that the risk shows.") :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  field(Risk, "workflowState", State),
  ismsa_riskState(State, Assessment, _),
  not ismsa_riskStateBeforeChecks(Assessment),
  base_policyCheckFailure(Risk, _, _, _).

ismsa_riskStatus(Risk, Assessment, Explanation) :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  field(Risk, "workflowState", State),
  ismsa_riskState(State, Assessment, Explanation),
  not ismsa_riskStateBeforeChecks(Assessment),
  not base_policyCheckFailure(Risk, _, _, _).

fieldCalculated(Risk, "base/fieldTypes/assessment", Assessment) :-
  ismsa_riskStatus(Risk, Assessment, _).

% Once the assessment has been overridden, no calculated explanation applies. The policy
% check below asks the author to explain the overridden assessment.

fieldCalculated(Risk, "base/fieldTypes/assessmentExplanation", Explanation) :-
  ismsa_riskStatus(Risk, _, Explanation),
  not fieldOverride(Risk, "base/fieldTypes/assessment", _).

policyCheckFailure(
  Risk,
  "ISMS",
  "Assessment explanation not given for overridden assessment",
  "The assessment field has been overridden, but the assessment explanation has not been updated. Explain the assessment by overriding the assessment explanation field.",
  "base/fieldTypes/assessmentExplanation"
) :-
  base_projectCardType(Risk, "ismsa/cardTypes/risk"),
  fieldOverride(Risk, "base/fieldTypes/assessment", _),
  not fieldOverride(Risk, "base/fieldTypes/assessmentExplanation", _).
