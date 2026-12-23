% The solution structure records what the solution is made of. Relationships between
% products are links, never parent and child cards: product composition is a graph,
% and a component that belongs to two products cannot have two parents.

% The link types that compose products, and how each of them reads in a report. A product
% also carries links that are not composition at all, such as implements and relates to,
% so everything below works from this table rather than from link/3 directly.
%
% A relationship reads differently from each end. The relationship label describes the
% part ("optional add-on of X"); the part label names what the part *is*, for tables that
% list what a product is made of. Both sit on one row, so a link type cannot be given the
% one and not the other and quietly lose its label in a report.

secdeva_compositionLink("secdeva/linkTypes/defaultComponentOf", "defaultComponentOf",
    "built-in component of", "built-in component").
secdeva_compositionLink("secdeva/linkTypes/externalComponentOf", "externalComponentOf",
    "external dependency of", "external dependency").
secdeva_compositionLink("secdeva/linkTypes/installedOn", "installedOn",
    "installed on", "installed on this product").
secdeva_compositionLink("secdeva/linkTypes/installedWith", "installedWith",
    "installed alongside", "bundled alongside").
secdeva_compositionLink("secdeva/linkTypes/optionalComponentOf", "optionalComponentOf",
    "optional add-on of", "optional add-on").

% secdeva_csafRelationship(Component, Product, Kind, Label) means that Component relates
% to Product in the way named by Kind. It and secdeva_csafPartLabel are what the reports
% read.

secdeva_csafRelationship(A, B, Kind, Label) :-
    secdeva_compositionLink(LinkType, Kind, Label, _),
    link(A, B, LinkType).

secdeva_csafPartLabel(Kind, PartLabel) :-
    secdeva_compositionLink(_, Kind, _, PartLabel).

%
% The planned supply chain role
%

% The role rules apply to the products of the solution structure and to the portfolio items
% (secdeva/calculations/portfolioItem). Both have the origin and the delivery model, so
% they get the same role from the same answers.
%
% secdeva_supplyChainRoleCard(Card, Category): a card that the role rules apply to, with the
% category of its policy checks.
% secdeva_supplyChainRoleRequired(Card): a card that must have the origin and the delivery
% model: a product only after its initial state, a portfolio item at once.

secdeva_supplyChainRoleCard(P, "Solution structure") :- base_projectCardType(P, "secdeva/cardTypes/product").

secdeva_supplyChainRoleRequired(P) :-
    base_projectCardType(P, "secdeva/cardTypes/product"),
    not field(P, "workflowStateCategory", "initial").

% A third-party product that is not absorbed into one of our own products, and so stands
% in the supply chain in its own right. Its delivery model decides which role that is.
% Being a built-in component is the one relationship that settles the question by itself,
% because the product containing it answers for it.

secdeva_distinctThirdPartyProduct(P) :-
    secdeva_supplyChainRoleCard(P, _),
    field(P, "secdeva/fieldTypes/productOrigin", Origin),
    Origin != "own",
    not link(P, _, "secdeva/linkTypes/defaultComponentOf").

% Each delivery model that places the product on the market names the role it produces
% and the reason for it.

secdeva_roleForDelivery("weDeliver", "distributor",
    "We deliver a product that is already available on the market, which makes us its distributor.").
secdeva_roleForDelivery("weImportAndDeliver", "importer",
    "We are the first to place this product on the market, from a manufacturer established outside it, which makes us its importer.").
secdeva_roleForDelivery("weRebrandAndDeliver", "manufacturer",
    "We place this product on the market under our own name, or substantially modified, which makes us its manufacturer.").

% Delivery models under which the product is never placed on the market, so no supply
% chain role arises. weOperateAsService and weConsumeAsService differ in who runs the
% software, which matters a great deal for security management but does not change
% whether the product is placed on the market.

secdeva_notPlacedOnMarketReason("customerProvides",
    "The customer provides this product. We depend on it but never place it on the market, so no supply chain role arises.").
secdeva_notPlacedOnMarketReason("weOperateAsService",
    "We run this product ourselves to operate a service rather than shipping it to anyone, so it is not placed on the market and no supply chain role arises.").
secdeva_notPlacedOnMarketReason("weConsumeAsService",
    "A third party operates this product and we use it over the network. We never run or ship it, so it is not placed on the market and no supply chain role arises.").

% Developing a product ourselves makes us its manufacturer only if we actually place it
% on the market. A service we host is not placed on the market and carries no supply
% chain role. The role follows from the delivery model, so an own product with none
% recorded has no role yet, and the policy check below asks for one.

secdeva_ownProductNotPlacedOnMarket(P) :-
    secdeva_supplyChainRoleCard(P, _),
    field(P, "secdeva/fieldTypes/productOrigin", "own"),
    field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
    secdeva_notPlacedOnMarketReason(Delivery, _).

% secdeva_derivedRole(P, Role, Reason) pairs every derived role with the reason for it, so
% that the role and the justification shown beside it can never drift apart.

secdeva_derivedRole(P, Role, Reason) :-
    secdeva_distinctThirdPartyProduct(P),
    field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
    secdeva_roleForDelivery(Delivery, Role, Reason).

secdeva_derivedRole(P, "manufacturer",
    "We develop this product ourselves and place it on the market, which makes us its manufacturer.") :-
        secdeva_supplyChainRoleCard(P, _),
        field(P, "secdeva/fieldTypes/productOrigin", "own"),
        field(P, "secdeva/fieldTypes/deliveryModel", _),
        not secdeva_ownProductNotPlacedOnMarket(P).

secdeva_derivedRole(P, "none", Reason) :-
    secdeva_ownProductNotPlacedOnMarket(P),
    field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
    secdeva_notPlacedOnMarketReason(Delivery, Reason).

secdeva_derivedRole(P, "integratedComponent",
    "This third-party component is built into one of our own products, so our manufacturer obligations for that product cover it and no separate supply chain role arises.") :-
        base_projectCardType(P, "secdeva/cardTypes/product"),
        field(P, "secdeva/fieldTypes/productOrigin", Origin),
        Origin != "own",
        link(P, _, "secdeva/linkTypes/defaultComponentOf").

% The same product under a delivery model that never places it on the market.

secdeva_derivedRole(P, "none", Reason) :-
    secdeva_distinctThirdPartyProduct(P),
    field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
    secdeva_notPlacedOnMarketReason(Delivery, Reason).

% Emitted as fieldCalculated rather than field, so that the runtime drops ours the moment
% the user sets either one by hand. It also ignores a fieldCalculated for a field the card
% type does not declare calculated, so there is nothing to check before emitting.

fieldCalculated(P, "secdeva/fieldTypes/supplyChainRole", Role) :-
    secdeva_derivedRole(P, Role, _).

fieldCalculated(P, "secdeva/fieldTypes/supplyChainRoleJustification", Reason) :-
    secdeva_derivedRole(P, _, Reason).

% Which group a product belongs to follows from its origin field, not from where the
% card happens to sit in the tree. The grouping cards are browsing containers and a
% target for the create buttons; they are not what decides anything.

secdeva_productGroup(Product, "secdeva_group_own-products") :-
    base_projectCardType(Product, "secdeva/cardTypes/product"),
    field(Product, "secdeva/fieldTypes/productOrigin", "own").

secdeva_productGroup(Product, "secdeva_group_third-party-products") :-
    base_projectCardType(Product, "secdeva/cardTypes/product"),
    field(Product, "secdeva/fieldTypes/productOrigin", Origin),
    Origin != "own".

%
% Policy checks
%

policyCheckFailure(
    P, Category, "Origin is a required field",
    "Record whether this is an own product or a third-party product.",
    "secdeva/fieldTypes/productOrigin") :-
        secdeva_supplyChainRoleRequired(P),
        secdeva_supplyChainRoleCard(P, Category),
        not field(P, "secdeva/fieldTypes/productOrigin", _).

policyCheckFailure(
    P, Category, "Delivery model is a required field",
    "Record what we do with this product, including who is responsible for operating it. The planned supply chain role is derived from it.",
    "secdeva/fieldTypes/deliveryModel") :-
        secdeva_supplyChainRoleRequired(P),
        secdeva_supplyChainRoleCard(P, Category),
        not field(P, "secdeva/fieldTypes/deliveryModel", _).

% A safety net for the rules drifting apart from the delivery model enum. Every branch
% above is expected to leave the product with a role, so this should never fire; if a
% delivery model is added to the enum and nobody classifies it, it fires on the first
% card that uses it rather than leaving the role silently blank.
%
% weDevelopAndDeliver is excluded because it decides the role on its own for an own
% product, and on any other product the origin it requires is reported below, so
% including it here would report the same problem twice. It is the one exclusion there
% should ever be: anything else left out is a delivery model this check exists to catch.

policyCheckFailure(
    P, Category,
    "No supply chain role could be derived",
    "The origin and the delivery model are both recorded, but no supply chain role follows from them, which means the rules do not cover this combination. Set the planned supply chain role by hand and explain it in the justification, and report this as a defect in the secure development module.",
    "secdeva/fieldTypes/supplyChainRole") :-
        secdeva_supplyChainRoleRequired(P),
        secdeva_supplyChainRoleCard(P, Category),
        field(P, "secdeva/fieldTypes/productOrigin", _),
        field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
        Delivery != "weDevelopAndDeliver",
        not field(P, "secdeva/fieldTypes/supplyChainRole", _).

policyCheckFailure(
    P, Category,
    "Justification not given for an overridden supply chain role",
    "The supply chain role has been set by hand, so the derived justification no longer describes it. Explain the role by overriding the supply chain role justification field.",
    "secdeva/fieldTypes/supplyChainRoleJustification") :-
        secdeva_supplyChainRoleCard(P, Category),
        fieldOverride(P, "secdeva/fieldTypes/supplyChainRole", _),
        not fieldOverride(P, "secdeva/fieldTypes/supplyChainRoleJustification", _).

%
% Policy checks: the delivery model and the product relationships must agree
%

% A product that we never hold as an artefact cannot be packaged into our delivery. The
% customer's own copy and a service that someone else operates are both outside our
% hands, so neither can be built into a product we ship or bundled alongside one.
% weOperateAsService is deliberately absent: we do run that software, we just never ship it.

secdeva_neverInOurHands("customerProvides").
secdeva_neverInOurHands("weConsumeAsService").

secdeva_packagedRelationship("defaultComponentOf", "a built-in component of another product").
secdeva_packagedRelationship("installedWith", "bundled alongside another product").

policyCheckFailure(
    A, "Solution structure",
    "The delivery model contradicts a product relationship",
    @concatenate(
        "This product is recorded as ", RelationText,
        ", which means we ship it, but its delivery model says \"", Display,
        "\". Correct the delivery model, or record the relationship as an external dependency instead."),
    "secdeva/fieldTypes/deliveryModel") :-
        base_projectCardType(A, "secdeva/cardTypes/product"),
        secdeva_csafRelationship(A, _, Kind, _),
        secdeva_packagedRelationship(Kind, RelationText),
        field(A, "secdeva/fieldTypes/deliveryModel", Delivery),
        secdeva_neverInOurHands(Delivery),
        field(("secdeva/fieldTypes/deliveryModel", Delivery), "enumDisplayValue", Display).

% A service that a third party operates is not installed by us onto anything. The reverse
% is the ordinary platform-as-a-service case and must not be flagged: our own product
% installed on a platform that somebody else runs is exactly right.

policyCheckFailure(
    A, "Solution structure",
    "A service we consume cannot be installed on a platform",
    "This product is recorded as installed on another product, but a third party operates it and we only use it over the network. Record it as an external dependency, or reverse the platform relationship.",
    "secdeva/fieldTypes/deliveryModel") :-
        base_projectCardType(A, "secdeva/cardTypes/product"),
        link(A, _, "secdeva/linkTypes/installedOn"),
        field(A, "secdeva/fieldTypes/deliveryModel", "weConsumeAsService").

% Three delivery models describe something that can only be done to one kind of product,
% so each of them requires a particular origin and names the mismatch in its own words.
% Every row carries its own title and message rather than composing either from the enum
% display values, which are only emitted where somebody has filled them in and would take
% the whole check down with them if one were missing.

secdeva_deliveryModelRequiresOrigin("weDevelopAndDeliver", "own",
    "Only an own product can be developed by us",
    "The delivery model says we develop this product and place it on the market, but its origin says it comes from a third party. Correct the origin, or choose the delivery model that describes what we do with it.").
secdeva_deliveryModelRequiresOrigin("weImportAndDeliver", "thirdParty",
    "Only a third-party product can be imported by us",
    "The delivery model says we bring this product into the market from a manufacturer established outside it, but its origin says it is our own product, and we are its manufacturer ourselves. Correct the origin, or choose the delivery model that describes what we do with it.").
secdeva_deliveryModelRequiresOrigin("weRebrandAndDeliver", "thirdParty",
    "Only a third-party product can be rebranded by us",
    "The delivery model says we place this product on the market under our own name or substantially modified, which is what makes us the manufacturer of a product somebody else made, but its origin says it is already our own. Correct the origin, or choose the delivery model that describes what we do with it.").

policyCheckFailure(
    P, Category,
    Title,
    Message,
    "secdeva/fieldTypes/deliveryModel") :-
        secdeva_supplyChainRoleCard(P, Category),
        field(P, "secdeva/fieldTypes/deliveryModel", Delivery),
        secdeva_deliveryModelRequiresOrigin(Delivery, Required, Title, Message),
        field(P, "secdeva/fieldTypes/productOrigin", Origin),
        Origin != Required.

% Products are assets of the project.

ismsa_asset(P, "Product") :- base_projectCardType(P, "secdeva/cardTypes/product").
ismsa_disableAssetControl(P) :- base_projectCardType(P, "secdeva/cardTypes/product").
