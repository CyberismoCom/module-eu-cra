%
% Needs attention
%
% These rules find what needs attention in a governance programme (ismsa_newHome). The block
% "Needs attention" of the dashboard (ismsa/reports/homeContent) shows a count and a list
% for each kind. The rules follow the block of secdeva/reports/projectDashboard.
%

% The rules count the same cards as ismsa_homePolicyFailure: the cards that the tree shows, and
% the cards that it hides for the area cards and area pages (ismsa_countedCard in
% ismsa/calculations/activityStatus). So an export that hides the test content leaves it out of all
% the counts.

% ismsa_homeActivityAttention(Home, Control): the activity Control needs attention. Its
% assessment is "notOk", and its assessment explanation says why. An activity whose own policy
% check fails is "notOk" also while its evidence is missing (ismsa_activityOwnFailure in
% ismsa/calculations/internalControl, E20-D30).

ismsa_homeActivityAttention(Home, Control) :-
    ismsa_newHome(Home),
    ismsa_activity(Control),
    ismsa_closestHome(Control, Home),
    ismsa_countedCard(Control),
    field(Control, "base/fieldTypes/assessment", "notOk").

% ismsa_homeOpenIncident(Home, Incident): the incident is not closed.

ismsa_homeOpenIncident(Home, Incident) :-
    ismsa_newHome(Home),
    base_projectCardType(Incident, "ismsa/cardTypes/incident"),
    ismsa_closestHome(Incident, Home),
    ismsa_countedCard(Incident),
    not field(Incident, "workflowStateCategory", "closed").

% ismsa_homeOpenRisk(Home, Risk): the risk is not closed. The tile Risk management and the card Risk management use the
% same open risks (ismsa_homeAreaContent in ismsa/calculations/homeSteps).

ismsa_homeOpenRisk(Home, Risk) :-
    ismsa_newHome(Home),
    ismsa_homeAreaContent(Home, "risks", Risk),
    not field(Risk, "workflowStateCategory", "closed").

% ismsa_homeRiskOverAcceptable(Home, Risk, Level, Acceptable): the risk is open, and its current
% level is over the acceptable risk level of the risk list of the home. The current level is the
% residual risk when the risk has one, and otherwise the initial risk.

ismsa_riskCurrentLevel(Risk, Level) :-
    base_projectCardType(Risk, "ismsa/cardTypes/risk"),
    field(Risk, "ismsa/fieldTypes/riskResidualRisk", Level).

ismsa_riskCurrentLevel(Risk, Level) :-
    base_projectCardType(Risk, "ismsa/cardTypes/risk"),
    not field(Risk, "ismsa/fieldTypes/riskResidualRisk", _),
    field(Risk, "ismsa/fieldTypes/riskInitialRisk", Level).

ismsa_homeRiskOverAcceptable(Home, Risk, Level, Acceptable) :-
    ismsa_homeOpenRisk(Home, Risk),
    ismsa_riskCurrentLevel(Risk, Level),
    base_projectCardType(Register, "ismsa/cardTypes/riskRegister"),
    ismsa_closestHome(Register, Home),
    field(Register, "ismsa/fieldTypes/acceptableRiskLevel", Acceptable),
    ismsa_riskLessThan(Acceptable, Level).

% ismsa_homeRiskUnassessed(Home, Risk): the risk is open, and it has neither an initial nor a
% residual risk level. Without this, a programme whose risks are all unassessed would show that no
% risks are over the acceptable level (2026-12-21, review of Suvi).

ismsa_homeRiskUnassessed(Home, Risk) :-
    ismsa_homeOpenRisk(Home, Risk),
    not ismsa_riskCurrentLevel(Risk, _).

% ismsa_homePolicyFailure(Home, Card, Category, Title, Message): a policy check of the card
% fails. A card can have several failures with the same title and other messages. The cards that
% the tree hides for the area cards and area pages are counted (ismsa_countedCard in
% ismsa/calculations/activityStatus). Other hidden cards are not.

ismsa_homePolicyFailure(Home, Card, Category, Title, Message) :-
    ismsa_newHome(Home),
    base_policyCheckFailure(Card, Category, Title, Message),
    ismsa_closestHome(Card, Home),
    ismsa_countedCard(Card).

% ismsa_homeReviewDue(Home, Review, Control, Days, Period): the review counts for the activity
% Control, and its review period has passed. Days is the number of days since the review. As in
% the policy check "All linked reviews have expired" (ismsa/calculations/internalControl), only
% an activity in the state "Needed" counts, and only when all its counted reviews have expired.
% An activity with a review that is still valid (ismsa_homeValidReview) has no due review.

ismsa_homeReviewDue(Home, Review, Control, Days, Period) :-
    ismsa_newHome(Home),
    ismsa_activity(Control),
    field(Control, "workflowState", "Needed"),
    ismsa_closestHome(Control, Home),
    ismsa_countedCard(Control),
    ismsa_internalControlCountedEvidence(Control, Review),
    base_projectCardType(Review, "base/cardTypes/review"),
    ismsa_countedCard(Review),
    field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
    field(Review, "base/fieldTypes/reviewPeriod", Period),
    Days = @daysSince(LastReviewed),
    Days > Period,
    not ismsa_homeValidReview(Control).

ismsa_homeValidReview(Control) :-
    ismsa_activity(Control),
    ismsa_internalControlCountedEvidence(Control, Review),
    base_projectCardType(Review, "base/cardTypes/review"),
    ismsa_countedCard(Review),
    field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
    field(Review, "base/fieldTypes/reviewPeriod", Period),
    @daysSince(LastReviewed) <= Period.
