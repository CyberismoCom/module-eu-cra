ismsa_riskLessThan("veryLow", "low").
ismsa_riskLessThan("veryLow", "moderate").
ismsa_riskLessThan("veryLow", "high").
ismsa_riskLessThan("veryLow", "veryHigh").
ismsa_riskLessThan("low", "moderate").
ismsa_riskLessThan("low", "high").
ismsa_riskLessThan("low", "veryHigh").
ismsa_riskLessThan("moderate", "high").
ismsa_riskLessThan("moderate", "veryHigh").
ismsa_riskLessThan("high", "veryHigh").

transitionDenied(Card, "Complete analysis", "Fill in the owner for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "base/fieldTypes/owner", _).

transitionDenied(Card, "Complete analysis", "Fill the information classification for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "base/fieldTypes/informationClassification", _).

policyCheckFailure(Card, "ISMS", "'Initial likelihood' is a required field", "'Initial likelihood' has not been defined for this risk. Set this field.", "ismsa/fieldTypes/riskInitialLikelihood") :-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskInitialLikelihood", _).

transitionDenied(Card, "Complete analysis", "Fill in the initial likelihood for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskInitialLikelihood", _).

policyCheckFailure(Card, "ISMS", "'Initial impact' is a required field", "'Initial impact' has not been defined for this risk. Set this field.", "ismsa/fieldTypes/riskInitialImpact") :-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskInitialImpact", _).

transitionDenied(Card, "Complete analysis", "Fill in the initial impact for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskInitialImpact", _).

transitionDenied(Card, "Complete analysis", "Fill in the initial risk level for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskInitialRisk", _).

policyCheckFailure(Card, "ISMS", "Mitigation strategy is a required field", "Mitigation strategy has not been defined for this risk. Set this field.", "ismsa/fieldTypes/riskMitigationStrategy") :-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskMitigationStrategy", _).

transitionDenied(Card, "Complete analysis", "Fill in the risk mitigation strategy for this risk before completing analysis" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskMitigationStrategy", _).

notification(Card, "ISMS", "Progress mismatch", "You have analysed the risk, but not started the progress. Progress risk by pressing complete analysis.") :-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    field(Card, "ismsa/fieldTypes/riskInitialLikelihood", _),
    field(Card, "ismsa/fieldTypes/riskInitialImpact", _),
    field(Card, "ismsa/fieldTypes/riskMitigationStrategy", _),
    field(Card, "workflowState", "Open").

policyCheckFailure(Card, "ISMS", "Controls must be identified unless risk level is acceptable",
    "Controls have not been identified, even though the initial risk level is not acceptable. Link this risk to control(s)/task(s) using the 'is mitigated by' link type.") :-
    ismsa_closestHome(Card, Home),
    ismsa_closestHome(RiskRegister,Home),
    base_projectCardType(RiskRegister, "ismsa/cardTypes/riskRegister"),
    field(RiskRegister, "ismsa/fieldTypes/acceptableRiskLevel", AcceptableRiskLevel),
    field(Card, "workflowStateCategory", "active"),
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    field(Card, "ismsa/fieldTypes/riskInitialRisk", InitialRisk),
    ismsa_riskLessThan(AcceptableRiskLevel, InitialRisk),
    not link(_, Card, "ismsa/linkTypes/mitigates").

policyCheckFailure(Card, "ISMS", "Lowering residual risk requires that controls have been identified",
    "The residual risk level is lower than the initial risk level, even though controls have not been identified. Link this risk to control(s)/task(s) using the 'is mitigated by' link type.") :-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    field(Card, "ismsa/fieldTypes/riskInitialRisk", InitialRisk),
    field(Card, "ismsa/fieldTypes/riskResidualRisk", ResidualRisk),
    ismsa_riskLessThan(ResidualRisk, InitialRisk),
    not link(_, Card, "ismsa/linkTypes/mitigates").

policyCheckFailure(Card, "ISMS", "Risks can only be accepted if the risk level is acceptable",
    "This risk has been accepted, even though initial risk is higher than the acceptable risk level and residual risk level has not been assigned. Reopen the risk and implement more controls to lower the residual risk.") :-
    ismsa_closestHome(Card, Home),
    ismsa_closestHome(RiskRegister, Home),
    base_projectCardType(RiskRegister, "ismsa/cardTypes/riskRegister"),
    field(Card, "workflowState", "Closed as accepted"),
    field(RiskRegister, "ismsa/fieldTypes/acceptableRiskLevel", AcceptableRiskLevel),
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    field(Card, "ismsa/fieldTypes/riskInitialRisk", InitialRisk),
    not field(Card, "ismsa/fieldTypes/riskResidualRisk", _),
    ismsa_riskLessThan(AcceptableRiskLevel, InitialRisk).

policyCheckFailure(Card, "ISMS", "Risks can only be accepted if the risk level is acceptable",
    "This risk has been accepted, even though the residual risk is higher than the acceptable risk level. Implement more controls to lower the residual risk or change the risk to the status 'Needs monitoring'.") :-
    ismsa_closestHome(Card, Home),
    ismsa_closestHome(RiskRegister, Home),
    base_projectCardType(RiskRegister, "ismsa/cardTypes/riskRegister"),
    field(Card, "workflowState", "Closed as accepted"),
    field(RiskRegister, "ismsa/fieldTypes/acceptableRiskLevel", AcceptableRiskLevel),
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    field(Card, "ismsa/fieldTypes/riskResidualRisk", ResidualRisk),
    ismsa_riskLessThan(AcceptableRiskLevel, ResidualRisk).

transitionDenied(Card, "Complete treatment", "Fill Residual likelihood, impact and risk level for this risk before completing treatment" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualLikelihood", _).

transitionDenied(Card, "Complete treatment", "Fill Residual likelihood, impact and risk level for this risk before completing treatment" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualImpact", _).

transitionDenied(Card, "Complete treatment", "Fill Residual likelihood, impact and risk level for this risk before completing treatment" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualRisk", _).

transitionDenied(Card, "Accept residual risk", "Fill Residual likelihood, impact and risk level for this risk before accepting residual risk" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualLikelihood", _).

transitionDenied(Card, "Accept residual risk", "Fill Residual likelihood, impact and risk level for this risk before accepting residual risk" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualImpact", _).

transitionDenied(Card, "Accept residual risk", "Fill Residual likelihood, impact and risk level for this risk before accepting residual risk" ):-
    base_projectCardType(Card, "ismsa/cardTypes/risk"),
    not field(Card, "ismsa/fieldTypes/riskResidualRisk", _).