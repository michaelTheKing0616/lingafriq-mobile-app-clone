charter: v2

# Secret rotation calendar

`.github/workflows/rotation-reminder.yml` reads this table every day and opens one issue per due secret. After rotating, create the new key, deploy it, revoke the old one, and move the date forward 90 days. Never write a key value here. The first rotation is the revocation in `REVOCATION_CHECKLIST.md`.

| Secret | Owner | Interval | Next due |
|---|---|---|---|
| Firebase service account | Tope | 90 days | 2027-04-02 |
| Apple .p8 key | Tope | 90 days | 2027-04-02 |
| Groq key | Tope | 90 days | 2027-04-02 |
| Hugging Face token | Tope | 90 days | 2027-04-02 |
| Stability AI key | Tope | 90 days | 2027-04-02 |
| Replicate token | Tope | 90 days | 2027-04-02 |
| Leonardo key | Tope | 90 days | 2027-04-02 |
| Doppler service token | Tope | 90 days | 2027-04-02 |
| JWT signing secret | Tope | 90 days | 2027-04-02 |
| Database credentials | Tope | 90 days | 2027-04-02 |
| Payment provider keys | Tope | 90 days | 2027-04-02 |

Mobile signing keys (Android keystore, iOS distribution certificate) follow their store expiry dates and are outside this table.
