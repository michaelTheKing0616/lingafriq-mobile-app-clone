charter: v2

# ADR-041 — Secrets manager

| Field | Value |
|---|---|
| Status | Accepted (Tope), D27, 2026-10-23 |
| Date | 2027-01-02 |
| Cards | P1-004 |
| RTM ids | EP-§13.1-31 |
| Sources | `ELEVATION.md#§13.1:L1871-L1872` |

## Decision
Doppler holds all server and CI secrets. The backend reads them when `DOPPLER_TOKEN` is set. `.env` files are for local development and tests only.

## Options considered
| Option | Cost | Rotation | CI | Workload Identity |
|---|---|---|---|---|
| Doppler (chosen) | Developer free for 3 users, then $8 per user a month. Team $21 per user a month | Reminders on Developer. Automatic rotation on Team | Config sync to GitHub Actions, CLI | OIDC service account identities on Team |
| 1Password | Business $8.99 per user a month, billed yearly | Manual, or scripted through the CLI | `load-secrets-action` with a service account token | Not documented. Service accounts use a static token |
| GCP Secret Manager | $0.06 per active version a month, $0.03 per 10,000 reads | Schedule sends a Pub/Sub message. We write the rotation code | GitHub Action with Google auth | Native Workload Identity Federation |

Prices are from vendor pages checked in November and December 2026.

## Consequences
- Tope creates the Doppler project and a service token. Until then production keeps its process environment (D27).
- The free plan needs a static token and manual rotation. `docs/security/ROTATION_CALENDAR.md` covers that.
- Move to Team before more than three people need access, or when CI should drop static tokens.

## Verification
`test/security/test_adr_041.py` checks this record. `scripts/secrets-hygiene-check.mjs` and gitleaks keep secrets out of the tree.
