%
% Portfolio items
%
% A portfolio item (secdeva/cardTypes/portfolioItem) stands for one product, a product family,
% or a group of products in the product portfolio of the organisation. It is a lightweight
% card, not a development project. When the product needs development work, the item links
% to its development project with secdeva/linkTypes/developedIn.
%
% The item has the CRA scoping questions directly (E9-D9, 2026-11-23). The register that holds
% the items, and the control that uses them, come from other modules, for example eucra.
%

secdeva_portfolioItem(Item) :-
    base_projectCardType(Item, "secdeva/cardTypes/portfolioItem").

%
% The supply chain role
%
% A portfolio item has no origin field. Its delivery model alone decides the role, with the
% same reasons as for a product (see secdeva/calculations/product). The rules there turn
% secdeva_derivedRole/3 into the calculated fields.
%

secdeva_portfolioRoleForDelivery("weDevelopAndDeliver", "manufacturer",
    "We develop this product ourselves and place it on the market, which makes us its manufacturer.").

secdeva_portfolioRoleForDelivery(Delivery, Role, Reason) :-
    secdeva_roleForDelivery(Delivery, Role, Reason).

secdeva_portfolioRoleForDelivery(Delivery, "none", Reason) :-
    secdeva_notPlacedOnMarketReason(Delivery, Reason).

secdeva_derivedRole(Item, Role, Reason) :-
    secdeva_portfolioItem(Item),
    field(Item, "secdeva/fieldTypes/deliveryModel", Delivery),
    secdeva_portfolioRoleForDelivery(Delivery, Role, Reason).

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

secdeva_craScope(Item, "toAnalyse", "Answer the questions about the CRA scope, and record the delivery model.") :-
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
    Item, "Product portfolio", "Delivery model is a required field",
    "Record what we do with this product. The supply chain role is derived from it.",
    "secdeva/fieldTypes/deliveryModel") :-
        secdeva_portfolioItem(Item),
        not field(Item, "secdeva/fieldTypes/deliveryModel", _).

policyCheckFailure(
    Item, "Product portfolio", "The CRA scope is not analysed",
    "Answer the questions about the CRA scope: product with digital elements, exclusion by Article 2, and the EU market.",
    "secdeva/fieldTypes/craProductWithDigitalElements") :-
        secdeva_portfolioItem(Item),
        field(Item, "secdeva/fieldTypes/deliveryModel", _),
        secdeva_craScope(Item, "toAnalyse", _).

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
    Item, "Product portfolio", "Number of products not given",
    "This item stands for a product family or a group of products. Record how many products it has.",
    "secdeva/fieldTypes/productCount") :-
        secdeva_portfolioItem(Item),
        field(Item, "secdeva/fieldTypes/portfolioGranularity", Granularity),
        Granularity != "product",
        not field(Item, "secdeva/fieldTypes/productCount", _).

policyCheckFailure(
    Item, "Product portfolio", "Justification not given for an overridden supply chain role",
    "The supply chain role has been set by hand, so the derived justification no longer describes it. Explain the role by overriding the supply chain role justification field.",
    "secdeva/fieldTypes/supplyChainRoleJustification") :-
        secdeva_portfolioItem(Item),
        fieldOverride(Item, "secdeva/fieldTypes/supplyChainRole", _),
        not fieldOverride(Item, "secdeva/fieldTypes/supplyChainRoleJustification", _).
