% Shared predicates: base_controlledDocumentCardType/1,
% base_relaxedDocumentControl/1, base_documentReview/2,
% base_documentHasReview/1, and base_documentReviewed/1. Each one has a
% predicate card in the base documentation, under "For module authors" >
% "Shared predicates".

% Document control for controlled documents and for the document card types
% of other modules. A module adds its own card type with a fact, for example:
%
%     base_controlledDocumentCardType("ismsa/cardTypes/statementOfApplicability").
%
% The card type must use the workflow base/workflows/controlledDocument.
base_controlledDocumentCardType("base/cardTypes/controlledDocument").

base_document(Document) :-
    base_controlledDocumentCardType(CardType),
    base_projectCardType(Document, CardType).

% Document control is strict by default. A project or module can relax it for
% some documents, for example for one card type:
%
%     base_relaxedDocumentControl(Document) :-
%         base_projectCardType(Document, "base/cardTypes/controlledDocument").
%
% For a relaxed document, approved and archived documents can be edited, a
% reopened document does not need a new review, and a failing review task
% does not block approval. A change after approval shows a notification.
#defined base_relaxedDocumentControl/1.

base_documentStrict(Document) :-
    base_document(Document),
    not base_relaxedDocumentControl(Document).

base_documentRelaxed(Document) :-
    base_document(Document),
    base_relaxedDocumentControl(Document).

% The review tasks of a document. A review task that is closed as not
% applicable does not count.
base_documentReview(Document, ReviewTask) :-
    base_document(Document),
    parent(ReviewTask, Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    not field(ReviewTask, "workflowState", "Closed as not applicable").

base_documentHasReview(Document) :-
    base_documentReview(Document, _).

% A review that is not closed yet.
base_documentPendingReview(Document, ReviewTask) :-
    base_documentReview(Document, ReviewTask),
    not field(ReviewTask, "workflowState", "Closed as done").

% A review that is closed as done, and the time it was closed. Core writes
% both timestamps in UTC in the same format, so they compare as strings.
base_documentClosedReview(Document, ReviewTask, Closed) :-
    base_documentReview(Document, ReviewTask),
    field(ReviewTask, "workflowState", "Closed as done"),
    field(ReviewTask, "lastTransitioned", Closed).

% A draft that was reopened, and when. A new draft has no transitions.
base_documentReopened(Document, Reopened) :-
    base_document(Document),
    field(Document, "workflowState", "Draft"),
    field(Document, "lastTransitioned", Reopened).

% A review of the current approval cycle: for a new draft any closed review,
% and for a reopened draft a review closed after the reopen. Reviews closed
% before the reopen are earlier reviews, and the rules for approval ignore
% them.
base_documentCurrentReview(Document, ReviewTask) :-
    base_documentClosedReview(Document, ReviewTask, _),
    not base_documentReopened(Document, _).

base_documentCurrentReview(Document, ReviewTask) :-
    base_documentClosedReview(Document, ReviewTask, Closed),
    base_documentReopened(Document, Reopened),
    Closed >= Reopened.

% The last review that was closed. Approval stamps lastUpdated, so for an
% approved or archived document this is the review that it was approved with.
base_documentLatestReview(Document, ReviewTask) :-
    base_documentClosedReview(Document, ReviewTask, Closed),
    Other <= Closed : base_documentClosedReview(Document, _, Other).

% The reviews that the rules check: the open ones, and for a draft the
% current ones, or for an approved document the latest one. A relaxed draft
% without a current review checks the latest one. The rules do not
% check the reviews of archived documents.
base_documentCheckedReview(Document, ReviewTask) :-
    base_documentPendingReview(Document, ReviewTask),
    not field(Document, "workflowState", "Archived").

base_documentCheckedReview(Document, ReviewTask) :-
    base_documentCurrentReview(Document, ReviewTask),
    field(Document, "workflowState", "Draft").

base_documentCheckedReview(Document, ReviewTask) :-
    base_documentLatestReview(Document, ReviewTask),
    field(Document, "workflowState", "Approved").

% A relaxed draft can be approved without a new review after a reopen. Then
% check the review that it will be approved with, so that the draft shows the
% same failures as the approved document.
base_documentCheckedReview(Document, ReviewTask) :-
    base_documentRelaxed(Document),
    field(Document, "workflowState", "Draft"),
    not base_documentCurrentReview(Document, _),
    base_documentLatestReview(Document, ReviewTask).

% The review date of a review that is closed as done.
base_documentReviewDate(Document, ReviewTask, LastReviewed) :-
    base_documentReview(Document, ReviewTask),
    field(ReviewTask, "workflowState", "Closed as done"),
    field(ReviewTask, "base/fieldTypes/lastReviewed", LastReviewed).

base_documentReviewed(Document) :-
    base_documentReviewDate(Document, _, _).

% The review has expired when all review dates are older than the review
% period. A document without a review date fails other checks instead.
base_documentReviewExpired(Document) :-
    base_documentReviewed(Document),
    field(Document, "base/fieldTypes/reviewPeriod", ReviewPeriod),
    @daysSince(LastReviewed) > ReviewPeriod :
    base_documentReviewDate(Document, _, LastReviewed).

% A draft has an expired review when all its checked reviews that have a
% review date are older than the review period. These are the reviews of the
% current approval, so an earlier review with a newer date does not count.
base_documentDraftReviewExpired(Document) :-
    base_documentCheckedReview(Document, ReviewTask),
    base_documentReviewDate(Document, ReviewTask, _),
    field(Document, "workflowState", "Draft"),
    field(Document, "base/fieldTypes/reviewPeriod", ReviewPeriod),
    @daysSince(LastReviewed) > ReviewPeriod :
    base_documentCheckedReview(Document, Other),
    base_documentReviewDate(Document, Other, LastReviewed).

% Approval

transitionDenied(Document, "Approve", "Add a review task before approving") :-
    base_document(Document),
    not base_documentHasReview(Document).

transitionDenied(Document, "Approve", "Complete the review task(s) before approving") :-
    base_documentPendingReview(Document, _).

transitionDenied(Document, "Approve", "Complete a new review after reopening the document") :-
    base_documentStrict(Document),
    base_documentHasReview(Document),
    not base_documentPendingReview(Document, _),
    not base_documentCurrentReview(Document, _).

% A document that has not changed since a current review was closed.
base_documentUnchangedSinceReview(Document) :-
    base_documentCurrentReview(Document, ReviewTask),
    base_documentClosedReview(Document, ReviewTask, Closed),
    field(Document, "lastUpdated", LastUpdated),
    Closed >= LastUpdated.

% A draft that was changed after its last current review. The approver decides
% whether the change needs a new review.
notification(Document, "Document control", "Changed after the review", "This document was changed after its last review. Check whether the change needs a new review before approving.") :-
    base_documentCurrentReview(Document, _),
    field(Document, "workflowState", "Draft"),
    field(Document, "lastUpdated", _),
    not base_documentUnchangedSinceReview(Document).

transitionDenied(Document, "Approve", "Fix policy failures before approving") :-
    base_document(Document),
    base_policyCheckFailure(Document, _, _, _).

transitionDenied(Document, "Approve", "Fix the policy failures of the review tasks before approving") :-
    base_documentStrict(Document),
    base_documentCheckedReview(Document, ReviewTask),
    base_policyCheckFailure(ReviewTask, _, _, _).

% Without a reviewer, the separation of duties cannot be checked.
base_documentReviewWithoutReviewer(Document, ReviewTask) :-
    base_documentCheckedReview(Document, ReviewTask),
    field(ReviewTask, "workflowState", "Closed as done"),
    not field(ReviewTask, "base/fieldTypes/owner", _).

transitionDenied(Document, "Approve", "Fill in the owner field of the review task before approving") :-
    base_documentReviewWithoutReviewer(Document, _).

transitionDenied(Document, "Approve", "Fill in the owner field before approving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/owner", _).

transitionDenied(Document, "Approve", "Fill in the approver field before approving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/approver", _).

transitionDenied(Document, "Approve", "Fill in the information classification field before approving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/informationClassification", _).

% Only for the card types that have a review period field. Without a review
% period, the expiry of the review cannot be checked.
transitionDenied(Document, "Approve", "Fill in the review period field before approving") :-
    base_document(Document),
    base_projectCardType(Document, CardType),
    customField(CardType, "base/fieldTypes/reviewPeriod"),
    not field(Document, "base/fieldTypes/reviewPeriod", _).

% Without this denial, the document can fail the policy check "Review has
% expired" as soon as it is approved. The draft counts only the reviews of
% the current approval. The approved document counts all reviews, because it
% does not know when it was last reopened.
transitionDenied(Document, "Approve", "The review has expired. Complete a new review before approving") :-
    base_documentDraftReviewExpired(Document).

onTransitionSetField(Document, "Approve", Document, "base/fieldTypes/approvalDate", @today) :-
    base_document(Document).

% Archive

% The rules do not check archived documents, so the data must be complete
% before archiving. A draft can be archived without approval.
transitionDenied(Document, "Archive", "Fill in the owner field before archiving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/owner", _).

transitionDenied(Document, "Archive", "Fill in the approver field before archiving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/approver", _).

transitionDenied(Document, "Archive", "Fill in the information classification field before archiving") :-
    base_document(Document),
    not field(Document, "base/fieldTypes/informationClassification", _).

transitionDenied(Document, "Archive", "Fill in the review period field before archiving") :-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    base_projectCardType(Document, CardType),
    customField(CardType, "base/fieldTypes/reviewPeriod"),
    not field(Document, "base/fieldTypes/reviewPeriod", _).

% Editing approved and archived documents

base_documentLocked(Document, "You cannot edit approved documents") :-
    base_documentStrict(Document),
    field(Document, "workflowState", "Approved").

base_documentLocked(Document, "You cannot edit archived documents") :-
    base_documentStrict(Document),
    field(Document, "workflowState", "Archived").

editingContentDenied(Document, Message) :-
    base_documentLocked(Document, Message).

editingFieldDenied(Document, "title", Message) :-
    base_documentLocked(Document, Message).

% Core sets the fields of a transition after the new state is saved, and skips
% locked fields. The fields that Approve sets stay unlocked.
editingFieldDenied(Document, Field, Message) :-
    base_documentLocked(Document, Message),
    base_projectCardType(Document, CardType),
    customField(CardType, Field),
    not onTransitionSetField(Document, "Approve", Document, Field, _).

% The approval date is a record of the approval, so it is locked for strict
% and relaxed documents in all states. "Approve" must still set it. Core sets
% the field after the document is approved, so the lock of the draft does not
% stop it. The lock of an approved document starts when the date is on the
% day of the last transition or later. During "Approve", the date is missing
% or from an earlier approval.
editingFieldDenied(Document, "base/fieldTypes/approvalDate", "You cannot edit the approval date") :-
    base_document(Document),
    field(Document, "workflowState", "Draft").

editingFieldDenied(Document, "base/fieldTypes/approvalDate", "You cannot edit the approval date") :-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    field(Document, "base/fieldTypes/approvalDate", ApprovalDate),
    field(Document, "lastTransitioned", LastTransitioned),
    @concatenate(ApprovalDate, "T23:59:59.999Z") >= LastTransitioned.

editingFieldDenied(Document, "base/fieldTypes/approvalDate", "You cannot edit the approval date") :-
    base_document(Document),
    field(Document, "workflowState", "Archived").

% Review tasks

transitionDenied(ReviewTask, "Start progress", "Fill in the owner field before starting progress" ):-
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    not field(ReviewTask, "base/fieldTypes/owner", _).

% The owner of a review task is the reviewer. The transitions that close a
% review task or record its result need the reviewer.
base_reviewTaskClosingTransition("Done").
base_reviewTaskClosingTransition("Mark as done").
base_reviewTaskClosingTransition("Changes implemented").
base_reviewTaskClosingTransition("Review as OK").

transitionDenied(ReviewTask, Transition, "Fill in the owner field before completing the task" ):-
    base_reviewTaskClosingTransition(Transition),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    not field(ReviewTask, "base/fieldTypes/owner", _).

transitionDenied(ReviewTask, "Require changes", "Fill in the owner field before requiring changes" ):-
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    not field(ReviewTask, "base/fieldTypes/owner", _).

% Policy checks on the document

policyCheckFailure(Document, "Document control", "Owner is a required field", "Fill in the owner field.", "base/fieldTypes/owner"):-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    not field(Document, "base/fieldTypes/owner", _).

policyCheckFailure(Document, "Document control", "Approver is a required field", "Fill in the approver field.", "base/fieldTypes/approver"):-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    not field(Document, "base/fieldTypes/approver", _).

% A draft can be archived without approval, so only approved documents need
% an approval date.
policyCheckFailure(Document, "Document control", "Approval date is a required field", "Fill in the approval date field.", "base/fieldTypes/approvalDate"):-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    not field(Document, "base/fieldTypes/approvalDate", _).

% Only for the card types that have a review period field.
policyCheckFailure(Document, "Document control", "Review period is a required field", "Fill in the review period field.", "base/fieldTypes/reviewPeriod"):-
    base_document(Document),
    base_projectCardType(Document, CardType),
    customField(CardType, "base/fieldTypes/reviewPeriod"),
    field(Document, "workflowState", "Approved"),
    not field(Document, "base/fieldTypes/reviewPeriod", _).

policyCheckFailure(Document, "Document control", "Review task missing", "Add a review task and complete it.") :-
    base_document(Document),
    field(Document, "workflowState", "Approved"),
    not base_documentHasReview(Document).

policyCheckFailure(Document, "Document control", "Review task not completed", "Complete the review tasks, or close the review tasks that are not needed as not applicable." ):-
    base_documentPendingReview(Document, _),
    field(Document, "workflowState", "Approved").

policyCheckFailure(Document, "Document control", "Failing policy checks in a review task", "Fix the policy failures of the review tasks.") :-
    base_documentStrict(Document),
    base_documentCheckedReview(Document, ReviewTask),
    field(Document, "workflowState", "Approved"),
    base_policyCheckFailure(ReviewTask, _, _, _).

policyCheckFailure(Document, "Document control", "Review has expired", "Complete a new review of this document.") :-
    base_documentReviewExpired(Document),
    field(Document, "workflowState", "Approved").

% A relaxed approved document that was changed on a later day than its
% approval. The approval itself changes the document, so a change on the day
% of the approval does not show.
notification(Document, "Document control", "Changed after approval", "This document was changed after it was approved. Reopen it and have it reviewed again.") :-
    base_documentRelaxed(Document),
    field(Document, "workflowState", "Approved"),
    field(Document, "base/fieldTypes/approvalDate", ApprovalDate),
    field(Document, "lastUpdated", LastUpdated),
    LastUpdated > @concatenate(ApprovalDate, "T23:59:59.999Z").

% A checked review that is closed as done and has no review date. Without the
% date, "Review has expired" cannot be checked. A relaxed document also fails
% on it, because the relaxed rules do not include the failures of its review
% tasks.
base_documentReviewWithoutDate(Document, ReviewTask) :-
    base_documentCheckedReview(Document, ReviewTask),
    field(ReviewTask, "workflowState", "Closed as done"),
    not field(ReviewTask, "base/fieldTypes/lastReviewed", _).

transitionDenied(Document, "Approve", "Fill in the review date of the review task before approving") :-
    base_documentRelaxed(Document),
    base_documentReviewWithoutDate(Document, _).

policyCheckFailure(Document, "Document control", "Review date missing", "The last review of this document has no review date. Fill in the last reviewed field of the review task.") :-
    base_documentRelaxed(Document),
    field(Document, "workflowState", "Approved"),
    base_documentReviewWithoutDate(Document, _).

% Policy checks on the review tasks that the rules check

policyCheckFailure(ReviewTask, "Document control", "Last reviewed is a required field", "Fill in the last reviewed field.", "base/fieldTypes/lastReviewed") :-
    base_documentReviewWithoutDate(_, ReviewTask).

policyCheckFailure(ReviewTask, "Document control", "Reviewer is a required field", "Fill in the owner field. The owner of a review task is the reviewer.", "base/fieldTypes/owner") :-
    base_documentReviewWithoutReviewer(_, ReviewTask).

% Separation of duties. The check fails on the document and on the review task.

policyCheckFailure(Document, "Document control", "Reviewer cannot be the same as document owner", "The owner of a review task is also the owner of this document. Change the owner of the review task.") :-
    base_documentCheckedReview(Document, ReviewTask),
    field(Document, "base/fieldTypes/owner", Owner),
    field(ReviewTask, "base/fieldTypes/owner", Owner).

policyCheckFailure(ReviewTask, "Document control", "Reviewer cannot be the same as document owner", "The owner of this review task is also the owner of the document. Change the owner of this review task.") :-
    base_documentCheckedReview(Document, ReviewTask),
    field(Document, "base/fieldTypes/owner", Owner),
    field(ReviewTask, "base/fieldTypes/owner", Owner).

policyCheckFailure(Document, "Document control", "Reviewer cannot be the same as document approver", "The owner of a review task is also the approver of this document. Change the owner of the review task or the approver of this document.") :-
    base_documentCheckedReview(Document, ReviewTask),
    field(Document, "base/fieldTypes/approver", Approver),
    field(ReviewTask, "base/fieldTypes/owner", Approver).

policyCheckFailure(ReviewTask, "Document control", "Reviewer cannot be the same as document approver", "The owner of this review task is also the approver of the document. Change the owner of this review task or the approver of the document.") :-
    base_documentCheckedReview(Document, ReviewTask),
    field(Document, "base/fieldTypes/approver", Approver),
    field(ReviewTask, "base/fieldTypes/owner", Approver).
