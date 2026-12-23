% The assessment of a document
%
% ismsa_assessedDocumentType(CardType): the cards of this type are documents, and the rules below
% assess them. The Statement of Applicability has a card type of its own. It has an assessment, so
% that it can be the planned evidence of an activity (E20-D30). The other rules of ismsa that read
% documents use ismsa_assessedDocument too: the documents of the programme and their summary, the
% evidence that moves, the archived records, and the conflicts of duties.

ismsa_assessedDocumentType("base/cardTypes/controlledDocument").
ismsa_assessedDocumentType("ismsa/cardTypes/statementOfApplicability").

ismsa_assessedDocument(Document) :-
    ismsa_assessedDocumentType(CardType),
    base_projectCardType(Document, CardType).

% Helper: true when a document has an open review task with policy check failures
ismsa_reviewTaskPolicyFailure(Document) :-
    parent(ReviewTask, Document),
    ismsa_assessedDocument(Document),
    base_projectCardType(ReviewTask, "base/cardTypes/reviewTask"),
    base_policyCheckFailure(ReviewTask, _, _, _).

% Assessment: "open" when the document is in initial state or not yet approved without policy failures

field(Document, "base/fieldTypes/assessment", "open") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowStateCategory", "initial").

field(Document, "base/fieldTypes/assessmentExplanation", "The document has not yet been submitted for approval") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowStateCategory", "initial").

field(Document, "base/fieldTypes/assessment", "open") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Approved"),
    not field(Document, "workflowState", "Archived"),
    not base_policyCheckFailure(Document, _, _, _),
    not ismsa_reviewTaskPolicyFailure(Document).

field(Document, "base/fieldTypes/assessmentExplanation", "The document is being prepared or reviewed") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Approved"),
    not field(Document, "workflowState", "Archived"),
    not base_policyCheckFailure(Document, _, _, _),
    not ismsa_reviewTaskPolicyFailure(Document).

% Assessment: "notOk" when the document has policy check failures

field(Document, "base/fieldTypes/assessment", "notOk") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Archived"),
    base_policyCheckFailure(Document, _, _, _).

field(Document, "base/fieldTypes/assessmentExplanation", "The document has policy check failures") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Archived"),
    base_policyCheckFailure(Document, _, _, _).

field(Document, "base/fieldTypes/assessment", "notOk") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Approved"),
    not field(Document, "workflowState", "Archived"),
    not base_policyCheckFailure(Document, _, _, _),
    ismsa_reviewTaskPolicyFailure(Document).

field(Document, "base/fieldTypes/assessmentExplanation", "One or more review tasks have policy check failures") :-
    ismsa_assessedDocument(Document),
    not field(Document, "workflowStateCategory", "initial"),
    not field(Document, "workflowState", "Approved"),
    not field(Document, "workflowState", "Archived"),
    not base_policyCheckFailure(Document, _, _, _),
    ismsa_reviewTaskPolicyFailure(Document).

% Assessment: "ok" when the document is approved and has no policy check failures

field(Document, "base/fieldTypes/assessment", "ok") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Approved"),
    not base_policyCheckFailure(Document, _, _, _).

field(Document, "base/fieldTypes/assessmentExplanation", "The document is approved and has no policy check failures") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Approved"),
    not base_policyCheckFailure(Document, _, _, _).

% Assessment: "notApplicable" when the document has been archived
%
% Without this rule an archived document has no assessment at all. The rules that
% assess requirements count a closed card without an assessment as complete, so an
% archived document would verify a requirement on its own.
%
% An archived document is "notApplicable" also when it fails policy checks. It is no
% longer in use, so it must not make an internal control or a requirement "notOk". The
% failures still show on the document. The "notOk" rules above leave archived documents
% out, so that each document gets exactly one assessment.

field(Document, "base/fieldTypes/assessment", "notApplicable") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Archived").

field(Document, "base/fieldTypes/assessmentExplanation", "The document has been archived") :-
    ismsa_assessedDocument(Document),
    field(Document, "workflowState", "Archived").
