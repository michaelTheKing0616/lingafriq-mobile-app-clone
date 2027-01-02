charter: v2

# Key revocation checklist (EXT-21)

Owner: Tope. D24 defers this to the end of the build. Revoke first, then purge history. Never write a key value here.

| Done | Secret | Console | Revoke step | Replacement store | Date |
|---|---|---|---|---|---|
| [ ] | Firebase service account | Google Cloud console, IAM and admin, Service accounts, project `lingafriq-15d2a` | Open the `firebase-adminsdk` account, Keys, delete the exposed key | Doppler `FIREBASE_SERVICE_ACCOUNT`, or Workload Identity | |
| [ ] | Apple .p8 key | App Store Connect, Users and Access, Integrations. If it is an APNs or Sign in with Apple key: Apple Developer, Certificates, Identifiers and Profiles, Keys | Revoke key `QWGCD23R6B` | Doppler `APP_STORE_CONNECT_P8` and CI secret `APP_STORE_CONNECT_API_KEY` | |
| [ ] | Groq key | console.groq.com, API Keys | Delete the key | Doppler `GROQ_API_KEY`, server only | |
| [ ] | Hugging Face token | huggingface.co, Settings, Access Tokens | Invalidate and refresh, or delete | Doppler `HUGGINGFACE_TOKEN`, server only | |
| [ ] | Stability AI key | platform.stability.ai, API Keys | Delete the key | Doppler `STABILITY_AI_KEY`, server only | |
| [ ] | Replicate token | replicate.com, Account, API tokens | Disable the token | Doppler `REPLICATE_API_KEY`, server only | |
| [ ] | Leonardo key | app.leonardo.ai, API Access | Delete the key | Doppler `LEONARDO_API_KEY`, server only | |

## History purge

1. `git clone --mirror <url> backup.git` and `git clone --mirror <url> purge.git`.
2. `scripts/security/purge_history.sh --repo purge.git --dry-run`
3. `scripts/security/purge_history.sh --repo purge.git --apply --confirm-backup`
4. `gitleaks git purge.git --redact -c scripts/security/gitleaks_history.toml` must report 0 findings. The purge also drops historic Firebase config files and redacts key literals.
5. Force-push by hand, ask GitHub support to drop cached views, and have everyone re-clone.
