%
% Central controls of the ISMS home
%
% The central controls are internal controls (ismsa/cardTypes/internalControl) that a
% central team does once for the whole organisation. They live in the central control
% register of an ISMS home (ismsa/templates/moduleHome2). Their evidence is found by
% identifier in the same home, so that the evidence links work in every copy of the home.
%

%
% Planned evidence
%
% ismsa_centralEvidence(ControlIdentifier, EvidenceIdentifier, EvidenceTitle) declares that
% a card with EvidenceIdentifier is planned evidence of the control with ControlIdentifier.
% Other modules can add facts for their own central controls.
%

ismsa_centralEvidence(
    "ismsa_control_receive-security-issue-notifications",
    "ismsa_document_cvd-policy",
    "Coordinated vulnerability disclosure policy"
).

ismsa_centralEvidence(
    "ismsa_control_notify-about-vulnerabilities-and-incidents",
    "ismsa_document_cvd-policy",
    "Coordinated vulnerability disclosure policy"
).

ismsa_centralEvidence(
    "ismsa_control_notify-about-vulnerabilities-and-incidents",
    "ismsa_document_incident-management-process",
    "Incident management process"
).

ismsa_centralEvidence(
    "ismsa_control_contact-with-authorities",
    "ismsa_document_authority-contacts",
    "Authority contacts"
).

ismsa_centralEvidence(
    "ismsa_control_follow-changes-in-regulation",
    "ismsa_review_regulation-changes",
    "Review of changes in regulation"
).

ismsa_centralEvidence(
    "ismsa_control_protect-records",
    "ismsa_document_records-retention-plan",
    "Records retention plan"
).

ismsa_centralEvidence(
    "ismsa_control_assign-central-security-roles",
    "ismsa_review_central-role-assignments",
    "Review of the security roles"
).

% ismsa_libraryEvidence(EvidenceIdentifier, Library): the evidence is planned only in a programme
% that requires the library (ismsa_libraryRequired in ismsa/calculations/libraryChoice). Another
% module adds the fact for evidence that only its library needs. For example, ismsb plans the
% Statement of Applicability for "Manage information security risks" only in a programme that
% aims for ISO/IEC 27001 certification. A programme that answers "no", or does not answer, does
% not plan it.
%
% ismsa_evidenceReplacedBy(EvidenceIdentifier, Library): the evidence is not planned in a programme
% that requires the library, because the library plans other evidence in its place. For example,
% ismsb plans its management review for "Plan and review the ISMS" in a programme that aims for
% ISO/IEC 27001 certification, and the annual security review of ismsa is then not planned.
%
% ismsa_plannedEvidence(Control, EvidenceIdentifier): the activity Control plans the evidence. An
% activity outside a programme plans all its evidence. ismsa_plannedEvidenceInHome(Control,
% EvidenceIdentifier, Home) is the same for an activity of a programme. All the rules of planned
% evidence read these two predicates, so that they alone decide the plan.

ismsa_plannedEvidence(Control, EvidenceIdentifier) :-
    ismsa_centralEvidence(ControlIdentifier, EvidenceIdentifier, _),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    ismsa_libraryRequired(Home, Library) :
        ismsa_libraryEvidence(EvidenceIdentifier, Library), ismsa_closestHome(Control, Home);
    not ismsa_evidenceReplaced(Control, EvidenceIdentifier).

ismsa_evidenceReplaced(Control, EvidenceIdentifier) :-
    ismsa_evidenceReplacedBy(EvidenceIdentifier, Library),
    ismsa_closestHome(Control, Home),
    ismsa_libraryRequired(Home, Library).

ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home) :-
    ismsa_plannedEvidence(Control, EvidenceIdentifier),
    ismsa_closestHome(Control, Home).

% The evidence and the control must be in the same ISMS home. A card that is not in a home
% gets no evidence links from these rules. An Improvements list without an improvement with a kind and
% its own title is not evidence yet (ismsa_improvementListWithoutRecord in ismsa/calculations/improvement).

link(Evidence, Control, "ismsa/linkTypes/evidences") :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier),
    ismsa_closestHome(Evidence, Home),
    not ismsa_improvementListWithoutRecord(Evidence).

% A central control misses evidence also when some, but not all, of its planned evidence is
% counted. The assessment is then "In progress". The rule in ismsa/calculations/internalControl
% covers the case of no counted evidence, where the assessment is "Not started". Planned
% evidence that does not apply, for example an archived document, is not counted (see
% ismsa_internalControlCountedEvidence).

ismsa_internalControlMissingEvidence(Control) :-
    ismsa_plannedEvidence(Control, EvidenceIdentifier),
    ismsa_internalControlHasCountedEvidence(Control),
    not field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier) :
        ismsa_internalControlCountedEvidence(Control, Evidence).

%
% Where planned evidence is created
%
% In a home with area pages (ismsa_homeHasAreaCards in ismsa/calculations/homeSteps), planned
% evidence is created under its activity, as in secdeva
% (ismsa/calculations/homeStructure). Evidence of two activities, for example the coordinated
% vulnerability disclosure policy, goes under the activity of the first step. An activity that
% is in no step comes after the steps.
%
% In an older home, planned evidence is not created under its control. It is created in the
% register of the same home that owns its topic, for example the compliance register or the
% asset register. ismsa_evidenceLocation(EvidenceIdentifier, RegisterIdentifier) names that
% register. Evidence without this fact is created in the process register of the home. The
% process register has the same identifier as in the old home template
% (ismsa/templates/moduleHome).
%
% ismsa_evidenceTarget(Control, EvidenceIdentifier, Card) gives the card under which the
% buttons of ismsa/reports/createEvidence and ismsa/reports/activityStatus create the evidence
% of the control:
%
% 0. in a home with area cards (ismsa_homeHasTopAreaCards), the list "Documents", if the evidence is
%    a document (ismsa_documentEvidence, E20-D41)
% 1. in a home with area cards, the area card of the first activity that plans the evidence
%    (E20-D12, ismsa_activityAreaCard in ismsa/calculations/homeSteps). This includes the reviews
%    and the exercises of a list, for example the review of the Assets list, so that the tree
%    shows them when the list is closed (E20-D60). In a home with area pages under the list
%    "Activities", that activity.
% 2. the register that owns the evidence, in the same home as the control, if the evidence has
%    an ismsa_evidenceLocation fact
% 3. otherwise, or if the home does not have that register, the process register of the home
% 4. if the home does not have that register either (for example an old home), the home card
%
% A control that is not in a home has no target, and the report shows no button.
%

ismsa_evidenceLocation("ismsa_review_regulation-changes", "ismsa_register_compliance").

% ismsa_evidenceActivity(Home, EvidenceIdentifier, Key, Activity): an activity that plans the
% evidence, with the key of its step. An activity that is in no step gets a key after all steps.

ismsa_evidenceActivity(Home, EvidenceIdentifier, Key, Activity) :-
    ismsa_plannedEvidenceInHome(Activity, EvidenceIdentifier, Home),
    ismsa_homeHasAreaCards(Home),
    ismsa_homeStepControl(_, Group, Ordinal, Activity),
    ismsa_homeStepKey(Group, Ordinal, Key).

ismsa_evidenceActivity(Home, EvidenceIdentifier, 100000, Activity) :-
    ismsa_plannedEvidenceInHome(Activity, EvidenceIdentifier, Home),
    ismsa_homeHasAreaCards(Home),
    not ismsa_homeStepControl(_, _, _, Activity).

% ismsa_evidenceFirstActivity(Home, EvidenceIdentifier, Activity): the activity of the first step
% that plans the evidence (level 1 of ismsa_evidenceTarget).

ismsa_evidenceFirstActivity(Home, EvidenceIdentifier, Activity) :-
    ismsa_evidenceActivity(Home, EvidenceIdentifier, Key, Activity),
    Key = #min { K : ismsa_evidenceActivity(Home, EvidenceIdentifier, K, _) }.

% ismsa_documentEvidence(EvidenceIdentifier): the template that creates the evidence makes a
% document (ismsa_assessedDocumentType in ismsa/calculations/documentAssessment), for example a
% process or the Statement of Applicability. The card type comes from the card of the template
% that has the identifier.

ismsa_documentEvidence(EvidenceIdentifier) :-
    templateCard(Card),
    field(Card, "base/fieldTypes/identifier", EvidenceIdentifier),
    field(Card, "cardType", CardType),
    ismsa_assessedDocumentType(CardType).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 0, Register) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    ismsa_homeHasTopAreaCards(Home),
    ismsa_documentEvidence(EvidenceIdentifier),
    ismsa_homeDocumentList(Home, Register).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 1, Card) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    ismsa_homeHasTopAreaCards(Home),
    ismsa_evidenceFirstActivity(Home, EvidenceIdentifier, Activity),
    ismsa_activityAreaCard(Activity, Card).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 1, Activity) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    not ismsa_homeHasTopAreaCards(Home),
    ismsa_evidenceFirstActivity(Home, EvidenceIdentifier, Activity).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 2, Register) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    ismsa_evidenceLocation(EvidenceIdentifier, RegisterIdentifier),
    field(Register, "base/fieldTypes/identifier", RegisterIdentifier),
    ismsa_closestHome(Register, Home).

% A list that belongs under an area card (ismsa_listArea/2 in ismsa/calculations/homeStructure)
% goes on the programme card in a programme without area cards, as the button of its library
% puts it. It does not go into the list Documents.

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 2, Home) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    ismsa_listArea(EvidenceIdentifier, _),
    not ismsa_evidenceLocation(EvidenceIdentifier, _).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 3, Register) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home),
    field(Register, "base/fieldTypes/identifier", "ismsa_register_processes"),
    ismsa_closestHome(Register, Home).

ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, 4, Home) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, Home).

ismsa_evidenceTargetLevel(Control, EvidenceIdentifier, Level) :-
    ismsa_plannedEvidenceInHome(Control, EvidenceIdentifier, _),
    Level = #min { L : ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, L, _) }.

% If a home has two registers with the same identifier, the first card key is used.

ismsa_evidenceTarget(Control, EvidenceIdentifier, Card) :-
    ismsa_evidenceTargetLevel(Control, EvidenceIdentifier, Level),
    Card = #min { C : ismsa_evidenceTargetCandidate(Control, EvidenceIdentifier, Level, C) }.

% ismsa_evidenceTargetInStructure(Control, EvidenceIdentifier, Card): the target follows the
% structure of a home with area cards or area pages (levels 0 and 1). The buttons of the
% dashboard move the evidence there (ismsa/calculations/homeStructure).

ismsa_evidenceTargetInStructure(Control, EvidenceIdentifier, Card) :-
    ismsa_evidenceTargetLevel(Control, EvidenceIdentifier, Level),
    Level <= 1,
    ismsa_evidenceTarget(Control, EvidenceIdentifier, Card).

%
% Scoping
%
% The controls of the libraries are in scope when they are created, because installing a library
% is the decision to use its controls. A home that does not need a control marks it out of
% scope, with a justification.
%

% The facts ismsa_controlInScopeByDefault are in ismsa/calculations/homeLibraries.

onTransitionExecuteTransition(Control, "Create", Control, "Mark as needed") :-
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    field(Control, "base/fieldTypes/identifier", Identifier),
    ismsa_controlInScopeByDefault(Identifier).

%
% Owners
%
% In an ISMS home made from ismsa/templates/moduleHome2, a card whose owner is calculated and
% overridable gets the owner of its parent card. So the owner of the home is the owner of the
% registers, the controls, the evidence, and the records, until someone overrides it. All card
% types of this module with an owner work like this (2026-11-24), except the home itself. The tasks
% of base work in the same way: a task gets the owner of the list, the record, or the task that it is
% under (2026-12-22, review of Suvi; before, only the tasks under an incident did, E20-D38). A stored
% owner wins over the calculated owner, so a user can change the owner of a task. The owner of a role
% assignment is the person in the role, so it is not inherited. The owner of a review task is the
% reviewer, who must be another person than the owner of the document, so it is not calculated. Such a home has a control register
% with the identifier "ismsa_register_central-controls". The control register of the old home
% template (ismsa/templates/moduleHome) has another identifier, so its cards do not change.
%

ismsa_homeWithCentralControls(Home) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_central-controls"),
    ismsa_closestHome(Register, Home).

fieldCalculated(Card, "base/fieldTypes/owner", Owner) :-
    ismsa_closestHome(Card, Home),
    ismsa_homeWithCentralControls(Home),
    parent(Card, Parent),
    field(Parent, "base/fieldTypes/owner", Owner),
    base_projectCardType(Card, CardType),
    calculatedField(CardType, "base/fieldTypes/owner"),
    overridableField(CardType, "base/fieldTypes/owner").

%
% Progress of a register of internal controls
%
% A register with the progress label "internal-control-progress" shows the percentage of
% its internal controls that are assessed as OK or not applicable.
%

ismsa_internalControlInRegister(Register, Control) :-
    field(Register, "ismsa/fieldTypes/progress", "internal-control-progress"),
    ancestor(Control, Register),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl"),
    ismsa_countedCard(Control).

field(Register, "progress", (100 * Done) / Total) :-
    field(Register, "ismsa/fieldTypes/progress", "internal-control-progress"),
    Total = #count { Control : ismsa_internalControlInRegister(Register, Control) },
    Total > 0,
    Done = #count {
        Control :
            ismsa_internalControlInRegister(Register, Control),
            field(Control, "base/fieldTypes/assessment", "ok");
        Control :
            ismsa_internalControlInRegister(Register, Control),
            field(Control, "base/fieldTypes/assessment", "notApplicable")
    }.

%
% Guidance for the EU Cyber Resilience Act
%
% The bodies of the central controls show the CRA guidance only when the EU CRA module
% (eucra) is installed. The module is detected from its templates. The EU CRA module can
% also declare the fact "ismsa_craGuidance." itself.
%

ismsa_euCraTemplate("eucra/templates/design2").
ismsa_euCraTemplate("eucra/templates/implementation2").
ismsa_euCraTemplate("eucra/templates/securityAdvisory").
ismsa_euCraTemplate("eucra/templates/supportPeriod").

ismsa_craGuidance :-
    ismsa_euCraTemplate(Template),
    template(Template).

%
% Security roles (2026-11-24)
%
% ismsa_controlRole(ControlIdentifier, RoleIdentifier, Template, Title): the control needs the
% role. When the control is in a home and the role is not, the list "Security roles" of the home
% offers a button for the role (ismsa/reports/securityRoles).
%

ismsa_controlRole("ismsa_control_operate-security-monitoring", "ismsa_role_security-operations",
    "ismsa/templates/securityOperationsRole", "Security operations responsible").
ismsa_controlRole("ismsa_control_manage-supplier-security", "ismsa_role_supplier-security",
    "ismsa/templates/supplierSecurityRole", "Supplier security responsible").
ismsa_controlRole("ismsa_control_ai-policy", "ismsa_role_ai-responsible",
    "ismsa/templates/aiResponsibleRole", "AI responsible").

ismsa_identifierInHome(Home, Identifier) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_closestHome(Card, Home).

ismsa_roleNeeded(Home, RoleIdentifier) :-
    ismsa_controlRole(ControlIdentifier, RoleIdentifier, _, _),
    ismsa_identifierInHome(Home, ControlIdentifier),
    not ismsa_identifierInHome(Home, RoleIdentifier).

% ismsa_roleTarget(Home, Card): where a control creates a role that the home needs, when the home
% has no list "Security roles", for example a home with only the AI use basics library. The role
% goes to the area card Foundation, to the process register, or to the home card if there is
% neither. With the list, the button is in the list (ismsa/reports/securityRoles). In a programme
% made before the list, the button is in the review of the role assignments.

% ismsa_homeRoleList(Home, List): the list "Security roles" of the home (E20-D62)

ismsa_homeRoleList(Home, List) :-
    ismsa_identifierInHome(Home, "ismsa_register_security-roles"),
    List = #min {
        C :
            field(C, "base/fieldTypes/identifier", "ismsa_register_security-roles"),
            ismsa_closestHome(C, Home)
    }.

ismsa_homeHasRoleAssignments(Home) :-
    ismsa_homeRoleList(Home, _).

ismsa_homeHasRoleAssignments(Home) :-
    ismsa_identifierInHome(Home, "ismsa_review_central-role-assignments").

% In a programme with area cards, the role goes under the area card Foundation, because the card
% Documents has no children (E20-D16 (2)).

ismsa_roleTargetCandidate(Home, 0, Card) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, "foundation", Card).

ismsa_roleTargetCandidate(Home, 1, Register) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Register, "base/fieldTypes/identifier", "ismsa_register_processes"),
    ismsa_closestHome(Register, Home).

ismsa_roleTargetCandidate(Home, 2, Home) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

ismsa_roleTarget(Home, Card) :-
    ismsa_roleTargetCandidate(Home, _, _),
    not ismsa_homeHasRoleAssignments(Home),
    Level = #min { L : ismsa_roleTargetCandidate(Home, L, _) },
    Card = #min { C : ismsa_roleTargetCandidate(Home, Level, C) }.

% ismsa_dutyConflict(Document, Person, Text): a possible conflict of duties. The person reviews
% a document that they own or approve. The list "Security roles" shows these. The owner of a document can
% also approve it (2026-12-22, review of Suvi, replaces E20-D42), so a small organisation needs two
% people for a document. The review rules of base stop the approval when the reviewer is the owner or
% the approver.

ismsa_dutyConflict(Document, Person, "owns the document and also reviews it") :-
    ismsa_assessedDocument(Document),
    field(Document, "base/fieldTypes/owner", Person),
    parent(Task, Document),
    base_projectCardType(Task, "base/cardTypes/reviewTask"),
    field(Task, "base/fieldTypes/owner", Person).

ismsa_dutyConflict(Document, Person, "approves the document and also reviews it") :-
    ismsa_assessedDocument(Document),
    field(Document, "base/fieldTypes/approver", Person),
    parent(Task, Document),
    base_projectCardType(Task, "base/cardTypes/reviewTask"),
    field(Task, "base/fieldTypes/owner", Person).
