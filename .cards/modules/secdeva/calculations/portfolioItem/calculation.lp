%
% Portfolio items
%
% A portfolio item (secdeva/cardTypes/portfolioItem) stands for one product, or for several
% products that have the same answers, in the product portfolio of the organisation. It is a lightweight
% card, not a security project. When the product needs development work, the item links
% to its security project with secdeva/linkTypes/developedIn.
%
% The item has the CRA scoping questions directly. The register that holds the items, and the
% control that uses them, come from other modules, for example eucra.
%

secdeva_portfolioItem(Item) :-
    base_projectCardType(Item, "secdeva/cardTypes/portfolioItem").

%
% The supply chain role
%
% A portfolio item has the origin and the delivery model of a product, and the role rules of
% secdeva/calculations/product apply to it, with its required fields and its policy checks in
% the category "Product portfolio". An own product with the delivery model "We deliver it"
% gets the same role as a product in the solution structure.
%

secdeva_supplyChainRoleCard(Item, "Product portfolio") :- secdeva_portfolioItem(Item).
secdeva_supplyChainRoleRequired(Item) :- secdeva_portfolioItem(Item).

%
% The CRA scope
%
% secdeva_craOutOfScopeReason(Item, Priority, Explanation): one fact for each reason why the
% CRA does not apply. When there are several, the explanation with the lowest priority shows.
%

secdeva_craOutOfScopeReason(Item, 1, "The product is not a product with digital elements.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/craProductWithDigitalElements", "no").

secdeva_craOutOfScopeReason(Item, 2, "Article 2 of the CRA excludes the product.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/craExclusion", "yes").

secdeva_craOutOfScopeReason(Item, 3, "The product is not made available on the EU market.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/craEuMarket", "no").

secdeva_craOutOfScopeReason(Item, 4, "We do not place the product on the market, so we have no supply chain role for it.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/supplyChainRole", "none").

secdeva_craOutOfScopeReason(Item, 5, "The product is a built-in component of another product, so the obligations come with that product.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/supplyChainRole", "integratedComponent").

% The CRA applies to each unit. Units placed on the market before 11 December 2027 have only the
% reporting obligations (Article 69), and Article 14 gives those to the manufacturer.

secdeva_craOutOfScopeReason(Item, 6, "All units were placed on the market before 11 December 2027, so only the reporting obligations apply, and they belong to the manufacturer.") :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/craPlacedFrom2027", "no"),
    field(Item, "secdeva/fieldTypes/supplyChainRole", Role),
    Role != "manufacturer".

% The scope questions, with the message of the policy check for a question without an answer

secdeva_craQuestion("secdeva/fieldTypes/craProductWithDigitalElements",
    "Record whether the product is a product with digital elements.").
secdeva_craQuestion("secdeva/fieldTypes/craExclusion",
    "Record whether Article 2 of the CRA excludes the product.").
secdeva_craQuestion("secdeva/fieldTypes/craEuMarket",
    "Record whether the product is made available on the EU market.").

% The roles that bring obligations under the CRA, with the explanation of the scope

secdeva_craRoleWithObligations("manufacturer", "The CRA applies, and we are the manufacturer of the product.").
secdeva_craRoleWithObligations("importer", "The CRA applies, and we are the importer of the product.").
secdeva_craRoleWithObligations("distributor", "The CRA applies, and we are the distributor of the product.").

secdeva_craScope(Item, "outOfScope", Explanation) :-
    secdeva_portfolioItem(Item),
    Priority = #min { P : secdeva_craOutOfScopeReason(Item, P, _) },
    secdeva_craOutOfScopeReason(Item, Priority, Explanation).

% The CRA gives us obligations for the product: all of them, or only the reporting obligations

secdeva_craObligationsApply(Item, Role) :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/craProductWithDigitalElements", "yes"),
    field(Item, "secdeva/fieldTypes/craExclusion", "no"),
    field(Item, "secdeva/fieldTypes/craEuMarket", "yes"),
    field(Item, "secdeva/fieldTypes/supplyChainRole", Role),
    secdeva_craRoleWithObligations(Role, _).

% The workflow state does not decide the obligations: a product that is retired after
% 11 December 2027 keeps them. It decides only whether the question about the date must have an
% answer. Without an answer, a planned or active product has all obligations.

secdeva_craPlacedFrom2027Missing(Item) :-
    secdeva_craObligationsApply(Item, _),
    field(Item, "workflowState", "Retired"),
    not field(Item, "secdeva/fieldTypes/craPlacedFrom2027", _).

secdeva_craScope(Item, "reportingOnly", "All units were placed on the market before 11 December 2027, so only the reporting obligations of the manufacturer apply.") :-
    secdeva_craObligationsApply(Item, "manufacturer"),
    field(Item, "secdeva/fieldTypes/craPlacedFrom2027", "no").

secdeva_craScope(Item, "inScope", Explanation) :-
    secdeva_craObligationsApply(Item, Role),
    not field(Item, "secdeva/fieldTypes/craPlacedFrom2027", "no"),
    not secdeva_craPlacedFrom2027Missing(Item),
    secdeva_craRoleWithObligations(Role, Explanation).

secdeva_craScope(Item, "toAnalyse", "The product is retired. Record whether units were placed on the EU market on or after 11 December 2027.") :-
    secdeva_craPlacedFrom2027Missing(Item).

secdeva_craScope(Item, "toAnalyse", "Some answers are missing or contradict each other. The policy checks show what to correct.") :-
    secdeva_portfolioItem(Item),
    not secdeva_craOutOfScopeReason(Item, _, _),
    not secdeva_craObligationsApply(Item, _).

fieldCalculated(Item, "secdeva/fieldTypes/craScope", Scope) :-
    secdeva_craScope(Item, Scope, _).

fieldCalculated(Item, "secdeva/fieldTypes/craScopeExplanation", Explanation) :-
    secdeva_craScope(Item, _, Explanation).

%
% Policy checks
%
% A portfolio item fails a policy check until it is analysed. A register of portfolio items
% can use these checks to show how far the analysis is.
%

% One failure for each open question, on the field that needs the answer. The failures start when
% the delivery model is recorded, so that a new item does not fail all checks at once. When one
% answer already puts the product out of scope, the other questions need no answer.

policyCheckFailure(
    Item, "Product portfolio", "The CRA scope is not analysed", Message, Question) :-
        secdeva_craScope(Item, "toAnalyse", _),
        field(Item, "secdeva/fieldTypes/deliveryModel", _),
        secdeva_craQuestion(Question, Message),
        not field(Item, Question, _).

policyCheckFailure(
    Item, "Product portfolio", "Question about 11 December 2027 not answered for a retired product",
    "Record whether units of this product were placed on the EU market on or after 11 December 2027. If not, only the reporting obligations apply.",
    "secdeva/fieldTypes/craPlacedFrom2027") :-
        secdeva_craPlacedFrom2027Missing(Item).

policyCheckFailure(
    Item, "Product portfolio", "Remote data processing not given",
    "Record whether the product includes a remote data processing solution. The solution is part of the product under the CRA.",
    "secdeva/fieldTypes/craRemoteDataProcessing") :-
        secdeva_craScope(Item, ("inScope"; "reportingOnly"), _),
        not field(Item, "secdeva/fieldTypes/craRemoteDataProcessing", _).

policyCheckFailure(
    Item, "Product portfolio", "Justification not given for a product out of the CRA scope",
    "Explain why the CRA does not apply to this product.",
    "secdeva/fieldTypes/craScopeJustification") :-
        secdeva_craScope(Item, "outOfScope", _),
        not field(Item, "secdeva/fieldTypes/craScopeJustification", _).

% The manufacturer does the conformity assessment and decides the support period, so an importer
% or a distributor does not have to record the product category and the support period.

policyCheckFailure(
    Item, "Product portfolio", "CRA product category not given",
    "The CRA applies, and we are the manufacturer of this product. Choose its product category. It decides the conformity assessment.",
    "secdeva/fieldTypes/craProductCategory") :-
        secdeva_craScope(Item, "inScope", _),
        field(Item, "secdeva/fieldTypes/supplyChainRole", "manufacturer"),
        not field(Item, "secdeva/fieldTypes/craProductCategory", _).

policyCheckFailure(
    Item, "Product portfolio", "Support period status not given",
    "The CRA applies, and we are the manufacturer of this product. Record whether its support period is decided. The answer can also be that the work is in progress or not started.",
    "secdeva/fieldTypes/supportPeriodStatus") :-
        secdeva_craScope(Item, "inScope", _),
        field(Item, "secdeva/fieldTypes/supplyChainRole", "manufacturer"),
        not field(Item, "secdeva/fieldTypes/supportPeriodStatus", _).

policyCheckFailure(
    Item, "Product portfolio", "Number of products not given",
    "Record how many products this item covers. The number is 1 for a single product.",
    "secdeva/fieldTypes/productCount") :-
        secdeva_portfolioItem(Item),
        not field(Item, "secdeva/fieldTypes/productCount", _).

policyCheckFailure(
    Item, "Product portfolio", "Number of products is less than 1",
    "An item covers at least one product. Correct the number.",
    "secdeva/fieldTypes/productCount") :-
        secdeva_portfolioItem(Item),
        field(Item, "secdeva/fieldTypes/productCount", Count),
        Count < 1.

%
% Products in the solution structure
%
% The product management records the portfolio early. Later, the products of the solution
% structure link to their portfolio item with secdeva/linkTypes/inPortfolioItem. A product
% and its item have the same rules for the supply chain role, so different roles mean that
% the answers of one of them are out of date. An item can still cover products with
% different roles, so this is a notification and not a policy check. An inactive product is no
% longer part of the solution, so its role does not matter.
%

secdeva_portfolioRoleMismatch(Product, Item, ProductRole, ItemRole) :-
    link(Product, Item, "secdeva/linkTypes/inPortfolioItem"),
    secdeva_portfolioItem(Item),
    not field(Product, "workflowState", "Inactive"),
    field(Product, "secdeva/fieldTypes/supplyChainRole", ProductRole),
    field(Item, "secdeva/fieldTypes/supplyChainRole", ItemRole),
    ProductRole != ItemRole.

notification(
    Product, "Product portfolio", "Supply chain role different from the portfolio item",
    @concatenate(
        "The supply chain role of this product is \"", ProductDisplay,
        "\", but the role of its portfolio item \"", ItemTitle, "\" is \"", ItemDisplay,
        "\". Check the origin and the delivery model of both.")) :-
        secdeva_portfolioRoleMismatch(Product, Item, ProductRole, ItemRole),
        field(Item, "title", ItemTitle),
        field(("secdeva/fieldTypes/supplyChainRole", ProductRole), "enumDisplayValue", ProductDisplay),
        field(("secdeva/fieldTypes/supplyChainRole", ItemRole), "enumDisplayValue", ItemDisplay).

notification(
    Item, "Product portfolio", "Supply chain role different from a product",
    @concatenate(
        "The supply chain role of this item is \"", ItemDisplay,
        "\", but the role of its product \"", ProductTitle, "\" is \"", ProductDisplay,
        "\". Check the origin and the delivery model of both.")) :-
        secdeva_portfolioRoleMismatch(Product, Item, ProductRole, ItemRole),
        field(Product, "title", ProductTitle),
        field(("secdeva/fieldTypes/supplyChainRole", ProductRole), "enumDisplayValue", ProductDisplay),
        field(("secdeva/fieldTypes/supplyChainRole", ItemRole), "enumDisplayValue", ItemDisplay).
