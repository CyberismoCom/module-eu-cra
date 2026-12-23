%
% Rules for calculating the Stage, the Assessment, and the Assessment explanation
% of an assessed security requirement.
%
% An assessed security requirement is a technical requirement for a product,
% solution, or service. It is in scope by default, as an assessed compliance
% requirement is. Its status is calculated from its reviews, its implementation
% work, and its verifications, not set by moving it in a workflow.
%
% The stage is the position of the requirement in its lifecycle. It is decided in
% this order:
%    1. Out of scope: not applicable.
%    2. Failed policy checks: not OK.
%    3. A review asks for changes: not OK.
%    4. No review role has answered: not started.
%    5. Some review roles have answered, but not all: review in progress.
%    6. A verification or a part is failing or has failed policy checks: not
%       OK.
%    7. Implementation work is open: implementation in progress.
%    8. A verification or a part is not ready: verification in progress.
%    9. A verification is complete: OK.
%   10. A part is done, but nothing verifies the requirement itself: to be
%       verified.
%   11. The implementation work is done: to be verified.
%   12. Everything that verifies the requirement is not applicable: content
%       ready.
%   13. Nothing implements or verifies the requirement, or the only work on it
%       is not applicable: content ready.
%
% The rules of the stage below have the same numbers.
%
% The review of a requirement is optional, and it is not in use by default. See
% "The requirement review is optional" below. Without the reviews, steps 3 to 5 do
% not apply, and steps 12 and 13 give "not started" and not "content ready": a new
% requirement that nobody has worked on is not in progress.
%
% Open implementation work comes before the verifications. A requirement is not OK
% while work that implements it is still open, even when its tests pass. A
% verification or a part counts only when its card passes its own policy checks,
% but work counts by its state alone.
%
% A verification and a part are both conditions of the requirement: the
% requirement is not OK while one of them is open or fails. Only a verification
% makes the requirement OK. Parts that are done do not verify the requirement,
% because nothing says that the parts cover it in full. Where they do, a person
% links a verification to the requirement itself, for example a review that
% says so. Step 10 comes before step 11, so a requirement with done parts and
% done implementation work gets the explanation of step 10.
%
% The stage is the only status that a person overrides. The assessment follows
% from it through ismsa_securityRequirementStageAssessment, so an overridden stage moves the
% assessment, the status indicator, and everything that reads the assessment.
% "Not started" and "In progress" are the assessment values of internal controls
% and compliance requirements. "Not OK" is for failures only.
%
% ismsa_securityRequirementStage(Requirement, Stage, Explanation) pairs a stage
% with its explanation. Each requirement gets exactly one stage.
%
% Links from people, other modules, and connectors
%
% Everything that implements or verifies a requirement reaches it through a
% link, from a card or from an external item of a connector:
%
%   - "implements": implementation work, for example a task or an issue in an
%     issue tracker. Only the state of the work counts: open or done.
%   - "evidences": a verification, for example a review, a document, or a test.
%   - "partOfRequirement": a detailed security requirement that is a part of
%     this one, for example an own component capability that is a part of an
%     essential security requirement. A part that is open or that fails holds
%     the requirement back. A part that is OK does not verify the requirement.
%
% A person or an AI agent creates the links. A module or a connector can also
% emit them as calculated links, for example from mapping facts by identifier,
% or when a test carries the card key of the requirement as a tag:
%
%   link(("my-ci", "test-42"), ismsa_abc123, "ismsa/linkTypes/evidences").
%
% Core shows such a link on the card as a calculated link. Other modules add
% links and not rules: the predicates in this file are internal.
%
% A linked card or external item counts by these fields:
%
%   - base/fieldTypes/assessment: "ok" is done work, a complete verification,
%     or a done part, "notOk" is a failing verification or part, and
%     "notApplicable" is excluded. A
%     connector that reads test results gives each test the assessment of its
%     latest result.
%   - workflowStateCategory, when there is no assessment: "closed" is done
%     work, a complete verification, or a done part, unless closedNotApplicable
%     holds for the item. Then it is excluded.
%
% An item without either field is open work, or a verification or a part that
% is not ready, for example a test that has not run yet.
%

ismsa_securityRequirement(Requirement) :-
  base_projectCardType(Requirement, "ismsa/cardTypes/assessedSecurityRequirement").

ismsa_securityRequirementInScope(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "workflowState", "Needed").

ismsa_securityRequirementOutOfScope(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "workflowState", "Not needed").

%
% The requirement review is optional
%
% The four reviews come from IEC 62443-4-1, and not every team needs them. The
% field "Requirement review" (ismsa/fieldTypes/requirementReview) says whether
% the requirements are reviewed. Its values are "notInUse" and "fourRoles". It is
% an enum and not a boolean, so that another kind of review, for example by the
% product owner only, can be added later as a new value.
%
% A card type of another module can have the field, for example a register of
% requirements. That is where a team sets it. The other module adds the field to
% its card type and no rules. On a requirement the field is
% calculated: it shows the value of the nearest card above the requirement that
% has one, and "notInUse" if no card has a value. An override on the requirement
% changes the value for that requirement and for the requirements below it.
%
% When the review is not in use, the review results do not count for the stage,
% the review table does not show, and the policy checks of the review record do
% not run. The review fields keep their values.

% ismsa_securityRequirementReviewSetting(Requirement, Card, Value): Card is above
% Requirement and sets Value. For a requirement above, only an override counts,
% because its calculated value comes itself from a card above it.

ismsa_securityRequirementReviewSetting(Requirement, Card, Value) :-
  ismsa_securityRequirement(Requirement),
  ancestor(Requirement, Card),
  not ismsa_securityRequirement(Card),
  field(Card, "ismsa/fieldTypes/requirementReview", Value).

ismsa_securityRequirementReviewSetting(Requirement, Card, Value) :-
  ismsa_securityRequirement(Requirement),
  ancestor(Requirement, Card),
  ismsa_securityRequirement(Card),
  fieldOverride(Card, "ismsa/fieldTypes/requirementReview", Value).

% A value that a nearer card overrides

ismsa_securityRequirementReviewSettingOverridden(Requirement, Card) :-
  ismsa_securityRequirementReviewSetting(Requirement, Card, _),
  ismsa_securityRequirementReviewSetting(Requirement, Nearer, _),
  ancestor(Nearer, Card).

fieldCalculated(Requirement, "ismsa/fieldTypes/requirementReview", Value) :-
  ismsa_securityRequirementReviewSetting(Requirement, Card, Value),
  not ismsa_securityRequirementReviewSettingOverridden(Requirement, Card).

fieldCalculated(Requirement, "ismsa/fieldTypes/requirementReview", "notInUse") :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewSetting(Requirement, _, _).

% The body reads the field and not the calculated value, so that an override on
% the requirement decides.

ismsa_securityRequirementReviewsOn(Requirement) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "ismsa/fieldTypes/requirementReview", "fourRoles").

%
% Reviews: one result field for each review role
%

% ismsa_securityRequirementReview(Order, Role, ResultField, ReviewerField, DateField, CommentField)
% These fields are not in the metadata of the card. The report
% ismsa/reports/securityRequirementReviews shows them as a table in the content.

ismsa_securityRequirementReview(1, "Architecture",
  "ismsa/fieldTypes/architectureReview", "ismsa/fieldTypes/architectureReviewer",
  "ismsa/fieldTypes/architectureReviewDate", "ismsa/fieldTypes/architectureReviewComment").
ismsa_securityRequirementReview(2, "Test",
  "ismsa/fieldTypes/testReview", "ismsa/fieldTypes/testReviewer",
  "ismsa/fieldTypes/testReviewDate", "ismsa/fieldTypes/testReviewComment").
ismsa_securityRequirementReview(3, "Security",
  "ismsa/fieldTypes/securityReview", "ismsa/fieldTypes/securityReviewer",
  "ismsa/fieldTypes/securityReviewDate", "ismsa/fieldTypes/securityReviewComment").
ismsa_securityRequirementReview(4, "Product owner",
  "ismsa/fieldTypes/productOwnerReview", "ismsa/fieldTypes/productOwnerReviewer",
  "ismsa/fieldTypes/productOwnerReviewDate", "ismsa/fieldTypes/productOwnerReviewComment").

% A review role that has given a result, of a requirement in scope that uses the
% reviews.

ismsa_securityRequirementReviewAnswered(Requirement, Order, Result) :-
  ismsa_securityRequirementInScope(Requirement),
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReview(Order, _, ResultField, _, _, _),
  field(Requirement, ResultField, Result),
  Result != "open".

% A review role of a requirement in scope that has not answered yet. The report
% ismsa/reports/securityRequirementReviews shows the button "Approve" for these
% roles only, and the program of the button records nothing for any other role.
% A result that a role has given is changed by hand or with "Reopen reviews".

ismsa_securityRequirementReviewWaiting(Requirement, Field) :-
  ismsa_securityRequirementInScope(Requirement),
  ismsa_securityRequirementReviewsOn(Requirement),
  ismsa_securityRequirementReview(Order, _, Field, _, _, _),
  not ismsa_securityRequirementReviewAnswered(Requirement, Order, _).

% A requirement that at least one review role has answered is under review, even
% when the other roles have not answered yet.

ismsa_securityRequirementReviewStarted(Requirement) :-
  ismsa_securityRequirementReviewAnswered(Requirement, _, _).

ismsa_securityRequirementReviewChangesNeeded(Requirement) :-
  ismsa_securityRequirementReviewAnswered(Requirement, _, "deviation").

%
% Implementation work: the cards and the external items that implement the
% requirement
%
% A security requirement that is linked to another one with "implements" is not
% implementation work, and these rules ignore the link. A detailed requirement
% is a part of a general one with "partOfRequirement" instead, and it counts
% as a part.
%
ismsa_securityRequirementWork(Requirement, Item) :-
  ismsa_securityRequirement(Requirement),
  link(Item, Requirement, "ismsa/linkTypes/implements"),
  not ismsa_securityRequirement(Item).

%
% Verifications: cards and external items that verify the requirement. A
% superseded review does not count (see ismsa/calculations/supersededReview).
%

ismsa_securityRequirementVerification(Requirement, Item) :-
  ismsa_securityRequirement(Requirement),
  link(Item, Requirement, "ismsa/linkTypes/evidences"),
  not ismsa_supersededReview(Requirement, Item).

%
% Parts: detailed requirements that are a part of the requirement
%

ismsa_securityRequirementPart(Requirement, Item) :-
  ismsa_securityRequirement(Requirement),
  link(Item, Requirement, "ismsa/linkTypes/partOfRequirement").

% A requirement must not be a part of itself, directly or through other
% requirements. In such a cycle the stage of each requirement would depend on
% itself. ismsa_securityRequirementPartBelow(Requirement, Item) holds when Item
% is a part of Requirement at any depth. Each requirement of a cycle fails a
% policy check that names its part in the cycle, so each of them is not OK
% until a person removes one of the links.

ismsa_securityRequirementPartBelow(Requirement, Item) :-
  ismsa_securityRequirementPart(Requirement, Item).

ismsa_securityRequirementPartBelow(Requirement, Item) :-
  ismsa_securityRequirementPartBelow(Requirement, Between),
  ismsa_securityRequirementPart(Between, Item).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Requirement is a part of itself",
  @concatenate("The requirement is a part of itself through its part \"", Title, "\". Remove one of the links \"is part of requirement\" between these requirements.")
) :-
  ismsa_securityRequirementPart(Requirement, Item),
  ismsa_securityRequirementPartBelow(Item, Requirement),
  field(Item, "title", Title).

%
% Conditions: the verifications and the parts. The requirement is not OK while
% a condition is open or fails.
%

ismsa_securityRequirementCondition(Requirement, Item) :-
  ismsa_securityRequirementVerification(Requirement, Item).

ismsa_securityRequirementCondition(Requirement, Item) :-
  ismsa_securityRequirementPart(Requirement, Item).

%
% The state of a linked item: done, excluded, or failing
%
% Work, verifications, and parts count in the same way. Done is done work, a
% complete verification, or a done part. A card or an external item without an assessment counts by its
% workflow state category. A closed one is not applicable when
% closedNotApplicable holds for it: it is excluded, and it is not done. Base
% derives closedNotApplicable for its cards in "Closed as not applicable", and
% connectors generate it for external items.

ismsa_securityRequirementLinkedItem(Item) :-
  ismsa_securityRequirementWork(_, Item).

ismsa_securityRequirementLinkedItem(Item) :-
  ismsa_securityRequirementCondition(_, Item).

ismsa_securityRequirementItemDone(Item) :-
  ismsa_securityRequirementLinkedItem(Item),
  field(Item, "base/fieldTypes/assessment", "ok").

ismsa_securityRequirementItemDone(Item) :-
  ismsa_securityRequirementLinkedItem(Item),
  not field(Item, "base/fieldTypes/assessment", _),
  field(Item, "workflowStateCategory", "closed"),
  not closedNotApplicable(Item).

ismsa_securityRequirementItemExcluded(Item) :-
  ismsa_securityRequirementLinkedItem(Item),
  field(Item, "base/fieldTypes/assessment", "notApplicable").

ismsa_securityRequirementItemExcluded(Item) :-
  ismsa_securityRequirementLinkedItem(Item),
  not field(Item, "base/fieldTypes/assessment", _),
  closedNotApplicable(Item).

% A failing condition is not OK, or its card has failed its own policy checks.
% Only verifications and parts fail: work counts by its state alone.

ismsa_securityRequirementConditionFailing(Requirement, Item) :-
  ismsa_securityRequirementCondition(Requirement, Item),
  field(Item, "base/fieldTypes/assessment", "notOk").

ismsa_securityRequirementConditionFailing(Requirement, Item) :-
  ismsa_securityRequirementCondition(Requirement, Item),
  base_policyCheckFailure(Item, _, _, _).

%
% Summary predicates for the stage
%

ismsa_securityRequirementHasWork(Requirement) :-
  ismsa_securityRequirementWork(Requirement, Item),
  not ismsa_securityRequirementItemExcluded(Item).

ismsa_securityRequirementHasOpenWork(Requirement) :-
  ismsa_securityRequirementWork(Requirement, Item),
  not ismsa_securityRequirementItemDone(Item),
  not ismsa_securityRequirementItemExcluded(Item).

ismsa_securityRequirementHasVerification(Requirement) :-
  ismsa_securityRequirementVerification(Requirement, _).

ismsa_securityRequirementHasFailingCondition(Requirement) :-
  ismsa_securityRequirementConditionFailing(Requirement, _).

ismsa_securityRequirementHasPendingCondition(Requirement) :-
  ismsa_securityRequirementCondition(Requirement, Item),
  not ismsa_securityRequirementItemDone(Item),
  not ismsa_securityRequirementItemExcluded(Item),
  not ismsa_securityRequirementConditionFailing(Requirement, Item).

ismsa_securityRequirementHasCompleteVerification(Requirement) :-
  ismsa_securityRequirementVerification(Requirement, Item),
  ismsa_securityRequirementItemDone(Item).

% A done part does not verify the requirement. It only says that work on the
% requirement has come as far as its parts go.

ismsa_securityRequirementHasDonePart(Requirement) :-
  ismsa_securityRequirementPart(Requirement, Item),
  ismsa_securityRequirementItemDone(Item).

% The requirement is in scope, has no policy check failures, and its reviews are
% done without requests for changes, or the reviews are not in use. Only then do
% the links decide: the implementation work, the verifications, and the parts.

ismsa_securityRequirementLinksDecide(Requirement) :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  not ismsa_securityRequirementReviewWaiting(Requirement, _).

%
% The stage
%
% ismsa_securityRequirementStageCase(Requirement, Case) says which step of the
% order at the start of this file decides. The bodies of the rules are mutually
% exclusive, so that each requirement gets exactly one case. The stage and the
% explanation of a case depend on whether the reviews are in use, see the table
% below.

% Step 1
ismsa_securityRequirementStageCase(Requirement, "outOfScope") :-
  ismsa_securityRequirementOutOfScope(Requirement).

% Step 2
ismsa_securityRequirementStageCase(Requirement, "policyFailure") :-
  ismsa_securityRequirementInScope(Requirement),
  base_policyCheckFailure(Requirement, _, _, _).

% Step 3
ismsa_securityRequirementStageCase(Requirement, "changesNeeded") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  ismsa_securityRequirementReviewChangesNeeded(Requirement).

% Step 4
ismsa_securityRequirementStageCase(Requirement, "notReviewed") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  ismsa_securityRequirementReviewWaiting(Requirement, _),
  not ismsa_securityRequirementReviewStarted(Requirement).

% Step 5
ismsa_securityRequirementStageCase(Requirement, "partlyReviewed") :-
  ismsa_securityRequirementInScope(Requirement),
  not base_policyCheckFailure(Requirement, _, _, _),
  not ismsa_securityRequirementReviewChangesNeeded(Requirement),
  ismsa_securityRequirementReviewWaiting(Requirement, _),
  ismsa_securityRequirementReviewStarted(Requirement).

% Step 6
ismsa_securityRequirementStageCase(Requirement, "conditionFailing") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  ismsa_securityRequirementHasFailingCondition(Requirement).

% Step 7
ismsa_securityRequirementStageCase(Requirement, "implementationOpen") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  ismsa_securityRequirementHasOpenWork(Requirement).

% Step 8
ismsa_securityRequirementStageCase(Requirement, "conditionPending") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasOpenWork(Requirement),
  ismsa_securityRequirementHasPendingCondition(Requirement).

% Step 9
ismsa_securityRequirementStageCase(Requirement, "verified") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasOpenWork(Requirement),
  not ismsa_securityRequirementHasPendingCondition(Requirement),
  ismsa_securityRequirementHasCompleteVerification(Requirement).

% Step 10
ismsa_securityRequirementStageCase(Requirement, "partsDone") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasOpenWork(Requirement),
  not ismsa_securityRequirementHasPendingCondition(Requirement),
  not ismsa_securityRequirementHasCompleteVerification(Requirement),
  ismsa_securityRequirementHasDonePart(Requirement).

% Step 11
ismsa_securityRequirementStageCase(Requirement, "implementationDone") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasOpenWork(Requirement),
  not ismsa_securityRequirementHasPendingCondition(Requirement),
  not ismsa_securityRequirementHasCompleteVerification(Requirement),
  not ismsa_securityRequirementHasDonePart(Requirement),
  ismsa_securityRequirementHasWork(Requirement).

% Step 12
ismsa_securityRequirementStageCase(Requirement, "verificationNotApplicable") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasPendingCondition(Requirement),
  not ismsa_securityRequirementHasCompleteVerification(Requirement),
  not ismsa_securityRequirementHasDonePart(Requirement),
  not ismsa_securityRequirementHasWork(Requirement),
  ismsa_securityRequirementHasVerification(Requirement).

% Step 13. A requirement without a verification can still have parts, so the
% conditions on the parts keep this case apart from steps 6, 8, and 10. A part
% that is not applicable is ignored.
ismsa_securityRequirementStageCase(Requirement, "nothingYet") :-
  ismsa_securityRequirementLinksDecide(Requirement),
  not ismsa_securityRequirementHasFailingCondition(Requirement),
  not ismsa_securityRequirementHasPendingCondition(Requirement),
  not ismsa_securityRequirementHasDonePart(Requirement),
  not ismsa_securityRequirementHasWork(Requirement),
  not ismsa_securityRequirementHasVerification(Requirement).

% ismsa_securityRequirementStageText(Case, Reviews, Stage, Explanation)
% Reviews is "on" or "off". The cases "changesNeeded", "notReviewed", and
% "partlyReviewed" do not occur when the reviews are not in use. Without the
% reviews, a requirement that nothing implements or verifies is not started,
% and the stage "content ready" does not occur.

ismsa_securityRequirementStageText("outOfScope", ("on"; "off"), "notApplicable", "The requirement has been marked as not needed").
ismsa_securityRequirementStageText("policyFailure", ("on"; "off"), "notOk", "The requirement has failed policy checks").
ismsa_securityRequirementStageText("changesNeeded", "on", "notOk", "A review of the requirement asks for changes").
ismsa_securityRequirementStageText("notReviewed", "on", "notStarted", "The requirement is needed, but no review role has answered yet").
ismsa_securityRequirementStageText("partlyReviewed", "on", "reviewInProgress", "The requirement is under review, but the review roles have not all answered yet").

ismsa_securityRequirementStageText("conditionFailing", "on", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks").
ismsa_securityRequirementStageText("conditionFailing", "off", "notOk", "A verification or a part of the requirement is failing or has failed policy checks").

ismsa_securityRequirementStageText("implementationOpen", "on", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_securityRequirementStageText("implementationOpen", "off", "implementationInProgress", "The implementation work is under way").

ismsa_securityRequirementStageText("conditionPending", "on", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_securityRequirementStageText("conditionPending", "off", "verificationInProgress", "A verification or a part of the requirement is not ready yet").

ismsa_securityRequirementStageText("verified", "on", "ok", "The requirement has been reviewed and verified").
ismsa_securityRequirementStageText("verified", "off", "ok", "The requirement has been verified").

ismsa_securityRequirementStageText("partsDone", ("on"; "off"), "toBeVerified", "The parts of the requirement are done, but nothing verifies the requirement itself yet").

ismsa_securityRequirementStageText("implementationDone", ("on"; "off"), "toBeVerified", "The implementation work is done, but nothing verifies the requirement yet").

ismsa_securityRequirementStageText("verificationNotApplicable", "on", "contentReady", "The requirement has been reviewed, but everything that verifies it is not applicable").
ismsa_securityRequirementStageText("verificationNotApplicable", "off", "notStarted", "The requirement is needed, but everything that verifies it is not applicable").

ismsa_securityRequirementStageText("nothingYet", "on", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_securityRequirementStageText("nothingYet", "off", "notStarted", "The requirement is needed, but nothing implements or verifies it yet, or the only work on it is not applicable").

ismsa_securityRequirementReviewMode(Requirement, "on") :-
  ismsa_securityRequirementReviewsOn(Requirement).

ismsa_securityRequirementReviewMode(Requirement, "off") :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewsOn(Requirement).

% A failing verification or part is named in the explanation, so that the
% reader finds it. One verification can verify many requirements, and then each
% of them names it. With more than one failing verification or part, the
% explanation names the first by title and counts the others.

ismsa_securityRequirementFailingName(Requirement, Name) :-
  ismsa_securityRequirementHasFailingCondition(Requirement),
  Name = #min { Title : ismsa_securityRequirementConditionFailing(Requirement, Item), field(Item, "title", Title) },
  Name != #sup.

ismsa_securityRequirementStageDetail(Requirement, @concatenate(": ", Name)) :-
  ismsa_securityRequirementStageCase(Requirement, "conditionFailing"),
  ismsa_securityRequirementFailingName(Requirement, Name),
  #count { Item : ismsa_securityRequirementConditionFailing(Requirement, Item) } = 1.

ismsa_securityRequirementStageDetail(Requirement, @concatenate(": ", Name, " and ", Others, " more")) :-
  ismsa_securityRequirementStageCase(Requirement, "conditionFailing"),
  ismsa_securityRequirementFailingName(Requirement, Name),
  Count = #count { Item : ismsa_securityRequirementConditionFailing(Requirement, Item) },
  Count > 1,
  Others = Count - 1.

ismsa_securityRequirementStage(Requirement, Stage, @concatenate(Text, Detail)) :-
  ismsa_securityRequirementStageCase(Requirement, Case),
  ismsa_securityRequirementReviewMode(Requirement, Reviews),
  ismsa_securityRequirementStageText(Case, Reviews, Stage, Text),
  ismsa_securityRequirementStageDetail(Requirement, Detail).

ismsa_securityRequirementStage(Requirement, Stage, Text) :-
  ismsa_securityRequirementStageCase(Requirement, Case),
  ismsa_securityRequirementReviewMode(Requirement, Reviews),
  ismsa_securityRequirementStageText(Case, Reviews, Stage, Text),
  not ismsa_securityRequirementStageDetail(Requirement, _).

%
% The assessment follows from the stage
%

ismsa_securityRequirementStageAssessment("notStarted", "notStarted").
ismsa_securityRequirementStageAssessment("reviewInProgress", "inProgress").
ismsa_securityRequirementStageAssessment("contentReady", "inProgress").
ismsa_securityRequirementStageAssessment("implementationInProgress", "inProgress").
ismsa_securityRequirementStageAssessment("toBeVerified", "inProgress").
ismsa_securityRequirementStageAssessment("verificationInProgress", "inProgress").
ismsa_securityRequirementStageAssessment("ok", "ok").
ismsa_securityRequirementStageAssessment("notOk", "notOk").
ismsa_securityRequirementStageAssessment("notApplicable", "notApplicable").

%
% The calculated fields
%

fieldCalculated(Requirement, "ismsa/fieldTypes/securityRequirementStage", Stage) :-
  ismsa_securityRequirementStage(Requirement, Stage, _).

% The body reads the field and not the calculated value, so that an overridden
% stage moves the assessment with it.

fieldCalculated(Requirement, "base/fieldTypes/assessment", Assessment) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "ismsa/fieldTypes/securityRequirementStage", Stage),
  ismsa_securityRequirementStageAssessment(Stage, Assessment).

% An overridden stage has no calculated explanation. Overriding is how a team
% without a connector tracks the stage by hand, and how a requirement that was
% verified before these rules existed is attested. The policy check below asks for
% the explanation. On this card type the field is displayed as "Stage explanation",
% because it explains the stage, and the assessment follows from the stage.

fieldCalculated(Requirement, "base/fieldTypes/assessmentExplanation", Explanation) :-
  ismsa_securityRequirementStage(Requirement, _, Explanation),
  not fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", _).

policyCheckSuccess(Requirement, "Security requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "ok"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

policyCheckSuccess(Requirement, "Security requirement assessment", @concatenate("Requirement is acceptable: ", Explanation)) :-
  ismsa_securityRequirement(Requirement),
  field(Requirement, "base/fieldTypes/assessment", "notApplicable"),
  field(Requirement, "base/fieldTypes/assessmentExplanation", Explanation).

% An overridden stage hides what the rules calculate, so the reader is told what
% the rules say. An override without an explanation fails the policy check below
% instead, and that failure is itself what the rules would calculate, so the
% notification waits until the person has explained the override.

notification(
  Requirement,
  "Security requirement",
  "The stage has been overridden",
  @concatenate("The rules calculate a different stage. ", Explanation)
) :-
  ismsa_securityRequirement(Requirement),
  fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", Override),
  fieldOverride(Requirement, "base/fieldTypes/assessmentExplanation", _),
  ismsa_securityRequirementStage(Requirement, Calculated, Explanation),
  Calculated != Override.

%
% The record of a review: who reviewed, when, and a comment
%
% A review that has a result needs a reviewer and a date. "Changes needed" and
% "Not applicable" also need a comment, as the checklist of base does. These
% checks run only when the reviews are in use.

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Reviewer missing",
  @concatenate("The review has a result, but no reviewer. Role: ", Role),
  ReviewerField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, _),
  ismsa_securityRequirementReview(Order, Role, _, ReviewerField, _, _),
  not field(Requirement, ReviewerField, _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Review date missing",
  @concatenate("The review has a result, but no date. Role: ", Role),
  DateField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, _),
  ismsa_securityRequirementReview(Order, Role, _, _, DateField, _),
  not field(Requirement, DateField, _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Review comment missing",
  @concatenate("A review that asks for changes or is not applicable needs a comment. Role: ", Role),
  CommentField
) :-
  ismsa_securityRequirementReviewAnswered(Requirement, Order, Result),
  Result = ("deviation"; "notApplicable"),
  ismsa_securityRequirementReview(Order, Role, _, _, _, CommentField),
  not field(Requirement, CommentField, _).

% "Reopen reviews" starts a new review round, for example after the text of the
% requirement has changed. It sets each result back to "Not reviewed", and it
% clears the reviewers and the dates. A result of the new round then never stands
% next to the reviewer or the date of the earlier round, and the policy checks
% above ask for the reviewer again. The comments stay, so that the reviewers of
% the new round see what the earlier round asked for.

onTransitionSetField(Requirement, "Reopen reviews", Requirement, ResultField, "open") :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReview(_, _, ResultField, _, _, _).

onTransitionSetField(Requirement, "Reopen reviews", Requirement, ReviewerField, null) :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReview(_, _, _, ReviewerField, _, _).

onTransitionSetField(Requirement, "Reopen reviews", Requirement, DateField, null) :-
  ismsa_securityRequirement(Requirement),
  ismsa_securityRequirementReview(_, _, _, _, DateField, _).

% A new review round has no meaning when the reviews are not in use.

transitionDenied(
  Requirement,
  "Reopen reviews",
  "The requirement review is not in use for this requirement. To use it, set the field \"Requirement review\" on a card above the requirement, or override it on the requirement."
) :-
  ismsa_securityRequirement(Requirement),
  not ismsa_securityRequirementReviewsOn(Requirement).

%
% A justification is required to mark the requirement out of scope
%

transitionDenied(
  Requirement,
  "Mark as not needed",
  "To mark this requirement as not needed, you must first provide a justification. Fill in the field 'Justification of the need'."
) :-
  ismsa_securityRequirement(Requirement),
  not field(Requirement, "base/fieldTypes/justification", _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Justification missing",
  "A justification of the need is mandatory for requirements that have been marked as not needed. Set this field.",
  "base/fieldTypes/justification"
) :-
  ismsa_securityRequirementOutOfScope(Requirement),
  not field(Requirement, "base/fieldTypes/justification", _).

policyCheckFailure(
  Requirement,
  "Security requirement",
  "Stage explanation not given for overridden stage",
  "The stage field has been overridden, but the stage explanation has not been updated. Explain the stage by overriding the stage explanation field.",
  "base/fieldTypes/assessmentExplanation"
) :-
  ismsa_securityRequirement(Requirement),
  fieldOverride(Requirement, "ismsa/fieldTypes/securityRequirementStage", _),
  not fieldOverride(Requirement, "base/fieldTypes/assessmentExplanation", _).
