ismsa_asset(Card) :- ismsa_asset(Card, _).

ismsa_asset(Card, "Asset") :-
    base_projectCardType(Card, "ismsa/cardTypes/asset").

ismsa_asset(Card, "Information system") :-
    base_projectCardType(Card, "ismsa/cardTypes/assetInformationSystem").

ismsa_asset(Card, "Data asset") :-
    base_projectCardType(Card, "ismsa/cardTypes/assetData").

ismsa_asset(Card, "Device") :-
    base_projectCardType(Card, "ismsa/cardTypes/assetDevice").

ismsa_asset(Card, "Supplier") :-
    base_projectCardType(Card, "ismsa/cardTypes/assetSupplier").

% AI assets are in ismsa/calculations/aiAssetControl.

ismsa_asset(Card, "AI asset") :-
    ismsa_aiAsset(Card).

% Criticality and risk evaluation needed are mandatory for all assets
% Risk evaluation needed can be a calculated field
policyCheckFailure(Asset, "ISMS", "'Overall asset criticality' is a required field", "'Overall asset criticality' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetCriticalityForOperations") :-
    ismsa_asset(Asset),
    not ismsa_disableAssetControl(Asset),
    not field(Asset, "ismsa/fieldTypes/assetCriticalityForOperations", _).

policyCheckFailure(Asset, "ISMS", "'Risk evaluation needed' is a required field", "'Risk evaluation needed' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetRiskEvaluationNeeded") :-
    ismsa_asset(Asset),
    not ismsa_disableAssetControl(Asset),
    not field(Asset, "ismsa/fieldTypes/assetRiskEvaluationNeeded", _),
    base_projectCardType(Asset, CardType),
    not calculatedField(CardType, "ismsa/fieldTypes/assetRiskEvaluationNeeded").

% Access control, backup(s), security updates and logging & monitoring are mandatory for information systems
policyCheckFailure(Asset, "ISMS", "'Access control' is a required field", "'Access control' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetAccessControl") :-
    base_projectCardType(Asset, "ismsa/cardTypes/assetInformationSystem"),
    not ismsa_disableAssetControl(Asset),
    not field(Asset, "ismsa/fieldTypes/assetAccessControl", _).

policyCheckFailure(Asset, "ISMS", "'Security updates' is a required field", "'Security updates' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetUpdates") :-
    base_projectCardType(Asset, "ismsa/cardTypes/assetInformationSystem"),
    not ismsa_disableAssetControl(Asset),
    not field(Asset, "ismsa/fieldTypes/assetUpdates", _).

policyCheckFailure(Asset, "ISMS", "'Backups' is a required field", "'Backups' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetBackups") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetInformationSystem"),
    not field(Asset, "ismsa/fieldTypes/assetBackups", _).

policyCheckFailure(Asset, "ISMS", "'Logging and monitoring' is a required field", "'Logging and monitoring' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetLoggingAndMonitoring") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetInformationSystem"),
    not field(Asset, "ismsa/fieldTypes/assetLoggingAndMonitoring", _).

% Integrity, availability, data categories and location are mandatory for data assets
policyCheckFailure(Asset, "ISMS", "'Criticality of integrity' is a required field", "'Criticality of integrity' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetIntegrity") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetData"),
    not field(Asset, "ismsa/fieldTypes/assetIntegrity", _).

policyCheckFailure(Asset, "ISMS", "'Criticality of availability' is a required field", "'Criticality of availability' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetAvailability") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetData"),
    not field(Asset, "ismsa/fieldTypes/assetAvailability", _).

% 'Data categories' replaces the deprecated field 'Contains personal information'. A data
% asset that has a value in the deprecated field still passes the check.
policyCheckFailure(Asset, "ISMS", "'Data categories' is a required field", "'Data categories' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/dataCategories") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetData"),
    not field(Asset, "ismsa/fieldTypes/dataCategories", _),
    not field(Asset, "ismsa/fieldTypes/assetPersonalInformation", _).

policyCheckFailure(Asset, "ISMS", "'Location' is a required field", "'Location' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetLocation") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetData"),
    not field(Asset, "ismsa/fieldTypes/assetLocation", _).

% Access control, backup(s) and security updates are mandatory for devices
policyCheckFailure(Asset, "ISMS", "'Access control' is a required field", "'Access control' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetAccessControl") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetDevice"),
    not field(Asset, "ismsa/fieldTypes/assetAccessControl", _).

policyCheckFailure(Asset, "ISMS", "'Backups' is a required field", "'Backups' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetBackups") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetDevice"),
    not field(Asset, "ismsa/fieldTypes/assetBackups", _).

policyCheckFailure(Asset, "ISMS", "'Security updates' is a required field", "'Security updates' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetUpdates") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetDevice"),
    not field(Asset, "ismsa/fieldTypes/assetUpdates", _).

% Provided service and contact details are mandatory for suppliers
policyCheckFailure(Asset, "ISMS", "'Provided services' is a required field", "'Provided services' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetProvidedServices") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetSupplier"),
    not field(Asset, "ismsa/fieldTypes/assetProvidedServices", _).

policyCheckFailure(Asset, "ISMS", "'Contact details' is a required field", "'Contact details' has not been defined for this asset. Set this field.", "ismsa/fieldTypes/assetContactDetails") :-
    not ismsa_disableAssetControl(Asset),
    base_projectCardType(Asset, "ismsa/cardTypes/assetSupplier"),
    not field(Asset, "ismsa/fieldTypes/assetContactDetails", _).

transitionDenied(Asset, "Activate", "Nominate owner before activating" ):-
    ismsa_asset(Asset),
    not ismsa_disableAssetControl(Asset),
    not field(Asset, "base/fieldTypes/owner", _).

% At least one risk needs to be linked, if risk evaluation is needed
policyCheckFailure(Asset, "ISMS", "Risks must be reported if risk evaluation is needed", "Risk evaluation is needed for this asset, but no risks have been reported. Link this asset to one or more risks.") :-
    ismsa_asset(Asset),
    not ismsa_disableAssetControl(Asset),
    field(Asset, "ismsa/fieldTypes/assetRiskEvaluationNeeded", "yes"),
    not link(Asset, _, "ismsa/linkTypes/presentsRisk").
