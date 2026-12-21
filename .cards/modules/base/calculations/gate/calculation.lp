% Gates for checks in CI/CD pipelines (base/reports/gateCheck).
%
% A gate is a card whose assessment (base/fieldTypes/assessment) is the
% verdict of a check, for example a release card. The module that owns the
% gate calculates its assessment. An explained override of the assessment is
% a waiver. Base calculates no verdict.
%
% base_gateInstance(Gate, Type, Instance): the card Gate is a gate of the
% gate type Type, and CI names it Instance. A gate type has the form of the values of
% base/fieldTypes/identifier: the module prefix, the kind, and a kebab-case
% name, for example "secdeva_gate_release". The instance name is a string,
% for example the version "1.4.0". A gate with two instance names has two
% facts.
%
% base_gateType(Type, Name): the gate type Type has the display name Name,
% for example "Release check". The gate check report names its test suite
% with it. Without it, the report uses the gate type.
%
% base_gateRequiredScope(Gate, Card): the card Card is in the required scope
% of Gate. The gate check report shows the assessment and the policy checks
% of each card in the required scope as test cases. Only the required scope
% can fail the check: a card fails it unless its assessment is OK or Not
% needed. A failed policy check of the card is a skipped case. Rules only add
% cards. Base gives no default scope.
%
% base_gateAdvisoryScope(Gate, Card): the card Card is in the advisory scope
% of Gate: the gate reports it, but it does not fail the check. The gate
% check lists the cards in the advisory scope that are not OK or Not needed,
% apart from the test cases: in Markdown, and in the system-out of the JUnit
% test suite. A card in the required scope is not shown in the advisory
% scope.
%
% A rule for base_gateRequiredScope or base_gateAdvisoryScope must not read
% assessments, policy checks, or notifications. The module calculates the
% gate assessment from the scope,
% so such a rule makes a loop through negation, and the program can have no
% answer.
#defined base_gateInstance/3.
#defined base_gateType/2.
#defined base_gateRequiredScope/2.
#defined base_gateAdvisoryScope/2.
