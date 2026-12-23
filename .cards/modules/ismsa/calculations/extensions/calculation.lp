% extension modules can define installable extensions to cards with following kinds of facts:
%
% ismsa_installableExtension(
%     ExtensibleCard,             % identifier or card type of the card that can be extended
%     ModuleDescription,          % display name of the module that introduces an extension
%     Template,                   % the template that includes the extensions
%     ButtonLabel,                % button label for instantiating the extensions
%     ExampleIdentifier           % an example of an identifier of an extension, for checking whether the extension has been installed
% ).
%
% Extension points of the ISMS home (ismsa/templates/moduleHome2)
%
% A library of the home is a template. Install it with a fact that names one of these
% identifiers as the ExtensibleCard. In the new home, all buttons are on the home card:
% ismsa/reports/homeContent groups the facts by their module description, and shows one
% button for each library that is not in the home in full. The button creates each missing part
% under its extension point (see "Adding the parts of a library with one click" below). The
% registers of the new home do not show buttons.
%
% "ismsa_home"                        The home card. Use it for the registers of a library, for
%                                     example the asset register and the risk register.
% "ismsa_register_central-controls"   The control register. Use it for the internal
%                                     controls of a library. The button creates them in this
%                                     register, and then moves each control of a step to the list
%                                     of its area card.
% "ismsa_register_processes"          The process register. Use it for the processes, policies,
%                                     and plans of a library, for example the processes of the
%                                     asset and risk management library. In a home without area
%                                     cards, the buttons in the controls also create their
%                                     planned evidence there.
% "ismsa_register_incidents"          The incident register.
% "ismsa_register_compliance"         The compliance register. Use it for a library of assessed
%                                     compliance requirements, for example NIS2 or ISO/IEC 27001.
%
% The old home template uses the identifiers "ismsa_register_incidents" and
% "ismsa_register_compliance" too, and the old home renders ismsa/reports/installExtension on
% its home card and registers. So a library for these registers is offered in the old homes as
% well, unless it has an ismsa_libraryForNewHomes fact. The old process register also has the
% identifier "ismsa_register_processes".
%
% Use a card type as the ExtensibleCard only if the library also fits the old home template
% (ismsa/templates/moduleHome), because both templates use the same card types.
%
% A library can have a template for each extension point, for example one for its controls, one
% for its registers, and one for each process. Give each fact of the library the same module
% description, so that the facts form one library with one button.
% ismsa_libraryRank(ModuleDescription, N) sets the order of the libraries on the home card. The
% libraries of this module are registered in ismsa/calculations/homeLibraries. For example:
%
% ismsa_installableExtension(
%     "ismsa_register_central-controls",
%     "the security operations basics library",
%     "ismsa/templates/securityOperations",
%     "Add the security operations basics library",
%     "ismsa_control_operate-security-monitoring"
% ).
%
% A library can need the content of another library. For example, the register "AI tools" of the
% AI use basics library goes under the supporting assets, which the asset and risk management
% library brings. Declare this with a fact:
%
% ismsa_libraryIncludes(ModuleDescription, IncludedModuleDescription)
%
% An answer that adds the library then adds the included library too. The button of the library
% adds both, and the library is added only when the included library is added. An included
% library that the questions do not decide has its module description as the name on the home
% card (ismsa_libraryTitle/2 in ismsa/calculations/libraryChoice).

%
% Library parts of a home
%
% These rules are used by the section "Libraries" of the home card (ismsa/reports/homeContent).
%
% ismsa_libraryPart(Home, Library, Template, Target): a part of a library that can be installed
% in the home. Target is the card under which the button creates the template: the home card, or
% the card of the home with the identifier of the extension point. Library is the module
% description of the ismsa_installableExtension fact.
% ismsa_libraryPartInstalled(Home, Template): a card with the example identifier of the part is
% in the home.
% ismsa_libraryPartIdentifier(Template, Identifier): a card with this identifier also shows that the
% part is in the home. Use it for a part whose example card a user can remove.
%

ismsa_libraryPointInHome(Point, Home, Home) :-
    ismsa_installableExtension(Point, _, _, _, _),
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "base/fieldTypes/identifier", Point).

ismsa_libraryPointInHome(Point, Home, Home) :-
    ismsa_installableExtension(Point, _, _, _, _),
    base_projectCardType(Home, Point).

ismsa_libraryPointInHome(Point, Home, Card) :-
    ismsa_installableExtension(Point, _, _, _, _),
    ismsa_closestHome(Card, Home),
    field(Card, "base/fieldTypes/identifier", Point).

% If the home has two cards with the identifier, the first card key is used.

ismsa_libraryPointTarget(Point, Home, Card) :-
    ismsa_libraryPointInHome(Point, Home, _),
    Card = #min { C : ismsa_libraryPointInHome(Point, Home, C) }.

ismsa_libraryPart(Home, Library, Template, Target) :-
    ismsa_installableExtension(Point, Library, Template, _, _),
    ismsa_libraryOfferedInHome(Template, Home),
    ismsa_libraryPointTarget(Point, Home, Target).

ismsa_libraryPartInstalled(Home, Template) :-
    ismsa_libraryPart(Home, _, Template, _),
    ismsa_installableExtension(_, _, Template, _, ExampleIdentifier),
    field(Example, "base/fieldTypes/identifier", ExampleIdentifier),
    ismsa_closestHome(Example, Home).

ismsa_libraryPartInstalled(Home, Template) :-
    ismsa_libraryPart(Home, _, Template, _),
    ismsa_libraryPartIdentifier(Template, Identifier),
    ismsa_identifierInHome(Home, Identifier).

%
% Adding the parts of a library with one click
%
% The buttons of the home card are action macros (ismsa/reports/homeContent). A click runs the same logic program three times. Each run
% creates the missing parts, and it ranks the registers of the home
% (ismsa/calculations/homeRegisterOrder). This rule gives the parts:
%
% ismsa_libraryPartToAdd(Home, Library, Template, Target)
%
% The rule gives every missing part whose extension point is in the home. The second run is
% solved after the cards of the first run are created, so it also gives the parts whose
% extension point the first run made. For example, the register "AI tools" goes under the
% supporting assets, which the asset and risk registers bring in the first run. The third run
% creates nothing. It is there for the ranks.
%
% Only missing parts are derived. So a second click, or a click on a page that another user
% already used, creates nothing.
%

ismsa_libraryPartToAdd(Home, Library, Template, Target) :-
    ismsa_libraryPart(Home, Library, Template, Target),
    not ismsa_libraryPartInstalled(Home, Template).

% ismsa_libraryListToAdd(Home, Library, Template): an activity of the library is in the
% home, and a list that the activity plans as evidence is not (E20-D30). A list is planned evidence
% with an area (ismsa_listArea/2 in ismsa/calculations/homeStructure). The button of the library
% creates the list on the home card, as the other lists of a library, and then moves it under its
% area card. An example is the Improvements list in a programme that got the activity "Handle
% nonconformities and improvements" from the button of the library. An activity that is not
% needed does not need its list.

ismsa_libraryListToAdd(Home, Library, Template) :-
    ismsa_plannedEvidenceInHome(Activity, ListIdentifier, Home),
    not field(Activity, "workflowState", "Not needed"),
    ismsa_listArea(ListIdentifier, _),
    not ismsa_identifierInHome(Home, ListIdentifier),
    field(Activity, "base/fieldTypes/identifier", ActivityIdentifier),
    ismsa_libraryControl(ActivityIdentifier, _, Library),
    ismsa_evidenceTemplate(ListIdentifier, Template, _).

ismsa_libraryPartToAdd(Home, Library, Template, Home) :-
    ismsa_libraryListToAdd(Home, Library, Template).

% ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, Order): a part that the button of
% the library adds. It is a missing part of the library, or of a library that it includes
% (ismsa_libraryIncludes/2). The parts under the same parent are created in the order of their
% libraries (ismsa_libraryRank/2). A library without a rank comes last.

ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, Order) :-
    ismsa_libraryPartToAdd(Home, Library, Template, Target),
    Order = #min { Rank : ismsa_libraryRank(Library, Rank); 1000 }.

ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, Order) :-
    ismsa_libraryIncludes(Library, Included),
    ismsa_libraryButtonPartToAdd(Home, Included, Template, Target, Order).
