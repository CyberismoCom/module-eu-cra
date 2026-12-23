%
% Structure of a governance programme with area cards
%
% In a programme with area cards (ismsa_homeHasTopAreaCards in ismsa/calculations/homeSteps), the
% cards follow the areas of work, as the cards of secdeva follow the phases (E20-D12):
%
% - each activity of a step is in the list "Activities" of its area card
% - the planned documents are under the list "Documents" (E20-D41). Other planned evidence of an
%   activity is under its area card (ismsa_evidenceTarget in ismsa/calculations/centralControls)
% - each list is under the area card that owns it, except Tasks and Documents
% - the list "Documents" shows the current documents of the whole programme, wherever they are, and
%   each area card shows the current documents of its area (ismsa_documentAreaCard).
%
% The tree hides the lists "Activities" (ismsa/calculations/activityStatus). An activity that is
% in no step, for example an activity of another module, stays in the list "Activities" of
% Foundation, and the area card shows it.
%
% A programme of a development version before 1.17.0 has area pages under the list
% "Activities", and the activities are under the pages. An older programme has neither. Both keep
% their structure until the button of the dashboard adds the area cards
% (ismsa/reports/homeContent). The button also moves the cards.
%

%
% Cards to move
%
% ismsa_activityToMove(Home, Activity, Parent): the activity of a step is not under Parent, the list
% "Activities" of its area card or its area page (ismsa_activityParent in
% ismsa/calculations/homeSteps). The button of the dashboard, the button that finishes the set-up,
% and the buttons of the libraries (ismsa/reports/homeContent) move it there. A library creates its activities in the list "Activities", because one library can
% have activities of more than one area.
%

ismsa_activityToMove(Home, Activity, Parent) :-
    ismsa_newHome(Home),
    ismsa_activityParent(Home, Activity, Parent),
    not parent(Activity, Parent).

% ismsa_movableEvidence(Evidence): only reviews and documents (ismsa_assessedDocument in
% ismsa/calculations/documentAssessment) move. Other planned evidence, for example a list that
% another module plans as evidence, stays where it is.

ismsa_movableEvidence(Evidence) :-
    base_projectCardType(Evidence, "base/cardTypes/review").

ismsa_movableEvidence(Evidence) :-
    ismsa_assessedDocument(Evidence).

% ismsa_evidenceToMove(Home, Evidence, Target): the planned evidence Evidence is not under its
% target. Only the evidence that the identifiers link to an activity moves (ismsa_centralEvidence).
% Other documents stay where they are. Earlier evidence, for example an old review, moves too, so
% that all the records of an activity are together. The evidence moves only in a home with area
% cards or area pages (levels 0 and 1 of ismsa_evidenceTarget). In a home with area cards, the
% target is the list "Documents" or the area card of its activity. In a home with area pages, it is
% the activity.

ismsa_evidenceToMove(Home, Evidence, Target) :-
    ismsa_newHome(Home),
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier),
    ismsa_movableEvidence(Evidence),
    ismsa_closestHome(Evidence, Home),
    ismsa_evidenceTargetInStructure(Control, EvidenceIdentifier, Target),
    not parent(Evidence, Target).

%
% Lists under their area cards
%
% ismsa_listArea(Identifier, Area): the list with the identifier belongs under the area card of the
% area (E20-D13, E20-D19): Security roles and Compliance requirements under Foundation, Assets
% under Assets, Risks and Own controls under Risks, Incidents under Operations, and Security targets, Security
% reviews, and Improvements under Evaluation and improvement (E20-D20, E20-D62). Tasks and Documents stay at the top,
% because they cross the areas. Another module uses the same fact for its own lists.
%

ismsa_listArea("ismsa_register_security-roles", "foundation").
ismsa_listArea("ismsa_register_compliance", "foundation").
ismsa_listArea("ismsa_register_assets", "assets").
ismsa_listArea("ismsa_register_risks", "risks").
ismsa_listArea("ismsa_register_own-controls", "risks").
ismsa_listArea("ismsa_register_incidents", "operations").
ismsa_listArea("ismsa_register_security-targets", "evaluation").
ismsa_listArea("ismsa_register_security-reviews", "evaluation").
ismsa_listArea("ismsa_register_improvements", "evaluation").

% ismsa_listToMove(Home, List, Card): in a home with area cards, the list is not under the area
% card Card that owns it. The button of a library creates its lists on the home card, and the same
% button then moves them. The rules that order the cards of the home leave these lists out
% (ismsa/calculations/homeRegisterOrder).

ismsa_listToMove(Home, List, Card) :-
    ismsa_newHome(Home),
    ismsa_homeHasTopAreaCards(Home),
    ismsa_listArea(Identifier, Area),
    field(List, "base/fieldTypes/identifier", Identifier),
    ismsa_closestHome(List, Home),
    ismsa_homeAreaCard(Home, Area, Card),
    not parent(List, Card).

% ismsa_roleToMove(Home, Role, List): the security role is not in the list "Security roles" of the
% home (E20-D62). Before the list, the role cards were under the review of the role assignments. In a
% programme without the review, an activity created its role under Foundation, in Documents, or on
% the start page. A role in another place stays there, for example a role of a security project. The roles under a review that a later review replaces are
% a part of that record, so they stay too.
%
% A role to move is also an atom of ismsa_listToMove, so that every button that moves the lists also
% moves the roles.

ismsa_roleToMove(Home, Role, List) :-
    ismsa_homeRoleList(Home, List),
    ismsa_newHome(Home),
    ismsa_roleHolder(Home, Holder),
    parent(Role, Holder),
    base_projectCardType(Role, "ismsa/cardTypes/securityRole").

ismsa_roleHolder(Home, Home) :-
    ismsa_newHome(Home).

ismsa_roleHolder(Home, Card) :-
    ismsa_homeAreaCard(Home, "foundation", Card).

ismsa_roleHolder(Home, Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_processes"),
    ismsa_closestHome(Register, Home).

ismsa_roleHolder(Home, Review) :-
    field(Review, "base/fieldTypes/identifier", "ismsa_review_central-role-assignments"),
    ismsa_closestHome(Review, Home),
    not ismsa_supersededReview(_, Review).

ismsa_listToMove(Home, Role, List) :-
    ismsa_roleToMove(Home, Role, List).

% ismsa_centralListToMove(Home, List, Card): the old list "Activities" of the home belongs under
% the area card Foundation, when that card has no list of its own.

ismsa_centralListToMove(Home, List, Card) :-
    ismsa_newHome(Home),
    ismsa_homeAreaActivityList(Home, "foundation", List),
    ismsa_homeAreaCard(Home, "foundation", Card),
    not parent(List, Card).

%
% The list "Documents"
%
% ismsa_homeDocumentList(Home, Register): the list "Documents" of a programme with area cards or
% area pages. It shows the current documents of the programme (ismsa_homeCurrentDocument), and its
% progress counts them, wherever they are in the programme. A document that the tree hides for
% another reason, for example in an unused library, is not counted. The progress is the share of
% the approved documents. The rules of ismsa/calculations/processProgress do not cover this list.
%

ismsa_homeDocumentList(Home, Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_processes"),
    ismsa_closestHome(Register, Home),
    ismsa_newHome(Home),
    ismsa_homeHasAreaCards(Home).

ismsa_homeCurrentDocument(Home, Document) :-
    ismsa_homeDocumentList(Home, _),
    ismsa_assessedDocument(Document),
    ismsa_closestHome(Document, Home),
    ismsa_countedCard(Document),
    not field(Document, "workflowState", "Archived").

% ismsa_documentAreaCard(Home, Document, Card): the current document belongs to the area card Card.
% A planned document is under the list "Documents", and the activity that it is evidence of gives
% its area (ismsa_activityAreaCard in ismsa/calculations/homeSteps). A document of two activities
% can belong to two areas. A document under an area card, for example from a development version
% before 1.17.0, belongs to that area. A document that is not evidence, under the list "Documents",
% belongs to no area.

ismsa_documentAreaCard(Home, Document, Card) :-
    ismsa_homeCurrentDocument(Home, Document),
    ismsa_homeAreaCard(Home, _, Card),
    ancestor(Document, Card).

ismsa_documentAreaCard(Home, Document, Card) :-
    ismsa_homeCurrentDocument(Home, Document),
    link(Document, Activity, "ismsa/linkTypes/evidences"),
    ismsa_closestHome(Activity, Home),
    ismsa_activityAreaCard(Activity, Card).

field(Register, "base/fieldTypes/progress", 100 * Ok / Total) :-
    ismsa_homeDocumentList(Home, Register),
    Total = #count { Document : ismsa_homeCurrentDocument(Home, Document) },
    Total > 0,
    Ok = #count {
        Document :
            ismsa_homeCurrentDocument(Home, Document),
            field(Document, "workflowState", "Approved")
    }.

%
% The list "Security reviews"
%
% The information security management library adds the list. The tree hides it while it holds
% only lists, for example while it is empty, or after the button of the dashboard has moved the
% reviews to their area cards.
%

ismsa_homeSecurityReviewsInUse(Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_security-reviews"),
    ancestor(Card, Register),
    not base_projectCardType(Card, "ismsa/cardTypes/register").

hiddenInTreeView(Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_security-reviews"),
    ismsa_closestHome(Register, Home),
    ismsa_newHome(Home),
    ismsa_homeHasAreaCards(Home),
    not ismsa_homeSecurityReviewsInUse(Register).
