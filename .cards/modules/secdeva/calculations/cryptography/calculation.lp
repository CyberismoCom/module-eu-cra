%* Cryptography use cases

The document about the use of cryptography (secdeva/templates/useOfCryptography,
card type base/cardTypes/controlledDocument) has one or more use cases
(secdeva/cardTypes/cryptographyUseCase) as its children. A use case is a
checklist item of the document: it has the Result and Comment fields of base
checklist items, and fields for the details of the use case. The document shows
the use cases with the report secdeva/reports/cryptographyUseCases, where the
user can edit all the fields.

base_checklistItem is defined in base/calculations/checklist for the card type
base/cardTypes/checklistItem. The rule below adds the use cases, so that the
checklist predicates of base apply to them. If base gets a way to register
other card types as checklist items, use it here.

The use cases of an archived document are not checklist items, so they are
not checked. A user can archive a draft that is not complete. The report
still shows the use cases.

The review rules of base apply only to reviews. For the document, this
calculation:
- denies "Approve" until each use case has a result, the required comments,
  and its details,
- shows the policy check failures of the use cases on the document, because
  the use cases are hidden in the navigation tree,
- shows a policy check failure if an approved document has use cases that are
  not complete,
- tells the approver when a use case of a draft changed after the last
  review,
- locks the use cases of a document that base locks (an approved or archived
  document with strict document control). The user reopens the document to
  change its use cases. The rules cannot deny a new use case. A new use case
  is open, so an approved document then shows that it is not complete.
*%

base_checklistItem(Item, Checklist) :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    not field(Item, "workflowState", "Archived"),
    parent(Item, Checklist),
    not field(Checklist, "workflowState", "Archived").

% The document shows the use cases, so they are hidden in the navigation tree,
% like the other checklist items.
hiddenInTreeView(Item) :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase").

% A use case that has the result OK or Deviation needs its details. A use case
% that is Not applicable or Open does not. A use case that is not a checklist
% item does not either: it is archived, or its document is archived.

secdeva_cryptographyRequiredField("secdeva/fieldTypes/cryptographyUseCase", "Use case").
secdeva_cryptographyRequiredField("secdeva/fieldTypes/cryptographyUsagePeriod", "Expected usage period").
secdeva_cryptographyRequiredField("secdeva/fieldTypes/cryptographyAlgorithms", "Algorithms").
secdeva_cryptographyRequiredField("secdeva/fieldTypes/cryptographyKeyLength", "Key length").
secdeva_cryptographyRequiredField("secdeva/fieldTypes/cryptographyKeyManagement", "Key management").

secdeva_cryptographyDetailsRequired(Item) :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    base_checklistItem(Item, _),
    field(Item, "base/fieldTypes/checklistResult", "ok").

secdeva_cryptographyDetailsRequired(Item) :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    base_checklistItem(Item, _),
    field(Item, "base/fieldTypes/checklistResult", "deviation").

policyCheckFailure(
    Item,
    "Cryptography",
    @concatenate(Name, " is a required field"),
    @concatenate("A use case with the result OK or Deviation needs its details. Fill in the field ", Name, "."),
    Field
    ) :-
        secdeva_cryptographyDetailsRequired(Item),
        secdeva_cryptographyRequiredField(Field, Name),
        not field(Item, Field, _).

secdeva_cryptographyDetailsMissing(Item) :-
    secdeva_cryptographyDetailsRequired(Item),
    secdeva_cryptographyRequiredField(Field, _),
    not field(Item, Field, _).

% A document with use cases. Reviews are left out: base already has rules for
% reviews with checklist items.

secdeva_cryptographyDocument(Document) :-
    base_checklistItem(Item, Document),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    not base_checklistReview(Document).

secdeva_cryptographyDetailsMissingCount(Document, Count) :-
    secdeva_cryptographyDocument(Document),
    Count = #count {
        Item : base_checklistItem(Item, Document),
               secdeva_cryptographyDetailsMissing(Item)
    }.

secdeva_cryptographyUseCasesComplete(Document) :-
    secdeva_cryptographyDocument(Document),
    base_checklistComplete(Document),
    secdeva_cryptographyDetailsMissingCount(Document, 0).

% Approve waits for complete use cases. Deviations do not block approval: the
% approver accepts them.

transitionDenied(
    Document,
    "Approve",
    @concatenate(
        "Complete the use cases before approving: ",
        Open, " open, ", Missing, " comment(s) missing, ",
        Details, " use case(s) with missing details.")
    ) :-
        secdeva_cryptographyDocument(Document),
        not secdeva_cryptographyUseCasesComplete(Document),
        base_checklistItemCount(Document, "open", Open),
        % An answered item that is not complete has no comment.
        Missing = #count {
            Item : base_checklistItem(Item, Document),
                   not base_checklistItemResult(Item, "open"),
                   not base_checklistItemComplete(Item)
        },
        secdeva_cryptographyDetailsMissingCount(Document, Details).

% The use cases are hidden, so the document shows their policy check failures.
% The message names the use case.

policyCheckFailure(
    Document,
    "Cryptography",
    Title,
    @concatenate("Use case \"", ItemTitle, "\": ", Message)
    ) :-
        secdeva_cryptographyDocument(Document),
        base_checklistItem(Item, Document),
        base_policyCheckFailure(Item, _, Title, Message),
        field(Item, "title", ItemTitle).

policyCheckFailure(
    Document,
    "Cryptography",
    "Incomplete use cases in an approved document",
    "Some use cases have no result, a Deviation or Not applicable result without a comment, or missing details. Complete the use cases, or reopen the document."
    ) :-
        secdeva_cryptographyDocument(Document),
        field(Document, "workflowState", "Approved"),
        not secdeva_cryptographyUseCasesComplete(Document).

% Base tells the approver when a draft changed after its last review. That
% rule reads lastUpdated of the document card only. A new use case, an edit of
% a use case, and a transition of a use case change lastUpdated of the use
% case card, so this rule reads the use cases. Archived use cases count,
% because "Archive" is a change. The rules cannot see a removed use case.

secdeva_cryptographyUseCaseChangedAfterReview(Document, ReviewTask) :-
    base_documentCurrentReview(Document, ReviewTask),
    base_documentClosedReview(Document, ReviewTask, Closed),
    parent(Item, Document),
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    field(Item, "lastUpdated", LastUpdated),
    LastUpdated > Closed.

% Like the rule of base, one current review that is later than all changes is
% enough.
secdeva_cryptographyUseCasesUnchangedSinceReview(Document) :-
    base_documentCurrentReview(Document, ReviewTask),
    not secdeva_cryptographyUseCaseChangedAfterReview(Document, ReviewTask).

notification(
    Document,
    "Cryptography",
    "Use cases changed after the review",
    "A use case was added or changed after the last review of this document. Check whether the change needs a new review before approving."
    ) :-
        base_documentCurrentReview(Document, _),
        field(Document, "workflowState", "Draft"),
        not secdeva_cryptographyUseCasesUnchangedSinceReview(Document).

% The lock of base (base_documentLocked) covers only the document card. The
% use cases are a part of the document, so they have the same lock: the
% content, the title, the fields, the transitions, and the removal of the card.

secdeva_cryptographyUseCaseLocked(Item, "You cannot edit the use cases of an approved document. Reopen the document first.") :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    parent(Item, Document),
    base_documentLocked(Document, _),
    field(Document, "workflowState", "Approved").

secdeva_cryptographyUseCaseLocked(Item, "You cannot edit the use cases of an archived document. Reopen the document first.") :-
    base_projectCardType(Item, "secdeva/cardTypes/cryptographyUseCase"),
    parent(Item, Document),
    base_documentLocked(Document, _),
    field(Document, "workflowState", "Archived").

editingContentDenied(Item, Message) :-
    secdeva_cryptographyUseCaseLocked(Item, Message).

editingFieldDenied(Item, "title", Message) :-
    secdeva_cryptographyUseCaseLocked(Item, Message).

editingFieldDenied(Item, Field, Message) :-
    secdeva_cryptographyUseCaseLocked(Item, Message),
    customField("secdeva/cardTypes/cryptographyUseCase", Field).

transitionDenied(Item, ("Archive"; "Restore"), Message) :-
    secdeva_cryptographyUseCaseLocked(Item, Message).

deletingCardDenied(Item, Message) :-
    secdeva_cryptographyUseCaseLocked(Item, Message).
