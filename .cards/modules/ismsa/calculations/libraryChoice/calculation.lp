%
% Choosing the libraries of an ISMS home
%
% The home card asks seven yes or no questions, and an eighth when a module gives a library for
% ISO/IEC 27001. The answers are hidden fields of the home card
% type, edited with field macros in the section "Libraries" (ismsa/reports/homeContent).
% These rules decide which libraries the home needs, and why the other libraries are not needed.
%
% A "yes" always adds and a "no" always removes (E10-D11, 2026-11-23):
%
% - The four questions about the work of the home each add their libraries.
% - The two questions about the frameworks (the EU Cyber Resilience Act and NIS2) add only the
%   requirement checklist of the framework. They do not add other libraries. They recommend
%   answers to the questions about the work, and the user decides. When a recommended library
%   is left out, the requirements of the framework show the gap.
% - The question about the use of AI is a question of fact, like the questions about the
%   frameworks: the EU AI Act applies to every organisation that uses AI. A "yes" adds the AI
%   use basics library and the asset and risk management library (2026-12-06). The AI tools are
%   supporting assets of the asset register, and the home manages their risks with the other
%   risks.
% - The checklist of a framework can come from another module. That module declares
%   ismsa_frameworkLibrary/3 (see below), for example eucra for the CRA.
% - The question about ISO/IEC 27001 certification is a framework question too. Only another
%   module gives it a library: ismsb gives the ISO/IEC 27001 library (E20-D22). Without such a
%   library the answer changes nothing, so the home asks the question only when a module gives
%   it a library. Without such a library, the homes made before the question do not get an open
%   question. When a module gives the library, every home that is set up gets the open question,
%   and its dashboard shows the notice of open steps until the question is answered.
%

% ismsa_homeQuestion(Question, Field)

ismsa_homeQuestion("centralWork", "ismsa/fieldTypes/homeCentralWork").
ismsa_homeQuestion("cra", "ismsa/fieldTypes/homeCra").
ismsa_homeQuestion("fullIsms", "ismsa/fieldTypes/homeFullIsms").
ismsa_homeQuestion("assetRisks", "ismsa/fieldTypes/homeAssetRisks").
ismsa_homeQuestion("ownServices", "ismsa/fieldTypes/homeOwnServices").
ismsa_homeQuestion("nis2", "ismsa/fieldTypes/homeNis2").
ismsa_homeQuestion("aiUse", "ismsa/fieldTypes/homeAiUse").
ismsa_homeQuestion("iso27001", "ismsa/fieldTypes/homeIso27001") :-
    ismsa_frameworkLibrary("iso27001", _, _).

% ismsa_homeAnswer(Home, Question, Answer)
%
% Each rule names its field as a constant. Do not read the field through ismsa_homeQuestion with
% a variable field name. Gringo finds the dependencies of a rule by unification, so
% field(Home, Field, Answer) with a variable Field depends on every calculated field, also on
% progress. Progress depends on hiddenInTreeView, which depends on these answers through the
% set-up of the home. In that cycle, gringo cannot evaluate the counts of the progress
% calculations, and grounds every combination of their values. A project with about 1,000 cards
% then grounds 39 million rules and takes minutes for each query.
% Keep these rules in step with ismsa_homeQuestion/2.

ismsa_homeAnswer(Home, "centralWork", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeCentralWork", Answer).
ismsa_homeAnswer(Home, "cra", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeCra", Answer).
ismsa_homeAnswer(Home, "fullIsms", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeFullIsms", Answer).
ismsa_homeAnswer(Home, "assetRisks", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeAssetRisks", Answer).
ismsa_homeAnswer(Home, "ownServices", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeOwnServices", Answer).
ismsa_homeAnswer(Home, "nis2", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeNis2", Answer).
ismsa_homeAnswer(Home, "aiUse", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeAiUse", Answer).
ismsa_homeAnswer(Home, "iso27001", Answer) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    field(Home, "ismsa/fieldTypes/homeIso27001", Answer).

% A question is included in another question when a "yes" to the other question already adds
% its libraries. The home card shows "Yes, included in ..." in place of the answer, and the
% question needs no answer. A "yes" to the ISMS question or to the AI question adds the asset
% and risk management library. A "yes" to the ISMS question also adds the security response and
% compliance basics library, because the information security management basics library
% includes it (ismsa/calculations/homeLibraries). A question has one text, and the ISMS comes
% first.
%
% ismsa_questionIncluded(Home, Question, In): In completes the sentence "Yes, included in ...".

ismsa_questionIncluded(Home, "assetRisks", "the ISMS") :-
    ismsa_homeAnswer(Home, "fullIsms", "yes").

ismsa_questionIncluded(Home, "centralWork", "the ISMS") :-
    ismsa_homeAnswer(Home, "fullIsms", "yes").

ismsa_questionIncluded(Home, "assetRisks", "AI use basics") :-
    ismsa_homeAnswer(Home, "aiUse", "yes"),
    not ismsa_homeAnswer(Home, "fullIsms", "yes").

ismsa_homeQuestionDone(Home, Question) :-
    ismsa_homeAnswer(Home, Question, _).

ismsa_homeQuestionDone(Home, Question) :-
    ismsa_questionIncluded(Home, Question, _).

ismsa_homeQuestionsAnswered(Home) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    ismsa_homeQuestionDone(Home, Question) : ismsa_homeQuestion(Question, _).

% The libraries that the questions decide, with their titles. Libraries of other modules are
% shown separately on the home card, without questions.

ismsa_choiceLibrary("the security response and compliance basics library", "Security response and compliance basics").
ismsa_choiceLibrary("the information security management basics library", "Information security management basics").
ismsa_choiceLibrary("the asset and risk management library", "Asset and risk management").
ismsa_choiceLibrary("the security operations basics library", "Security operations basics").
ismsa_choiceLibrary("the NIS2 basics library", "NIS2 basics").
ismsa_choiceLibrary("the AI use basics library", "AI use basics").

%
% What a "yes" adds
%
% ismsa_questionAddsDirectly(Question, Library, Reason): a "yes" to the question adds the library,
% and not only through a library that includes it. The reason completes the sentence "Needed because ..." on the home card.
%

ismsa_questionAddsDirectly("centralWork", "the security response and compliance basics library",
        "you do the shared work in this programme").
ismsa_questionAddsDirectly("fullIsms", "the information security management basics library",
        "you want an ISMS in this programme").
ismsa_questionAddsDirectly("fullIsms", "the asset and risk management library",
        "you want an ISMS in this programme").
ismsa_questionAddsDirectly("assetRisks", "the asset and risk management library",
        "you manage the risks of your assets in this programme").
ismsa_questionAddsDirectly("ownServices", "the security operations basics library",
        "you manage the security of your own IT or cloud services in this programme").
ismsa_questionAddsDirectly("nis2", "the NIS2 basics library", "you follow NIS2").
ismsa_questionAddsDirectly("aiUse", "the AI use basics library", "you use AI tools in your work").

% ismsa_questionAdds(Question, Library, Reason): a "yes" to the question adds the library. A
% question that adds a library also adds the libraries that it includes
% (ismsa_libraryIncludes/2 in ismsa/calculations/extensions). So a "yes" to the AI question adds
% the asset and risk management library.

ismsa_questionAdds(Question, Library, Reason) :-
    ismsa_questionAddsDirectly(Question, Library, Reason).

ismsa_questionAdds(Question, Included, Reason) :-
    ismsa_questionAdds(Question, Library, Reason),
    ismsa_libraryIncludes(Library, Included).

%
% Framework libraries of other modules
%
% ismsa_frameworkLibrary(Framework, Library, Title): a "yes" to the framework question adds the
% library of another module. Framework is "cra", "nis2", or "iso27001". Library is the library name in the
% ismsa_installableExtension facts of the module, and Title is the name on the home card. The
% module also declares ismsa_libraryRank/2 and ismsa_libraryCoverage/3 for the library.
% Example, from eucra:
%
% ismsa_frameworkLibrary("cra", "the CRA programme library", "CRA programme").
%
% ismsa_frameworkApplies(Framework, Reason, NotNeededReason)

ismsa_frameworkApplies("cra", "the CRA applies", "The CRA does not apply.").
ismsa_frameworkApplies("nis2", "you follow NIS2", "You do not follow NIS2.").
ismsa_frameworkApplies("iso27001", "you aim for ISO/IEC 27001 certification",
        "You do not aim for ISO/IEC 27001 certification.").

ismsa_choiceLibrary(Library, Title) :-
    ismsa_frameworkLibrary(_, Library, Title).

%
% The name of a library on the home card
%
% ismsa_libraryTitle(Library, Title): a choice library has its title. A library of another module
% that the questions do not decide has no title, and the home card shows its module description.
% The answers can require such a library, when a chosen library includes it
% (ismsa_libraryIncludes/2).
%

ismsa_libraryTitle(Library, Title) :-
    ismsa_choiceLibrary(Library, Title).

ismsa_libraryTitle(Library, Library) :-
    ismsa_installableExtension(_, Library, _, _, _),
    not ismsa_choiceLibrary(Library, _).

ismsa_libraryTitle(Library, Library) :-
    ismsa_libraryIncludes(_, Library),
    not ismsa_choiceLibrary(Library, _).

ismsa_questionAddsDirectly(Framework, Library, Reason) :-
    ismsa_frameworkLibrary(Framework, Library, _),
    ismsa_frameworkApplies(Framework, Reason, _).

% ismsa_libraryRequirement(Home, Library, Reason)

ismsa_libraryRequirement(Home, Library, Reason) :-
    ismsa_homeAnswer(Home, Question, "yes"),
    ismsa_questionAdds(Question, Library, Reason).

ismsa_libraryRequired(Home, Library) :-
    ismsa_libraryRequirement(Home, Library, _).

% ismsa_libraryRequiredDirectly(Home, Library): a "yes" of the programme adds the library directly
% (ismsa_questionAddsDirectly/3).

ismsa_libraryRequiredDirectly(Home, Library) :-
    ismsa_homeAnswer(Home, Question, "yes"),
    ismsa_questionAddsDirectly(Question, Library, _).

% ismsa_libraryNeededBy(Home, Library, Title): the programme requires the library only because
% required libraries include it (ismsa_libraryIncludes/2). Title is the title of one including
% library, and each including library gives one reason. Step 5 of the guided set-up shows the
% reasons, for example "(needed by AI use basics and ISO/IEC 27001)", because the answer to the
% question of the library can be "no".

ismsa_libraryNeededBy(Home, Library, Title) :-
    ismsa_libraryRequired(Home, Including),
    ismsa_libraryIncludes(Including, Library),
    not ismsa_libraryRequiredDirectly(Home, Library),
    ismsa_libraryTitle(Including, Title).

%
% Recommendations of the frameworks
%
% ismsa_frameworkRecommends(Framework, Question, Reason): when the framework applies, a "yes" to
% the question is recommended. The CRA requirements of the organisation come with the CRA
% programme library of eucra (E9), through ismsa_frameworkLibrary/3.
%

ismsa_frameworkRecommends("cra", "centralWork", "the CRA requires a way to receive vulnerability reports and to notify about vulnerabilities and incidents").
ismsa_frameworkRecommends("nis2", "centralWork", "NIS2 requires incident reporting and contact with authorities").
ismsa_frameworkRecommends("nis2", "fullIsms", "NIS2 requires management approval, policies, and training").
ismsa_frameworkRecommends("nis2", "assetRisks", "NIS2 requires risk analysis").
ismsa_frameworkRecommends("nis2", "ownServices", "NIS2 requires basic security practices, continuity, and access control").

ismsa_questionRecommended(Home, Question, Reason) :-
    ismsa_homeAnswer(Home, Framework, "yes"),
    ismsa_frameworkRecommends(Framework, Question, Reason),
    not ismsa_questionIncluded(Home, Question, _).

% A recommended answer is the default answer (E10-D17, 2026-11-25). The four questions about the
% work of the home are calculated fields that the user can override (enableOverride in
% ismsa/cardTypes/moduleHome). The answer that the user gives is the override, and it always
% wins. A question that no framework recommends has no default, and the user answers it. A
% "yes" only shows the buttons of the libraries, so a wrong default adds nothing by itself.

ismsa_defaultQuestion("centralWork").
ismsa_defaultQuestion("fullIsms").
ismsa_defaultQuestion("assetRisks").
ismsa_defaultQuestion("ownServices").

fieldCalculated(Home, Field, "yes") :-
    ismsa_defaultQuestion(Question),
    ismsa_homeQuestion(Question, Field),
    ismsa_questionRecommended(Home, Question, _).

% The answer is the default when the user has not answered the question.

ismsa_answerIsDefault(Home, Question) :-
    ismsa_defaultQuestion(Question),
    ismsa_homeQuestion(Question, Field),
    ismsa_questionRecommended(Home, Question, _),
    not fieldOverride(Home, Field, _).

% A "no" against a recommendation. The home card shows it, and the requirements show the gap.

ismsa_answerAgainstRecommendation(Home, Question) :-
    ismsa_questionRecommended(Home, Question, _),
    ismsa_homeAnswer(Home, Question, "no").

%
% Libraries that are not needed, with the reason
%
% ismsa_libraryNotNeeded(Home, Library, Reason) is derived only when every question that adds
% the library is answered "no". The reasons are in ismsa_libraryNotNeededReason/3.
%

ismsa_libraryNotNeededReason(Home, "the security response and compliance basics library",
        "You do the shared work outside this programme.") :-
    ismsa_homeAnswer(Home, "centralWork", "no").

ismsa_libraryNotNeededReason(Home, "the information security management basics library",
        "You do not want an ISMS in this programme.") :-
    ismsa_homeAnswer(Home, "fullIsms", "no").

ismsa_libraryNotNeededReason(Home, "the asset and risk management library",
        "You do not want an ISMS in this programme, you do not manage the risks of your assets here, and you do not use AI tools in your work.") :-
    ismsa_homeAnswer(Home, "fullIsms", "no"),
    ismsa_homeAnswer(Home, "assetRisks", "no"),
    ismsa_homeAnswer(Home, "aiUse", "no").

ismsa_libraryNotNeededReason(Home, "the security operations basics library",
        "You do not manage the security of your own IT or cloud services in this programme.") :-
    ismsa_homeAnswer(Home, "ownServices", "no").

ismsa_libraryNotNeededReason(Home, "the NIS2 basics library", "You do not follow NIS2.") :-
    ismsa_homeAnswer(Home, "nis2", "no").

ismsa_libraryNotNeededReason(Home, "the AI use basics library", "You do not use AI tools in your work.") :-
    ismsa_homeAnswer(Home, "aiUse", "no").

ismsa_libraryNotNeededReason(Home, Library, Reason) :-
    ismsa_frameworkLibrary(Framework, Library, _),
    ismsa_frameworkApplies(Framework, _, Reason),
    ismsa_homeAnswer(Home, Framework, "no").

% A required library is never "not needed", even if a reason above matches.

ismsa_libraryNotNeeded(Home, Library, Reason) :-
    ismsa_libraryNotNeededReason(Home, Library, Reason),
    not ismsa_libraryRequired(Home, Library).

% A library is undecided while it is neither required nor known to be not needed.

ismsa_libraryUndecided(Home, Library) :-
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome"),
    ismsa_choiceLibrary(Library, _),
    not ismsa_libraryRequired(Home, Library),
    not ismsa_libraryNotNeeded(Home, Library, _).

%
% The state of each library in a home
%
% A library is added when all its parts are in the home (see ismsa_libraryPart/4 in
% ismsa/calculations/extensions), every list that its activities plan as evidence is in the home
% (ismsa_libraryListToAdd/3), and every library that it includes is added
% (ismsa_libraryIncludes/2). It is partly added when the home has only some of this.
%

ismsa_libraryInHome(Home, Library) :-
    ismsa_libraryPart(Home, Library, _, _).

ismsa_libraryAdded(Home, Library) :-
    ismsa_libraryInHome(Home, Library),
    not ismsa_libraryListToAdd(Home, Library, _),
    ismsa_libraryPartInstalled(Home, Template) : ismsa_libraryPart(Home, Library, Template, _);
    ismsa_libraryAdded(Home, Included) : ismsa_libraryIncludes(Library, Included).

ismsa_libraryPartlyAdded(Home, Library) :-
    ismsa_libraryInHome(Home, Library),
    not ismsa_libraryAdded(Home, Library),
    ismsa_libraryPart(Home, Library, Template, _),
    ismsa_libraryPartInstalled(Home, Template).

% ismsa_libraryOfOtherModule(Home, Library): a library in the home that the questions do not
% decide. The home card lists it under "Libraries of other modules", unless the answers require
% it. A required library is listed once, with the libraries that the user chose.

ismsa_libraryOfOtherModule(Home, Library) :-
    ismsa_libraryInHome(Home, Library),
    not ismsa_choiceLibrary(Library, _),
    not ismsa_libraryRequired(Home, Library).

% The parts of a library can all go to a register of a library that it includes. The library
% then has no part in the home before the included library is added. The home card lists it
% when its button can add a part (ismsa_libraryButtonPartToAdd/5 in ismsa/calculations/extensions).

ismsa_libraryOfOtherModule(Home, Library) :-
    ismsa_libraryButtonPartToAdd(Home, Library, _, _, _),
    not ismsa_choiceLibrary(Library, _),
    not ismsa_libraryRequired(Home, Library).

% The choice is complete when every question is answered and every required library is added.

ismsa_libraryChoiceComplete(Home) :-
    ismsa_homeQuestionsAnswered(Home),
    ismsa_libraryAdded(Home, Library) : ismsa_libraryRequired(Home, Library).
