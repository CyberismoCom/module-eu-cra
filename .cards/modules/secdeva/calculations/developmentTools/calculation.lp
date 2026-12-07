%* Development tools

The document about the development tools (secdeva/templates/developmentTools,
card type base/cardTypes/controlledDocument, identifier
secdeva_document_development-tools) has one card for each tool
(secdeva/cardTypes/developmentTool) as its children. The document shows the
tools with the report secdeva/reports/developmentTools, where the user can
edit all the fields. The document is the evidence of the internal control
"Manage development tools" (secdeva_control_manage-development-tools).

The control is optional. It comes from the template
secdeva/templates/secureDevelopmentTools, which is a part of the secure
development library. A project without the control documents its tools in the
reviews, for example in the review of static code analysis.

Shared predicates:

secdeva_developmentToolsControl(Project, Control)
    Control is the control "Manage development tools" of Project. Reports use
    it to adjust their advice.

secdeva_developmentToolsManaged(Project)
    Project has the control, and the control is not in the workflow state
    "Out of scope". The rule reads the workflow state and not the assessment,
    because a user can override the assessment.

This calculation:
- hides the tool cards in the navigation tree, because the document shows them,
- requires the details of each tool that is not archived, unless the
  document is archived,
- shows the policy check failures of the tools on the document,
- denies "Approve" until the document has a tool and the tools are complete,
- shows a policy check failure if an approved document is not complete,
- tells the approver when a tool of a draft changed after the last review,
- locks the tools of a document that base locks (an approved or archived
  document with strict document control). The user reopens the document to
  change its tools. The rules cannot deny a new tool card. A new tool has no
  details, so an approved document then shows that it is not complete.
*%

secdeva_developmentToolsControl(Project, Control) :-
    field(Control, "base/fieldTypes/identifier", "secdeva_control_manage-development-tools"),
    projectCard(Control),
    secdeva_closestProject(Control, Project).

secdeva_developmentToolsManaged(Project) :-
    secdeva_developmentToolsControl(Project, Control),
    not field(Control, "workflowState", "Out of scope").

% The document and its tools. Archived tools are left out. All the tools of an
% archived document are left out too, because a user can archive a draft that
% is not complete. The report still shows them.

secdeva_developmentToolsDocument(Document) :-
    field(Document, "base/fieldTypes/identifier", "secdeva_document_development-tools"),
    base_projectCardType(Document, "base/cardTypes/controlledDocument").

secdeva_developmentTool(Tool, Document) :-
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool"),
    not field(Tool, "workflowState", "Archived"),
    parent(Tool, Document),
    not field(Document, "workflowState", "Archived").

hiddenInTreeView(Tool) :-
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool").

% Required details of a tool

secdeva_developmentToolRequiredField("secdeva/fieldTypes/developmentToolPurpose", "Purpose").
secdeva_developmentToolRequiredField("secdeva/fieldTypes/developmentToolVersion", "Approved version").
secdeva_developmentToolRequiredField("secdeva/fieldTypes/developmentToolVersionControl", "Control of the version in use").
secdeva_developmentToolRequiredField("secdeva/fieldTypes/developmentToolValidation", "Validation of new versions").

policyCheckFailure(
    Tool,
    "Development tools",
    @concatenate(Name, " is a required field"),
    @concatenate("A development tool needs its details. Fill in the field ", Name, "."),
    Field
    ) :-
        secdeva_developmentTool(Tool, _),
        secdeva_developmentToolRequiredField(Field, Name),
        not field(Tool, Field, _).

secdeva_developmentToolDetailsMissing(Tool) :-
    secdeva_developmentTool(Tool, _),
    secdeva_developmentToolRequiredField(Field, _),
    not field(Tool, Field, _).

secdeva_developmentToolCount(Document, Count) :-
    secdeva_developmentToolsDocument(Document),
    Count = #count { Tool : secdeva_developmentTool(Tool, Document) }.

secdeva_developmentToolDetailsMissingCount(Document, Count) :-
    secdeva_developmentToolsDocument(Document),
    Count = #count {
        Tool : secdeva_developmentTool(Tool, Document),
               secdeva_developmentToolDetailsMissing(Tool)
    }.

secdeva_developmentToolsComplete(Document) :-
    secdeva_developmentToolsDocument(Document),
    secdeva_developmentToolCount(Document, Count),
    Count > 0,
    secdeva_developmentToolDetailsMissingCount(Document, 0).

% Approve waits for a complete document.

transitionDenied(
    Document,
    "Approve",
    "Add at least one development tool before approving."
    ) :-
        secdeva_developmentToolCount(Document, 0).

transitionDenied(
    Document,
    "Approve",
    @concatenate(
        "Complete the development tools before approving: ",
        Missing, " tool(s) with missing details.")
    ) :-
        secdeva_developmentToolDetailsMissingCount(Document, Missing),
        Missing > 0.

% The tools are hidden, so the document shows their policy check failures.
% The message names the tool.

policyCheckFailure(
    Document,
    "Development tools",
    Title,
    @concatenate("Tool \"", ToolTitle, "\": ", Message)
    ) :-
        secdeva_developmentToolsDocument(Document),
        secdeva_developmentTool(Tool, Document),
        base_policyCheckFailure(Tool, _, Title, Message),
        field(Tool, "title", ToolTitle).

policyCheckFailure(
    Document,
    "Development tools",
    "Incomplete development tools in an approved document",
    "The document has no tools, or some tools have missing details. Complete the tools, or reopen the document."
    ) :-
        secdeva_developmentToolsDocument(Document),
        field(Document, "workflowState", "Approved"),
        not secdeva_developmentToolsComplete(Document).

% Base tells the approver when a draft changed after its last review. That
% rule reads lastUpdated of the document card only. A new tool, an edit of a
% tool, and a transition of a tool change lastUpdated of the tool card, so this
% rule reads the tools. Archived tools count, because "Archive" is a change.
% The rules cannot see a removed tool.

secdeva_developmentToolChangedAfterReview(Document, ReviewTask) :-
    secdeva_developmentToolsDocument(Document),
    base_documentCurrentReview(Document, ReviewTask),
    base_documentClosedReview(Document, ReviewTask, Closed),
    parent(Tool, Document),
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool"),
    field(Tool, "lastUpdated", LastUpdated),
    LastUpdated > Closed.

% Like the rule of base, one current review that is later than all changes is
% enough.
secdeva_developmentToolsUnchangedSinceReview(Document) :-
    secdeva_developmentToolsDocument(Document),
    base_documentCurrentReview(Document, ReviewTask),
    not secdeva_developmentToolChangedAfterReview(Document, ReviewTask).

notification(
    Document,
    "Development tools",
    "Tools changed after the review",
    "A development tool was added or changed after the last review of this document. Check whether the change needs a new review before approving."
    ) :-
        secdeva_developmentToolsDocument(Document),
        field(Document, "workflowState", "Draft"),
        base_documentCurrentReview(Document, _),
        not secdeva_developmentToolsUnchangedSinceReview(Document).

% The lock of base (base_documentLocked) covers only the document card. The
% tools are a part of the document, so they have the same lock: the content,
% the title, the fields, the transitions, and the removal of the card.

secdeva_developmentToolLocked(Tool, "You cannot edit the tools of an approved document. Reopen the document first.") :-
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool"),
    parent(Tool, Document),
    secdeva_developmentToolsDocument(Document),
    base_documentLocked(Document, _),
    field(Document, "workflowState", "Approved").

secdeva_developmentToolLocked(Tool, "You cannot edit the tools of an archived document. Reopen the document first.") :-
    base_projectCardType(Tool, "secdeva/cardTypes/developmentTool"),
    parent(Tool, Document),
    secdeva_developmentToolsDocument(Document),
    base_documentLocked(Document, _),
    field(Document, "workflowState", "Archived").

editingContentDenied(Tool, Message) :-
    secdeva_developmentToolLocked(Tool, Message).

editingFieldDenied(Tool, "title", Message) :-
    secdeva_developmentToolLocked(Tool, Message).

editingFieldDenied(Tool, Field, Message) :-
    secdeva_developmentToolLocked(Tool, Message),
    customField("secdeva/cardTypes/developmentTool", Field).

transitionDenied(Tool, ("Archive"; "Restore"), Message) :-
    secdeva_developmentToolLocked(Tool, Message).

deletingCardDenied(Tool, Message) :-
    secdeva_developmentToolLocked(Tool, Message).
