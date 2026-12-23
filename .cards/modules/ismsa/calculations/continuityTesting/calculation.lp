%
% The continuity tests of the assets (E20-D48)
%
% The field "Continuity testing" of an asset says who tests its business continuity and its
% recovery. The criticality of the asset does not decide it, because a supplier can run and test
% a critical system. A business continuity test or a recovery test links to the assets that it
% tests with "tests" (ismsa/linkTypes/tests), so one exercise can cover several assets.
%
% - "We test": the asset needs a passed test from the last 365 days. Without one, the asset and
%   the activity "Plan business continuity and recovery" of its programme fail a check, so the
%   activity needs attention.
% - "The supplier tests": the supplier security review checks the evidence of the supplier.
% - "Not tested": no check.
% - Empty: an asset with the criticality "high" gets a notification that asks for a decision.
%
% An inactive asset is not in use, so it needs no test and no decision.
%

ismsa_continuityTestReview(Review) :-
    base_projectCardType(Review, "base/cardTypes/review"),
    field(Review, "base/fieldTypes/identifier", ("ismsa_review_recovery-test"; "ismsb_review_business-continuity-test")).

ismsa_assetWithContinuityTesting(Asset) :-
    base_projectCardType(Asset, ("ismsa/cardTypes/asset"; "ismsa/cardTypes/assetDevice";
        "ismsa/cardTypes/assetInformationSystem"; "ismsa/cardTypes/assetSupplier")),
    not field(Asset, "workflowState", "Inactive").

ismsa_assetTestedByUs(Asset) :-
    ismsa_assetWithContinuityTesting(Asset),
    field(Asset, "ismsa/fieldTypes/assetContinuityTesting", "weTest").

ismsa_assetPassedContinuityTest(Asset) :-
    ismsa_assetTestedByUs(Asset),
    link(Review, Asset, "ismsa/linkTypes/tests"),
    ismsa_continuityTestReview(Review),
    field(Review, "workflowState", "Passed"),
    field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
    @daysSince(LastReviewed) <= 365.

ismsa_assetUntested(Asset) :-
    ismsa_assetTestedByUs(Asset),
    not ismsa_assetPassedContinuityTest(Asset).

policyCheckFailure(Asset, "ISMS", "No continuity test",
    "The continuity testing of this asset is \"We test\", and no passed business continuity test or recovery test from the last 365 days is linked to it. Link a test to the asset, or change the field.") :-
    ismsa_assetUntested(Asset).

policyCheckFailure(Activity, "ISMS", "Assets without a continuity test",
    @concatenate("No passed continuity test in the last 365 days: ", Title)) :-
    ismsa_assetUntested(Asset),
    field(Asset, "title", Title),
    ismsa_closestHome(Asset, Home),
    ismsa_closestHome(Activity, Home),
    base_projectCardType(Activity, "ismsa/cardTypes/internalControl"),
    field(Activity, "base/fieldTypes/identifier", "ismsa_control_continuity-and-recovery").

notification(Asset, "ISMS", "Decide the continuity testing",
    "The criticality of this asset for operations is high. Set the field \"Continuity testing\": who tests the business continuity and the recovery of the asset.") :-
    ismsa_assetWithContinuityTesting(Asset),
    field(Asset, "ismsa/fieldTypes/assetCriticalityForOperations", "high"),
    not field(Asset, "ismsa/fieldTypes/assetContinuityTesting", _).
