%
% The latest review decides
%
% A card can have more than one review of the same kind as evidence, for example a
% failed review and the review that was done after the fixes. Only the latest of them
% counts. An earlier review is superseded: it stays as a record and keeps its own
% assessment, but the assessment of the card that it is evidence of does not read it.
%
% The rules are for every card that takes evidence: internal controls, assessed
% compliance requirements, and assessed security requirements.
%
% Only closed reviews take part. A review is closed when it is not a draft and has a
% review date. The latest review is the one with the latest review date. For two reviews
% with the same review date, the time of the last transition decides. Dates and
% timestamps are compared as strings.
%

% ismsa_reviewKind(Review, Kind): two reviews are of the same kind when they have the
% same identifier, or when neither has an identifier.

ismsa_reviewKind(Review, Identifier) :-
  base_projectCardType(Review, "base/cardTypes/review"),
  field(Review, "base/fieldTypes/identifier", Identifier).

ismsa_reviewKind(Review, "") :-
  base_projectCardType(Review, "base/cardTypes/review"),
  not field(Review, "base/fieldTypes/identifier", _).

% ismsa_closedReviewEvidence(Card, Review, Kind, ReviewedAt): Review is a closed review
% that is evidence of Card.

ismsa_closedReviewEvidence(Card, Review, Kind, (LastReviewed, LastTransitioned)) :-
  link(Review, Card, "ismsa/linkTypes/evidences"),
  ismsa_reviewKind(Review, Kind),
  not field(Review, "workflowState", "Draft"),
  field(Review, "base/fieldTypes/lastReviewed", LastReviewed),
  field(Review, "lastTransitioned", LastTransitioned).

% ismsa_supersededReview(Card, Review): a later closed review of the same kind is
% evidence of Card, so Review does not count for Card.

ismsa_supersededReview(Card, Review) :-
  ismsa_closedReviewEvidence(Card, Review, Kind, ReviewedAt),
  ismsa_closedReviewEvidence(Card, _, Kind, LaterReviewedAt),
  LaterReviewedAt > ReviewedAt.
