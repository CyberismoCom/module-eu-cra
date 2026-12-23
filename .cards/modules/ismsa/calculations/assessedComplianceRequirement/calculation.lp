%
% Rules for calculating the Assessment and the Assessment explanation of an
% assessed compliance requirement.
%
% Unlike an internal control, an assessed compliance requirement is in scope by
% default: the compliance scoping workflow starts in the "Needed" state, so a
% compliance score can be calculated as soon as the requirements have been created.
% Marking a requirement out of scope is the exception, and it requires a justification.
%
% ismsa_assessedRequirementAssessment(Requirement, Assessment, Explanation) pairs an
% assessment value with the explanation that belongs to it, so that the two can never
% drift apart. The bodies of these rules are mutually exclusive, so that each
% requirement gets exactly one assessment. The two fields are derived from this
% predicate at the end of this section.
%

ismsa_assessedRequirement(Requirement) :-
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_assessedRequirementInScope(Requirement) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "workflowState", "Needed").

ismsa_assessedRequirementOutOfScope(Requirement) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "workflowState", "Not needed").

%
% Planned implementation
%
% ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier) declares that the
% internal control implements the requirement (see ismsa/calculations/homeLibraries). When both
% are in the same ISMS home, the control is linked to the requirement automatically. While a
% planned control is not in the home of the requirement, the requirement stays open, so that a
% partial implementation is not assessed as OK.
%
% The home of the requirement is its governance programme (ismsa_programmeOf): the home that
% the requirement is in, or else the home of the nearest "governed by" link. A requirement in a
% project outside the homes then finds the controls of the programme that governs the project.
%
% When the programme of the requirement is in another workspace (ismsa_programmeExternal), the
% planned controls are there. They are external implementations, not missing ones: every
% planned control belongs to a home, so it is a programme implementation.
%

ismsa_plannedControlInHome(Requirement, ControlIdentifier, Control) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier),
  ismsa_programmeOf(Requirement, Home),
  field(Control, "base/fieldTypes/identifier", ControlIdentifier),
  base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
  ismsa_closestHome(Control, Home).

link(Control, Requirement, "ismsa/linkTypes/implements") :-
  ismsa_plannedControlInHome(Requirement, _, Control).

ismsa_missingPlannedControl(Requirement, ControlIdentifier) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier),
  not ismsa_plannedControlInHome(Requirement, ControlIdentifier, _),
  not ismsa_programmeExternal(Requirement).

ismsa_externalImplementation(Requirement, ControlIdentifier) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  ismsa_plannedImplementation(RequirementIdentifier, ControlIdentifier),
  ismsa_programmeExternal(Requirement).

ismsa_assessedRequirementMissingPlannedControl(Requirement) :-
  ismsa_missingPlannedControl(Requirement, _).

%
% Partial planned implementation
%
% ismsa_plannedImplementationPartial(RequirementIdentifier) declares that the planned
% controls cover only a part of the requirement. The requirement is not OK until something
% else that implements it is linked. When the programme is in another workspace, no
% planned control is here. Anything that is linked here is then from the organisation, so the
% fact has no effect.
%

ismsa_assessedRequirementPartlyCovered(Requirement) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/identifier", RequirementIdentifier),
  ismsa_plannedImplementationPartial(RequirementIdentifier),
  not ismsa_requirementOwnImplementation(Requirement).

ismsa_requirementOwnImplementation(Requirement) :-
  ismsa_requirementImplementationIncluded(Requirement, Card),
  not ismsa_plannedControlInHome(Requirement, _, Card).

%
% Missing implementation
%
% ismsa_missingImplementation(Requirement, Identifier) says that the card with the
% identifier (base/fieldTypes/identifier) is planned to implement the requirement,
% but is not where the requirement can use it. Requirement is the card key of an
% assessed compliance requirement. ismsa derives the fact for the planned controls
% above. Other modules derive it for their own mappings, for example secdeva for a
% mapped security requirement that is not in the project. The module that derives
% the fact decides where the card must be. ismsa decides the effect and writes the
% explanation: while anything is missing, the requirement is not OK and not in
% progress, so that a partial implementation is not assessed as complete.
%
% A missing card does not exist, so the explanation takes its name from a template
% card with the same identifier. A missing card normally comes from a template, for
% example a control library of ismsa. If no template card has the identifier, the
% explanation gives the identifier.
%

ismsa_missingImplementation(Requirement, ControlIdentifier) :-
  ismsa_missingPlannedControl(Requirement, ControlIdentifier).

ismsa_assessedRequirementMissingImplementation(Requirement) :-
  ismsa_assessedRequirement(Requirement),
  ismsa_missingImplementation(Requirement, _).

ismsa_missingImplementationCount(Requirement, Count) :-
  ismsa_assessedRequirementMissingImplementation(Requirement),
  Count = #count { Identifier : ismsa_missingImplementation(Requirement, Identifier) }.

ismsa_missingImplementationHasTemplate(Identifier) :-
  ismsa_missingImplementation(_, Identifier),
  templateCard(Template),
  field(Template, "base/fieldTypes/identifier", Identifier),
  field(Template, "title", _).

ismsa_missingImplementationName(Identifier, Name) :-
  ismsa_missingImplementationHasTemplate(Identifier),
  Name = #min { Title : templateCard(Template), field(Template, "base/fieldTypes/identifier", Identifier), field(Template, "title", Title) }.

ismsa_missingImplementationName(Identifier, Identifier) :-
  ismsa_missingImplementation(_, Identifier),
  not ismsa_missingImplementationHasTemplate(Identifier).

ismsa_missingImplementationFirst(Requirement, Name) :-
  ismsa_assessedRequirementMissingImplementation(Requirement),
  Name = #min { Missing : ismsa_missingImplementation(Requirement, Identifier), ismsa_missingImplementationName(Identifier, Missing) }.

ismsa_missingImplementationText(Requirement, @concatenate("the planned implementation \"", Name, "\" is missing")) :-
  ismsa_missingImplementationCount(Requirement, 1),
  ismsa_missingImplementationFirst(Requirement, Name).

ismsa_missingImplementationText(Requirement, @concatenate("the planned implementations \"", Name, "\" and ", Count - 1, " more are missing")) :-
  ismsa_missingImplementationCount(Requirement, Count),
  Count > 1,
  ismsa_missingImplementationFirst(Requirement, Name).

%
% External implementation
%
% ismsa_externalImplementation(Requirement, Identifier) says that a governance
% programme in another workspace assesses a part of the requirement (see
% ismsa/calculations/programme). The requirement is assessed on the rest of its
% implementation. Only a requirement that is needed has an external part: a
% requirement that is not needed leaves nothing to assess. A requirement with
% nothing else that counts, linked or missing, is external as a whole: its
% assessment is "Open", and the compliance scores leave it out through
% ismsa_assessedRequirementWhollyExternal, not through the value. A linked
% implementation counts only when it is included
% (ismsa_requirementImplementationIncluded): an excluded one (see below) does not
% count, in the same way as it neither raises nor lowers the assessment. A
% failing implementation always counts, even when it is excluded.
%
% A requirement is not external as a whole when somebody has overridden its
% assessment, or when the requirement itself fails a policy check. The compliance
% scores then count it with its assessment, so that a manual attestation counts
% and a failure gets attention.
%

ismsa_assessedRequirementExternalImplementation(Requirement) :-
  ismsa_assessedRequirementInScope(Requirement),
  ismsa_externalImplementation(Requirement, _).

ismsa_requirementImplementationIncluded(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  not ismsa_requirementImplementationExcluded(Requirement, Card).

ismsa_assessedRequirementWhollyExternal(Requirement) :-
  ismsa_assessedRequirementExternalImplementation(Requirement),
  not ismsa_requirementImplementationIncluded(Requirement, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  not ismsa_assessedRequirementMissingImplementation(Requirement),
  not fieldOverride(Requirement, "base/fieldTypes/assessment", _),
  not base_policyCheckFailure(Requirement, _, _, _).

%
% The cards that a requirement is assessed against: the cards that implement it and
% the evidence that has been linked to it directly. A superseded review does not
% count (see ismsa/calculations/supersededReview).
%

ismsa_requirementImplementation(Requirement, Card) :-
  ismsa_assessedRequirement(Requirement),
  link(Card, Requirement, "ismsa/linkTypes/implements").

ismsa_requirementImplementation(Requirement, Card) :-
  ismsa_assessedRequirement(Requirement),
  link(Card, Requirement, "ismsa/linkTypes/evidences"),
  not ismsa_supersededReview(Requirement, Card).

% An implementation is complete when it has been assessed as OK. Cards and external
% items that do not carry an assessment of their own, such as tasks and Jira issues,
% are complete when they are closed, but not when they are closed as not applicable
% (closedNotApplicable). Base derives closedNotApplicable for its cards in the state
% "Closed as not applicable", and connectors generate it for external items.

ismsa_requirementImplementationComplete(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "ok").

ismsa_requirementImplementationComplete(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  not field(Card, "base/fieldTypes/assessment", _),
  field(Card, "workflowStateCategory", "closed"),
  not closedNotApplicable(Card).

% An implementation is excluded when it has been assessed as not applicable, or when
% it is a card or an external item without an assessment that is closed as not
% applicable. An excluded implementation neither raises nor lowers the assessment of
% the requirement.

ismsa_requirementImplementationExcluded(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notApplicable").

ismsa_requirementImplementationExcluded(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  not field(Card, "base/fieldTypes/assessment", _),
  closedNotApplicable(Card).

% An implementation is failing when it has been assessed as not OK, or when it has
% policy check failures of its own.

ismsa_requirementImplementationFailing(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notOk").

ismsa_requirementImplementationFailing(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  base_policyCheckFailure(Card, _, _, _).

% Everything else is still pending: the work has been linked but it is not ready yet.

ismsa_requirementImplementationPending(Requirement, Card) :-
  ismsa_requirementImplementation(Requirement, Card),
  not ismsa_requirementImplementationComplete(Requirement, Card),
  not ismsa_requirementImplementationExcluded(Requirement, Card),
  not ismsa_requirementImplementationFailing(Requirement, Card).

% A pending implementation that has not started: its assessment is "Not started"
% or "Open" (an internal control that is not scoped yet), or it has no assessment
% and its workflow state is in the category "initial". The requirement has
% started when something pending has started or something is complete.

ismsa_requirementImplementationNotStarted(Requirement, Card) :-
  ismsa_requirementImplementationPending(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "notStarted").

ismsa_requirementImplementationNotStarted(Requirement, Card) :-
  ismsa_requirementImplementationPending(Requirement, Card),
  field(Card, "base/fieldTypes/assessment", "open").

ismsa_requirementImplementationNotStarted(Requirement, Card) :-
  ismsa_requirementImplementationPending(Requirement, Card),
  not field(Card, "base/fieldTypes/assessment", _),
  field(Card, "workflowStateCategory", "initial").

ismsa_requirementImplementationStarted(Requirement) :-
  ismsa_requirementImplementationPending(Requirement, Card),
  not ismsa_requirementImplementationNotStarted(Requirement, Card).

ismsa_requirementImplementationStarted(Requirement) :-
  ismsa_requirementImplementationComplete(Requirement, _).

% The explanation of a failing requirement names the failing implementation: the
% first by title, and a count of the others.

ismsa_requirementFailingName(Requirement, Name) :-
  ismsa_requirementImplementationFailing(Requirement, _),
  Name = #min { Title : ismsa_requirementImplementationFailing(Requirement, Card), field(Card, "title", Title) },
  Name != #sup.

ismsa_requirementFailingDetail(Requirement, @concatenate(": ", Name)) :-
  ismsa_requirementFailingName(Requirement, Name),
  #count { Card : ismsa_requirementImplementationFailing(Requirement, Card) } = 1.

ismsa_requirementFailingDetail(Requirement, @concatenate(": ", Name, " and ", Others, " more")) :-
  ismsa_requirementFailingName(Requirement, Name),
  Count = #count { Card : ismsa_requirementImplementationFailing(Requirement, Card) },
  Count > 1,
  Others = Count - 1.

% Not applicable, because the requirement has been marked out of scope

ismsa_assessedRequirementAssessment(Requirement, "notApplicable", "The requirement has been marked as not needed") :-
  ismsa_assessedRequirementOutOfScope(Requirement).

% Not OK, because the requirement itself has failed policy checks

ismsa_assessedRequirementAssessment(Requirement, "notOk", "The requirement has failed policy checks") :-
  ismsa_assessedRequirementInScope(Requirement),
  base_policyCheckFailure(Requirement, _, _, _).

% Not OK, because something that implements the requirement is failing

ismsa_assessedRequirementAssessment(Requirement, "notOk", @concatenate("The requirement is needed, but the linked implementation is not acceptable", Detail)) :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  ismsa_requirementFailingDetail(Requirement, Detail).

ismsa_assessedRequirementAssessment(Requirement, "notOk", "The requirement is needed, but the linked implementation is not acceptable") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  ismsa_requirementImplementationFailing(Requirement, _),
  not ismsa_requirementFailingDetail(Requirement, _).

% Not started, because a card that is planned to implement the requirement is
% missing, for example a planned control that is not in the home of the
% requirement. A requirement in scope is "Open" only when a governance programme
% in another workspace assesses all of it (see the rule above).

ismsa_assessedRequirementAssessment(Requirement, "notStarted", @concatenate("The requirement is needed, but ", Text)) :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  ismsa_missingImplementationText(Requirement, Text).

% Open, because a governance programme in another workspace assesses the whole
% requirement

ismsa_assessedRequirementAssessment(Requirement, "open", "The requirement is needed. The governance programme in another workspace assesses it") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  ismsa_assessedRequirementWhollyExternal(Requirement).

% Not started, because nothing has been linked to the requirement yet

ismsa_assessedRequirementAssessment(Requirement, "notStarted", "The requirement is needed, but nothing has been linked to implement it yet") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementation(Requirement, _),
  not ismsa_assessedRequirementMissingImplementation(Requirement),
  not ismsa_assessedRequirementWhollyExternal(Requirement).

% In progress, because something has been linked and has started, but it is not
% ready yet

ismsa_assessedRequirementAssessment(Requirement, "inProgress", "The requirement is needed, but the linked implementation is not ready yet") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  ismsa_requirementImplementationPending(Requirement, _),
  ismsa_requirementImplementationStarted(Requirement),
  not ismsa_assessedRequirementMissingImplementation(Requirement).

% Not started, because something has been linked, but nothing of it has started
% yet. A new project, where every linked control and security requirement is
% "Not started", is not shown as in progress.

ismsa_assessedRequirementAssessment(Requirement, "notStarted", "The requirement is needed, but nothing that implements it has started yet") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  ismsa_requirementImplementationPending(Requirement, _),
  not ismsa_requirementImplementationStarted(Requirement),
  not ismsa_assessedRequirementMissingImplementation(Requirement).

% Not started, because everything that was linked to the requirement is out of scope itself

ismsa_assessedRequirementAssessment(Requirement, "notStarted", "The requirement is needed, but everything that was linked to it is not needed") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  not ismsa_requirementImplementationPending(Requirement, _),
  not ismsa_requirementImplementationComplete(Requirement, _),
  ismsa_requirementImplementation(Requirement, _),
  not ismsa_assessedRequirementMissingImplementation(Requirement),
  not ismsa_assessedRequirementWhollyExternal(Requirement).

% In progress, because everything that was linked is ready, but the planned controls
% cover only a part of the requirement

ismsa_assessedRequirementAssessment(Requirement, "inProgress", "The requirement is needed, but the planned activities cover only a part of it. Link the activity or the process that covers the rest") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  not ismsa_requirementImplementationPending(Requirement, _),
  ismsa_requirementImplementationComplete(Requirement, _),
  not ismsa_assessedRequirementMissingImplementation(Requirement),
  ismsa_assessedRequirementPartlyCovered(Requirement).

% OK, because the requirement is in scope and everything that implements it is ready

ismsa_assessedRequirementAssessment(Requirement, "ok", "The requirement is needed, and the linked implementation is acceptable") :-
  ismsa_assessedRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_requirementImplementationFailing(Requirement, _),
  not ismsa_requirementImplementationPending(Requirement, _),
  ismsa_requirementImplementationComplete(Requirement, _),
  not ismsa_assessedRequirementMissingImplementation(Requirement),
  not ismsa_assessedRequirementPartlyCovered(Requirement).

%
% The calculated fields
%

fieldCalculated(Requirement, "base/fieldTypes/assessment", Assessment) :-
  ismsa_assessedRequirementAssessment(Requirement, Assessment, _).

% The calculated explanation explains the calculated assessment. Once the assessment has
% been overridden, no calculated explanation applies: explaining an overridden assessment
% is the author's job, and the policy check below asks for it. This matters here because
% overriding the assessment is how a requirement that cannot be evidenced automatically
% is attested manually. Without this condition the card would show the overridden
% assessment next to an explanation of a different one.

ismsa_assessedRequirementExplanation(Requirement, Explanation) :-
  ismsa_assessedRequirementAssessment(Requirement, _, Explanation),
  not ismsa_assessedRequirementExternalImplementation(Requirement).

ismsa_assessedRequirementExplanation(Requirement, Explanation) :-
  ismsa_assessedRequirementAssessment(Requirement, _, Explanation),
  ismsa_assessedRequirementWhollyExternal(Requirement).

% A requirement with an external part and other implementation gets a sentence
% that says who assesses the rest.

ismsa_assessedRequirementExplanation(Requirement, @concatenate(Explanation, ". The governance programme in another workspace assesses the rest")) :-
  ismsa_assessedRequirementAssessment(Requirement, _, Explanation),
  ismsa_assessedRequirementExternalImplementation(Requirement),
  not ismsa_assessedRequirementWhollyExternal(Requirement).

fieldCalculated(Requirement, "base/fieldTypes/assessmentExplanation", Explanation) :-
  ismsa_assessedRequirementExplanation(Requirement, Explanation),
  not fieldOverride(Requirement, "base/fieldTypes/assessment", _).

policyCheckSuccess(Requirement, "Compliance requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "ok"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

policyCheckSuccess(Requirement, "Compliance requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_assessedRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "notApplicable"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

%
% Justification is required if the requirement is out of scope
%

transitionDenied(
  Requirement,
  "Mark as not needed",
  "To mark this requirement as not needed, you must first provide a justification. Fill in the field 'Justification of the need'."
) :-
    ismsa_assessedRequirement(Requirement),
    not field(Requirement, "base/fieldTypes/justification", _).

policyCheckFailure(
  Requirement,
  "Compliance requirement",
  "Justification missing",
  "A justification of the need is mandatory for requirements that have been marked as not needed. Set this field",
  "base/fieldTypes/justification"
) :-
    ismsa_assessedRequirementOutOfScope(Requirement),
    not field(Requirement, "base/fieldTypes/justification", _).

%
% Policy check: Assessment has been overridden but the explanation has not been updated
%
% Overriding the assessment is how a requirement that cannot be evidenced automatically
% is attested manually, so the explanation is what makes the attestation auditable.
%

policyCheckFailure(
  Requirement,
  "Compliance requirement",
  "Assessment explanation not given for overridden assessment",
  "The assessment field has been overridden, but the assessment explanation has not been updated. Explain the assessment by overriding the assessment explanation field.",
  "base/fieldTypes/assessmentExplanation"
) :-
  ismsa_assessedRequirement(Requirement),
  fieldOverride(Requirement, "base/fieldTypes/assessment", _),
  not fieldOverride(Requirement, "base/fieldTypes/assessmentExplanation", _).
