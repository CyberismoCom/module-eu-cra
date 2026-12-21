%
% Portfolio items
%
% A portfolio item (secdeva/cardTypes/portfolioItem) stands for one product, a product family,
% or a group of products in the product portfolio of the organisation. It is a lightweight
% card, not a security project. When the product needs development work, the item links
% to its security project with secdeva/linkTypes/developedIn.
%
% The item has the CRA scoping questions directly (E9-D9, 2026-11-23). The register that holds
% the items, and the control that uses them, come from other modules, for example eucra.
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

secdeva_roleSubject(Item) :- secdeva_portfolioItem(Item).
secdeva_roleCategory(Item, "Product portfolio") :- secdeva_portfolioItem(Item).
secdeva_roleChecked(Item) :- secdeva_portfolioItem(Item).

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

% A scope question without an answer

secdeva_craQuestion("secdeva/fieldTypes/craProductWithDigitalElements").
secdeva_craQuestion("secdeva/fieldTypes/craExclusion").
secdeva_craQuestion("secdeva/fieldTypes/craEuMarket").

secdeva_craQuestionOpen(Item) :-
    secdeva_portfolioItem(Item),
    secdeva_craQuestion(Question),
    not field(Item, Question, _).

% The roles that bring obligations under the CRA

secdeva_craInScopeExplanation("manufacturer", "The CRA applies, and we are the manufacturer of the product.").
secdeva_craInScopeExplanation("importer", "The CRA applies, and we are the importer of the product.").
secdeva_craInScopeExplanation("distributor", "The CRA applies, and we are the distributor of the product.").

secdeva_craScope(Item, "outOfScope", Explanation) :-
    secdeva_portfolioItem(Item),
    Priority = #min { P : secdeva_craOutOfScopeReason(Item, P, _) },
    secdeva_craOutOfScopeReason(Item, Priority, Explanation).

secdeva_craScope(Item, "inScope", Explanation) :-
    secdeva_portfolioItem(Item),
    not secdeva_craOutOfScopeReason(Item, _, _),
    field(Item, "secdeva/fieldTypes/craProductWithDigitalElements", "yes"),
    field(Item, "secdeva/fieldTypes/craExclusion", "no"),
    field(Item, "secdeva/fieldTypes/craEuMarket", "yes"),
    field(Item, "secdeva/fieldTypes/supplyChainRole", Role),
    secdeva_craInScopeExplanation(Role, Explanation).

secdeva_craScopeDecided(Item) :-
    secdeva_craScope(Item, "outOfScope", _).

secdeva_craScopeDecided(Item) :-
    secdeva_craScope(Item, "inScope", _).

secdeva_craScope(Item, "toAnalyse", "Answer the questions about the CRA scope, and record the origin and the delivery model.") :-
    secdeva_portfolioItem(Item),
    not secdeva_craScopeDecided(Item).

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

policyCheckFailure(
    Item, "Product portfolio", "The CRA scope is not analysed",
    "Answer the questions about the CRA scope: product with digital elements, exclusion by Article 2, and the EU market.",
    "secdeva/fieldTypes/craProductWithDigitalElements") :-
        secdeva_portfolioItem(Item),
        field(Item, "secdeva/fieldTypes/deliveryModel", _),
        secdeva_craQuestionOpen(Item).

policyCheckFailure(
    Item, "Product portfolio", "Justification not given for a product out of the CRA scope",
    "Explain why the CRA does not apply to this product.",
    "secdeva/fieldTypes/craScopeJustification") :-
        secdeva_craScope(Item, "outOfScope", _),
        not field(Item, "secdeva/fieldTypes/craScopeJustification", _).

policyCheckFailure(
    Item, "Product portfolio", "CRA product category not given",
    "The CRA applies to this product. Choose its product category. It decides the conformity assessment.",
    "secdeva/fieldTypes/craProductCategory") :-
        secdeva_craScope(Item, "inScope", _),
        not field(Item, "secdeva/fieldTypes/craProductCategory", _).

policyCheckFailure(
    Item, "Product portfolio", "Support period status not given",
    "The CRA applies to this product. Record whether its support period is decided. The answer can also be that the work is in progress or not started.",
    "secdeva/fieldTypes/supportPeriodStatus") :-
        secdeva_craScope(Item, "inScope", _),
        not field(Item, "secdeva/fieldTypes/supportPeriodStatus", _).

policyCheckFailure(
    Item, "Product portfolio", "Number of products not given",
    "This item stands for a product family or a group of products. Record how many products it has.",
    "secdeva/fieldTypes/productCount") :-
        secdeva_portfolioItem(Item),
        field(Item, "secdeva/fieldTypes/portfolioGranularity", Granularity),
        Granularity != "product",
        not field(Item, "secdeva/fieldTypes/productCount", _).

%
% Products in the solution structure
%
% The product management records the portfolio early. Later, the products of the solution
% structure link to their portfolio item with secdeva/linkTypes/inPortfolioItem. A product
% and its item have the same rules for the supply chain role, so different roles mean that
% the answers of one of them are out of date. A product family can have products with
% different roles, so this is a notification and not a policy check.
%

secdeva_portfolioRoleMismatch(Product, Item, ProductRole, ItemRole) :-
    link(Product, Item, "secdeva/linkTypes/inPortfolioItem"),
    secdeva_portfolioItem(Item),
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
