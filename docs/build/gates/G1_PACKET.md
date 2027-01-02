charter: v2

# Gate packet — G1 Containment

| Field | Value |
|---|---|
| Gate | G1 |
| Phase | P1 |
| Date | 2027-01-02 |
| Recommendation | GO-WITH-CONDITIONS |

## RTM coverage delta
| Status | Before | After |
|---|---|---|
| Verified-Done | 0 | 41 |
| Blocked-External | 0 | 3 |
| Waived-by-Tope | 0 | 0 |
| Open | 95 | 51 |

Most open rows are shared with epics or later cards.

## Exit criteria
| Criterion | Measure | Result | Evidence link |
|---|---|---|---|
| Secrets revoked, history purged | P1-001, P1-002 | FAIL, deferred by D24 | `docs/build/DECISIONS.md` |
| Keys out of client | P1-006 | PASS in source, binary scan open | `test/security/no_client_secrets_test.dart` |
| AI gateway | E-P1-AI-GATEWAY | PASS on client, P1-009 unconfirmed | `docs/build/cards/P1/P1-009.yaml` |
| Sockets, auth, economy, payments | Member cards | PASS | `docs/build/cards/P1/` |
| Age gate, minors' social off | E-P1-MINORS | PASS | `test/screens/p1_022_age_policy_test.dart` |
| Content honesty | E-P1-CONTENT-HONESTY | PASS | `docs/build/CONTAINMENT_EVIDENCE.md` |
| Licence swaps | P1-041 | FAIL, MT choice open | `docs/build/cards/P1/P1-041.yaml` |
| Live scheduler check | P1-039 | FAIL, needs EXT-23 | `docs/build/EXTERNAL.md` |

## Tests and evals
Client suite: about 5,520 passing. Backend suites were not available.

## Budget vs actual
Token counts are not exposed. Rows are in `docs/build/LEDGER.csv`.

## Open risks
1. Old credentials remain in git history.
2. `main` has no required secret-scan check.
3. Server-side evidence rests on earlier handoff notes.

## Decisions needed from Tope
1. Revoke exposed keys and purge history. Recommend doing it before any public release.
2. Make the secret scan a required check on `main`. Recommend yes.
3. Confirm P1-009 in `node-backend`.
