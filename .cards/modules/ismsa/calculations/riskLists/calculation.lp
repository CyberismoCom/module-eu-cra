%
% The list in which the button of an asset creates a risk (E20-D61)
%
% A risk belongs to the Risks list, and not under its asset, so that the area card Risk management
% shows the risk and counts its failed checks. The button of the asset (ismsa/reports/createAssetRisk)
% creates the risk in the list of the kind of the asset, and links it to the asset.
%
% ismsa_riskListOfAssetType(CardType, ListIdentifier): the list for the risks of the assets of the
% card type. Another module can add facts for its own card types of assets. A generic asset is not
% here, because it can be a primary or a supporting asset.
%

ismsa_riskListOfAssetType("ismsa/cardTypes/assetData", "ismsa_register_data-asset-risks").
ismsa_riskListOfAssetType("ismsa/cardTypes/assetInformationSystem", "ismsa_register_information-system-risks").
ismsa_riskListOfAssetType("ismsa/cardTypes/assetDevice", "ismsa_register_device-risks").
ismsa_riskListOfAssetType("ismsa/cardTypes/assetSupplier", "ismsa_register_supplier-risks").
ismsa_riskListOfAssetType("ismsa/cardTypes/aiAsset", "ismsa_register_ai-tool-risks").

% ismsa_assetUnderSupporting(Asset): the asset is in the list "Supporting assets" or in a list under it

ismsa_assetUnderSupporting(Asset) :-
    ismsa_asset(Asset),
    ancestor(Asset, List),
    field(List, "base/fieldTypes/identifier", "ismsa_register_supporting-assets").

% ismsa_assetRiskListIdentifier(Asset, Level, ListIdentifier): the lists that can hold the risks of
% the asset. The lowest level that the programme has is used:
%
% 0. the list of the kind of the asset
% 1. the list "Supporting asset risks", for a supporting asset. For example, a programme can have no
%    list for the risks of the AI tools.
% 2. the Risks list. The lists of a programme made before version 1.17.0 have no identifiers.

ismsa_assetRiskListIdentifier(Asset, 0, Identifier) :-
    ismsa_asset(Asset),
    base_projectCardType(Asset, CardType),
    ismsa_riskListOfAssetType(CardType, Identifier).

ismsa_assetRiskListIdentifier(Asset, 0, "ismsa_register_primary-asset-risks") :-
    base_projectCardType(Asset, "ismsa/cardTypes/asset"),
    not ismsa_assetUnderSupporting(Asset).

ismsa_assetRiskListIdentifier(Asset, 1, "ismsa_register_supporting-asset-risks") :-
    ismsa_assetUnderSupporting(Asset).

ismsa_assetRiskListIdentifier(Asset, 2, "ismsa_register_risks") :-
    ismsa_asset(Asset).

ismsa_assetRiskListCandidate(Asset, Level, List) :-
    ismsa_assetRiskListIdentifier(Asset, Level, Identifier),
    field(List, "base/fieldTypes/identifier", Identifier),
    ismsa_closestHome(Asset, Home),
    ismsa_closestHome(List, Home).

% ismsa_assetRiskList(Asset, List): the list of the same programme in which the risk is created. If
% a programme has two lists with the same identifier, the first card key is used. An asset without a
% list, for example in a programme without the Risks list, has no fact.

ismsa_assetRiskList(Asset, List) :-
    ismsa_assetRiskListCandidate(Asset, _, _),
    Level = #min { L : ismsa_assetRiskListCandidate(Asset, L, _) },
    List = #min { C : ismsa_assetRiskListCandidate(Asset, Level, C) }.

%
% The list in which the button of a risk creates a control (2026-12-22, review of Suvi)
%
% A control under its risk is easy to forget, and it looks like a control for that risk only. The
% button of a risk (ismsa/reports/riskTreatmentPlan) creates the control in the list "Own controls" of
% the programme, and links it to the risk.
%
% ismsa_ownControlList(Risk, List): the list of the same programme. If a programme has two lists with
% the identifier, the first card key is used. Only a risk in the Risks list of the programme has the
% fact. A risk of a security project, a risk under an asset, and a risk in a programme without the
% list have none, and their button creates the control under the risk.
%

ismsa_ownControlListOfHome(Home, List) :-
    field(List, "base/fieldTypes/identifier", "ismsa_register_own-controls"),
    ismsa_closestHome(List, Home).

ismsa_ownControlList(Risk, List) :-
    base_projectCardType(Risk, "ismsa/cardTypes/risk"),
    ismsa_closestHome(Risk, Home),
    base_projectCardType(Register, "ismsa/cardTypes/riskRegister"),
    ancestor(Risk, Register),
    ismsa_closestHome(Register, Home),
    ismsa_ownControlListOfHome(Home, _),
    List = #min { C : ismsa_ownControlListOfHome(Home, C) }.
