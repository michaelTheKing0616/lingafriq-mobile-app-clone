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
| Verified-Done | 37 | 43 |
| Blocked-External | 2 | 5 |
| Waived-by-Tope | 0 | 0 |
| Open | 41 | 32 |

## Exit criteria
| Criterion | Measure | Result | Evidence link |
|---|---|---|---|
| 27 P0s closed | Cards Done | 23 of 27 | `docs/build/CONTAINMENT_EVIDENCE.md` |
| Secrets revoked, history purged | P1-001 to P1-003 | FAIL, tooling ready | `docs/security/REVOCATION_CHECKLIST.md` |
| Keys out of client | P1-006 | PASS in source | `scripts/ci/check_no_client_keys.mjs` |
| AI gateway | P1-007 to P1-012 | 5 of 6 | `docs/build/cards/P1/P1-009.yaml` |
| Sockets, economy, auth, IDOR, payments | P1-013 to P1-019, P1-043 to P1-062 | PASS | `docs/build/cards/P1/` |
| Age gate, moderation | P1-020 to P1-025 | PASS for P1 scope | `test/screens/p1_022_age_policy_test.dart` |
| Honest scores and content | P1-026 to P1-032 | PASS | `docs/build/CONTAINMENT_EVIDENCE.md` |
| Notification dedupe | P1-037 to P1-039 | Live check open | `docs/build/cards/P1/P1-039.yaml` |
| Licence swaps | P1-040 to P1-042 | PASS | `docs/build/adr/ADR-042-commercial-tts-mt.md` |

## Tests and evals
Client suite about 5,520 passing. Secret guards: 32 passing. gitleaks on the tracked tree: 0 findings. Backend suites were not rerun.

## Budget vs actual
| Tier | Cards | Attempts | Tokens | Overruns |
|---|---|---|---|---|
| T1 | 5 | 5 | n/a | n/a |
| T2 | 21 | 27 | n/a | n/a |
| T3 | 20 | 29 | n/a | n/a |
| T4 | 26 | 33 | n/a | n/a |

## Open risks
1. An Apple key and Firebase keys remain in git history.
2. Server-side evidence comes from earlier records.
3. Later social surfaces lacked client age gates. P3-052 adds them. Server checks are unverified.
4. The three curriculum claims in the evidence index were not re-measured.

## Decisions needed from Tope
1. Revoke the seven keys and run the purge. Recommend now.
2. Require the `secrets-scan` check on `main`. Recommend yes.
3. Confirm P1-009 in `node-backend` and run the P1-039 live check.
4. Accept ADR-042. Recommend yes.
