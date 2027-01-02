charter: v2

# OPEN_WORK.md — work that is not done, or not done fully

Tope, 2026-10-21: every agent writes here. This is the residual log. It is not a completion claim (RM-STOP-03 still bans new status files that say a thing is finished).

**Rule.** On every card close and every direct task, append one row for each thing that was not done or not done fully. If the work is truly finished, append one row with status `closed` and say what evidence closed it. Do not delete rows. When a row is later finished, change its status to `closed` and add the date and the evidence. Card `risks:` and `LEDGER.csv` stay; they are not a substitute for this file.

A row is required for: skipped acceptance criteria, allowlist leftovers, unmeasured performance bars, unsigned decisions, uncommitted product work, tests that did not run, and behaviour that still uses a client-supplied value.

| ID | Status | Source | What is not done |
|---|---|---|---|
| OW-001 | open | Rive integration, 2026-10-21 | Not committed. Lives in the mobile working tree (`lib/avatars/cast/`, `pubspec.yaml`, `pubspec.lock`, tests, CI, `assets/rive/README.md`). |
| OW-002 | open | Rive integration | Device bar not measured. ≤2 ms/frame on a Tecno/Infinix-class Android, 60 fps, is not claimed. |
| OW-003 | open | Rive integration | Part-swap frame drop is avoided by `artboardToBind` on the already-decoded file. It was not measured on a device. |
| OW-004 | open | Rive integration | Cultural sign-off is open, including Thandi's headwear (umqhele vs isicholo). The `.riv` was not edited. |
| OW-005 | open | Rive integration | Chip goldens exist for macOS only (`test/avatar/goldens/macos/` at 32, 48, 64). Linux CI checks size and that a `RiveWidget` renders. Pixel compare runs only after goldens are recorded on that OS. Widget tests use `Factory.flutter` because the shipped native library has no headless GPU. The app decodes with `Factory.rive`. |
| OW-006 | open | Rive integration | Builder is contract part lists plus body, face, and wheelchair, default preset Learner. No picker for the 17 cast instances. No colour controls for skin, hair, or outfit. |
| OW-007 | open | Rive integration | `assets/rive/lingafriq/` reference notes stay unbundled. Admin and learner screens other than the profile sheet were not all retargeted onto `CastDirector`; legacy `AvatarController` still writes the same session. |
| OW-008 | open | P1-013, commit `3370343` | Membership is process-local. `room.model.ts` builds a schema and is never queried. |
| OW-009 | open | P1-013 | REST `chat.controller` still mints and queries `private_*` ids, so history stays guessable and split from socket UUIDv7s. Not pushed. |
| OW-010 | open | P1-017 | Client self-grant call sites were outside the allowlist and were not removed. |
| OW-011 | open | P1-017 | Non-lesson admin awards still use the request amount and are audit-logged. The `service` role exists only in the spec harness. |
| OW-012 | open | P1-012 | Client still requests 500 tokens. The gateway clamps that to 256 and replaces the client system text with the roleplay template. |
| OW-013 | open | P1-008 | A reserve and a provider failure that cross UTC midnight can skip rollback, because release reads a fresh date. |
| OW-014 | open | P1-026 | Unmatched identity questions still use the in-character prompt and may not disclose. |
| OW-015 | open | P1-032 | wav2vec 200 with omitted fields still fills `overall_score` 0.0. That is not the unreachable path. |
| OW-016 | open | P1-031 | Tests are source scans, not widget pumps. Duel waveform `Random()` is not a score. |
| OW-017 | open | P1-030, D22 | False tone and grammar were pulled. Accurate replacement is not shipped. Grammar is not Beta. CC BY-SA and NC text is not copied. Pattern Library waits on the licence register. |
| OW-018 | open | P1-029 | `curriculum_service.dart` still names removed bundles and was outside the allowlist. D20 (coming-soon until a language is verified) is signed. The verified-language set is empty. |
| OW-019 | open | P1-007 | Client apps still have to ship against the gateway contract (P1-011). |
| OW-020 | closed 2026-10-21 | P1-018, D23 | Client `amount` is no longer copied, and `updateUserPoints` returns 403. Evidence: commit `4e863f3`, Jest `P1-018.serverXp.test.ts` 4/4. The unverified-event gap is OW-028. |
| OW-021 | open | D23 admin UI | Backend `GET/PUT /admin/gamification/economy` is written and uncommitted. The Gamification Manager control was not exercised in a browser. |
| OW-022 | open | Held cards | P1-001 and P1-002 stay Blocked-External (EXT-21 history purge). P1-046 stays Draft until revocations resume. P1-020 stays Draft until D11 is signed. |
| OW-023 | open | Decisions | D11–D19 are unsigned. D20, D21, D22, D23 are signed. |
| OW-024 | open | Plan repo | The plan dump (cards, RTM, STATE, LEDGER, DECISIONS, this file) is not committed. Tope has not asked for that commit. |
| OW-025 | open | P11 avatars | Real-device avatar benchmarks and cultural review are also open on the plan side. See OW-002 and OW-004. |
| OW-026 | closed 2026-10-21 | D23 | The missing daily XP number is no longer what blocks P1-018. Evidence: `economySettings` default 500, admin `GET/PUT /admin/gamification/economy`, Gamification Manager “Daily XP cap”. The rest of the card is OW-020. |
| OW-027 | open | P1-059 | The card allowlist says `admin-panel/`. The console that exists is `lingafriq-admin`. P4 studio and ops cards already use `lingafriq-admin`. The path has not been corrected. |
| OW-028 | open | P1-018, commit `4e863f3` | The award route does not verify that a lesson happened. A new `sourceId` still pays 30 XP until the daily cap. `quiz`, `event`, `tribe`, `daily_checkin`, and `badge` return 400 because they have no server amount. The 20-way test checks one ledger row, not that the other 19 responses say "already awarded" instead of a duplicate-key error. |
| OW-029 | open | P1-015, commit `5853598` | `share_presence` defaults false and no route sets it, so presence is silent in production. Delivered, read, reaction, status, and story trust the client `roomId` and do not call `isRoomMember`. `presence.service.ts` lines 22–25 and 75 are uncovered and accepted. |
| OW-030 | closed 2026-10-21 | Curriculum handoff | The tree is at `~/LingAfriq/lingafriq/curriculum`. Evidence: packs, schema, and `sources/licence_register.md` are on disk. Wiring is OW-032. |
| OW-032 | open | BUILDER_CURRICULUM_PROMPT.md | Curriculum is not wired into the app, backend, or admin. Measured gaps: 69,290 items; 14,214 items have audio; clip URIs are `hf://` (33,764) and `cv27:` (2,844), not https, so they cannot be streamed as stored. Schema omits `crosscheck`, `crosscheck_score`, `crosscheck_ok`, `fix_source`, `text_original`, and `native_check_priority`. Every `label` is `beta`, including 55,157 `needs-review` items. README still says Pidgin has 0 items and that no audio shipped. |
| OW-031 | open | P1-016, commit `5aac1bf` | The authz suite checks `socket.userId` after a spoofed `user_connected`. It does not read the `onlineUsers` map, so a payload write into that map would still pass. |
| OW-033 | open | P1-019, commit `3e2477d` | `--apply` saves the new balance before the `rewardAdjustments` row. A crash drops the stored prior, and a second run will not recreate it. Unbacked currency and points are flagged and left unchanged unless `--include-unbacked`. The suite uses a fixture, not a production snapshot. Historical currency grants are not in `rewardMovements`. |
| OW-034 | open | P1-023, commit `a659b59` | No moderation provider is signed, so `baseline.json` (precision 8/9, recall 4/5) is the policy on fixture scores. A socket replay of an already stored message is emitted again without a new classification. Lesson options, explanations, and vocabulary are not included in the text sent to the gate. |
| OW-035 | open | P1-027, commits `d237c6b` and `fadd072` | A model that returns allow plus `historical_violence` for a harm endorsement still receives the canned allow. The server does not override that decision. No numeric age cutoff is signed. |
| OW-036 | open | P1-028, commit `7036951` | `historian_review` stays `pending` (EXT-15). Yankah also records Fante. The language list is Nzema and English. |
| OW-037 | open | P1-033, commit `7cc9439` | Hive restore clears the vocabulary box before rewriting the backed-up objects. The tests never open Hive, so a throw during restore can drop vocabulary while the recovery text still says the data was unchanged. |
| OW-038 | open | P1-024, commits `62de482` and `72811b2` | A block lookup that throws is treated as not blocked, so delivery fail-opens. |
| OW-039 | open | P1-034, commit `2264fa4` | Map.toString detection depends on a no-quotes heuristic. An odd leftover token can be treated as invalid JSON and every answer is re-asked. |
| OW-040 | open | P1-035, commit `a752635` | `OfflineHandler.initialize` is never called, so that online flush does not run. App start and `OfflineService` still flush the same Hive box. `enqueueLessonProgress` has no production caller. A permanent HTTP error stays in the box. The tests encode the outbox and do not open Hive. Reviewer [P1-035](6437d0fb-2dbc-4f7a-802f-67ce1e4917bf). |
| OW-041 | open | P1-036, commit `7d8050a` | A legacy cache blob stays stored until the caller rebuilds after `CacheIntegrityException`. Decrypt does not return it. Reviewer [P1-036](16499528-1265-44b1-8224-ef04a96b037b). |
| OW-042 | open | P1-037, commit `e00e54b` | After a clean finish the waiter still enters the job when the lease ends. The sent ledger blocks a second push. Overlapping ticks in one process share `workerOwnerId`. Live PM2 was not inspected (EXT-23). Reviewer [P1-037](4a840bd9-96ef-475a-9bdb-ed2933f01a0b). |
| OW-043 | open | P1-038 | Daily and weekly still follow their cron hour. The shared day cap blocks a second job the same local day. Unknown and invalid timezones become UTC and are logged. |
| OW-044 | open | P1-042 | Google Cloud Translation still runs when GOOGLE_CLOUD_API_KEY is set. The live translate screen shows "Translation is unavailable" for that code. |
| OW-045 | open | P1-043 | A correct password on a non-admin account still returns "User is not an admin". Unknown emails and wrong passwords share one 401. |
| OW-046 | open | P1-044 | The backoff numbers, 30 seconds doubling to 15 minutes, are not in the source. The per-IP limiter skips itself when NODE_ENV is test. |
| OW-047 | open | P1-045 | `src/scripts/ensureAdminUser.ts` still requires 6 characters and stores a Django hash. The next successful admin login rehashes it. Tests stub the breach HTTP call; they do not call Have I Been Pwned. |
| OW-048 | open | P1-046 | `src/routes/scraper.route.ts` still verifies with the raw `SCRAPER_SECRET` or `JWT_SECRET`. There is no HS256 cutover date. |
| OW-049 | open | P1-047 | Logout and password change revoke refresh tokens only. An unexpired access JWT stays valid until it expires. A second refresh inside 10 seconds is invalid and does not revoke the family. |
| OW-050 | open | P1-048 | Phone passkeys need the Apple associated-domain file and the Android signing-cert origin for lingafriq.com. |
| OW-051 | open | P1-049 | Android Sign in with Apple has no Services ID in the repo, so that button stays unavailable there. New provider accounts store nationality unspecified. The app pastes a magic-link token until a universal link exists. Tests replace the Google and Apple key fetch and do not call those hosts. |
| OW-052 | open | P1-050 | Auth bodies are schemed. Other POST, PUT, and PATCH routes are listed as an exemption until each handler's body is specified. A route that is not in the inventory fails the test. |
| OW-053 | open | P1-051 | Admin routes may still name a target user in the body. Those lines are marked identity-target. GET rive state still takes user_id from the query. |
| OW-054 | open | P1-052 | Catalog reads and lesson-complete PATCH stay open. Unfollow, private-chat open, classroom, tribe, and room routes stay allowed for the signed-in user. Group chat is not owner-denied. A missing mongoose model fails open. GET rive state still takes user_id from the query. |
| OW-055 | open | P1-053 | The per-IP limiter still skips itself in tests until the suite installs the fake clock. A limiter error in production still allows the request. |
| OW-056 | open | P1-055 | The Android network config does not embed a pin. The Dart client is the check on both platforms. No device proxy test was run. |
| OW-057 | open | P1-056 | The manual sideload tester workflow does not pass --obfuscate. build.yml is disabled and is not the release path. |
| OW-058 | open | P1-057 | The API production audit reports 43 high and 5 critical advisories, so the backend audit workflow fails until those are upgraded. Dev dependencies are omitted. chat_bundle/frontend has no lockfile yet. |
| OW-059 | open | P1-058 | Backend workflows other than the SBOM job still use action tags. The pin lint scans the mobile repo. |
| OW-060 | open | P1-059, commit `9ae8e11` | The built login page responds. An authenticated login and a write were not run because the API was not running and no test account is in the repo. Production audit still reports moderate react-router and yaml findings. yarn.lock was not regenerated. Firebase deploy uses npm ci. Vite 8 needs the esbuild package because the config still minifies with esbuild. |
| OW-061 | open | P1-060 | The scope doc is ready to send. Test account passwords are not issued. EXT-17 stays open until a vendor is booked. |
| OW-062 | open | P1-061, commit `a2c6603` | REVENUECAT_WEBHOOK_SECRET is unset in the repo. The webhook is not deployed (EXT-23). |
| OW-063 | open | P1-062 | Entitlement decisions are cached for 60 seconds. A subscriber who exists only on the old Subscription collection has no entitlement row and is denied. |
| OW-064 | open | P2-001 | Infos are not fatal. Legacy warning counts stay until the file is edited. Android and iOS jobs still check out main, so a pull request is enforced by the analyze-new-code job. |
| OW-065 | open | P2-002 | Placeholder and generic-claim hits in the four legacy bundles, shipped assets, lib, and node-backend stay at the recorded counts. The mobile CI job does not check out node-backend, so that tree is scanned only when it is present. |
| OW-066 | open | P2-003 | Gitleaks scans the new commits, not full history. JWT_SECRET_EXPLANATION.md stays a known redacted hygiene finding until the end-of-build purge. |
| OW-067 | open | P2-002, P7-960, P7-961 | Bundled lessons without a source stay at the recorded counts. P7-960 is a shell. The full lesson (one verbatim sentence, one hidden word, at most 10 sourced cards, no word-as-meaning gloss) is P7-961 and is not built. Runtime lessons stay out of the curriculum lint. |
| OW-068 | open | P2-004 | The four legacy bundles are not v1. The content job stays green only while accepted stays 0. Tone is checked on the lexeme lemma, not on every string. |
| OW-069 | open | P2-005 | The eval gate does not call a live model and does not set AI_EVALS_PASSED. The native set of at least 300 items per language is not in this job. The open pull request differs from main in the model stack doc, so that check stays red until outputs for those bytes meet the thresholds. |
| OW-070 | open | P2-006 | This repo has no package-lock.json, so the production scan prints that the API lockfile is in node-backend. The seeded high advisory is what fails the mobile job. |
| OW-071 | open | P2-007 | The release build number is computed for that run and is not written back to pubspec. Android and iOS jobs still check out main. |
| OW-072 | open | P2-008, P2-059 | Paid on the learning suite: domain coverage 83.3% (1058/1270), gate exit 0. Threshold stays 0.70. A new lib/learning file without a behaviour test drops the rate again. |
| OW-073 | open | P2-009 | Catalog and shared reads stay allowed. They must not return another user's private payload. The mobile workflow does not run the API suite. |
| OW-074 | open | P2-011 | Exempt routes are in the spec without a body schema. A body schema has to be registered before the spec can describe that body. |
| OW-075 | open | P2-013 | A full unauthenticated sweep of every route waits on Mongo for about 10 seconds on handlers that then return 500. The blocking suite covers the route inventory and every operation that declares a body schema. |
| OW-076 | open | P2-031 | /health stays 200 when MongoDB is down and /ready returns 503. Two API instances behind the live load balancer have not been inspected. |
| OW-077 | open | P2-036 | Winston scrubs secret keys and secret-shaped strings. A log written with console.log does not pass through that scrub. |
| OW-078 | open | P2-033 | Spans are accepted in-process. No collector URL is set, so they are not shipped off the machine. |
| OW-079 | open | P2-034 | OpenAI and Groq stamp first-token time from the stream. Gemini and Hugging Face still return one finished body, so those calls do not stamp it. |
| OW-080 | closed | P2-037 | Closed 2026-10-23. Android 11 and newer reads REASON_ANR. Older Android and iOS stay empty. The gate still uses 0.995 and 0.0047. |
| OW-081 | open | P2-014 | Reads come from the Drift snapshot. Hive is still written as a mirror so an existing install can be imported if the sqlite file is missing. |
| OW-082 | open | P2-016 | Legacy sync types post to their existing endpoints from the one outbox. Those endpoints do not yet store an idempotency receipt, so a lost 200 can be sent again. |
| OW-083 | open | P2-019 | Bundled content manifests do not list pack bytes, so a unit with no declared size shows Size not listed until a download records the byte count. |
| OW-084 | open | P2-020 | iOS has no Data Saver signal, so low-bandwidth mode stays off there until the learner turns it on. Image widgets that do not use LazyImage still request the full image. |
| OW-085 | open | P2-041 | The four learner models are still in the app. This decision names them and the order. It does not delete them. |
| OW-086 | open | P2-023 | Asymmetric signing runs only when a private key is in JWT_ASYMMETRIC_KEYS. With no key, new sessions stay HS256 for 15 minutes. JWT_HS256_CUTOVER stays unset (D25). |
| OW-087 | open | P2-024 | Revocation is logout, password change, and reuse detection. There is no separate admin revoke button. |
| OW-088 | open | P2-025 | CI does not open a platform passkey prompt. The server ceremony and the cancelled-state fallbacks are tested. |
| OW-089 | open | P2-042 | The event log is the new write. Vocabulary SM-2, chat SM-2, game SM-2, and BKT/HLR still update themselves. |
| OW-090 | open | P2-022 | The onboarding-to-sync test uses Drift and a local events fixture. It does not tap the onboarding screens and it does not start Workmanager. |
| OW-091 | open | P2-028 | The offline breach-check test does not see the winston warning. The hash is still stored when that check is down, and the password is not sent to the breach service. |
| OW-092 | open | P2-029 | Ten profile cold starts on a mid-range Android are not recorded. The budget is 2 seconds. The splash no longer waits 1.2 seconds. |
| OW-093 | open | P2-030 | The worker lease is in memory for one process. A second worker does not share it, so PM2 keeps the worker count at 1. The queue client stays Bull. |
| OW-094 | open | P2-035 | Provider call sites do not record into the AI cost ledger yet. A recorded call is attributed, and a missing price stays unknown. |
| OW-095 | open | P2-038 | The flag client does not fetch from the API yet. A stale cache or a failed evaluation turns the feature off after 60 seconds. |
| OW-096 | open | P2-039 | Shorebird is off by builder default. Tope has not signed a patch channel on. |
| OW-097 | open | P2-040 | P0-INT-09 still points at scripts/plan/archive_status_md.py and a pre-commit hook. The move already ran from scripts/docs/archive_status_md.py. HANDOFF.md stays at the root. |
| OW-098 | open | P2-043 | vocabulary_service, spaced_repetition_service, and adaptive_learning_service still contain an SM-2 update. They are not the four models named in ADR-005. |
| OW-099 | open | P2-043 | BKT still updates mastery. The HLR class remains for its tests and is not called from lib. P5-019 deletes the old models. |
| OW-100 | open | P2-049 | Lesson answers still do not store a server-graded correct bit. The job reads learning events that already have payload.itemId and a boolean payload.correct. It is a manual job, not a cron. |
| OW-101 | open | P2-049 | The app item model does not read irt_calibrated yet. The server refuses uncalibrated parameters for scoring. P2-050 has to do the same on the device. |
| OW-102 | open | P2-050 | Onboarding still shows the static question bank, then reports unsure. Those questions are not calibrated, so the screen does not call the adaptive session. |
| OW-103 | open | P2-051 | The lesson quiz section does not host the listen, tone, or picture items yet. The widgets grade and play when a screen uses them. |
| OW-104 | open | P2-052 | Dictation and sentence building are not hosted by the lesson quiz section yet. |
| OW-105 | open | P2-053 | Speaking, conversation, and item-feedback widgets are not hosted by the lesson quiz section yet. |
| OW-106 | open | P2-056 | Credential evidence is kept on the caller and is not written to a store. The proctored flag means Passport consent, not a finished proctoring session. |
| OW-107 | open | P2-058 | Skill mastery is not yet called from the knowledge graph or lesson pacing. |
| OW-108 | open | P3-001 | The benchmark has 3 sourced numbers and 17 blank rows. The 12-search cap is spent. Missing numbers stay blank. P3-001 stays Draft. P3-002 and the art-direction chain wait on it. |
| OW-109 | closed | P4-001 | Closed 2026-10-23. The register validator rejects a missing field by name, a use flag other than true or false, unsigned display or training, and a non-commercial or share-alike display or training use. 23 tests. Commit a6ae454a. |
| OW-110 | open | P4-002 | Seeded rows stay evidence-only. owner_signoff is empty until EXT-03. Peace Corps pd_status stays unconfirmed, so display and training stay false until each item is verified. Xhosa has no named grammar. Poulos & Msimang is purchase and is not a register row. |
| OW-111 | open | P4-003 | Wiktionary, UD, and Biblica are seeded and stay evidence-only until EXT-03. |
| OW-112 | open | P4-004 | WAXAL subset names are not in §2.2, so the register has two licence groups instead of one row per unnamed subset. Display and training stay false until EXT-03. |
| OW-113 | open | P4-005 | Common Voice display and training stay false until EXT-03. Hausa and Igbo have no dataset version in §2.2. Zulu and Xhosa hours stay unverified. |
| OW-114 | open | P4-006 | The CC BY Igbo title count is unverified. On 2026-10-23 the live site did not serve the catalogue. A search index is not a count. |
| OW-115 | open | P4-007 | Peace Corps has no tier until each item is verified. Leipzig and WAXAL Ghana are not settled as CC-BY. Counsel signoff is still EXT-03. |
| OW-116 | open | P4-008 | Counsel has not confirmed any register row. P4-008 stays Blocked-External EXT-03. Display and training stay false. |
| OW-117 | open | P4-009 | The share-alike job fails the workflow. Branch protection does not require that check, so a merge is not blocked until the check is required. |
| OW-118 | open | P4-010 | No commercial waiver is held for the excluded sources. The exclusion job is not a required merge check. |
| OW-119 | closed | P4-011 | Closed 2026-10-23. JW300, MAFAND-MT, and MasakhaNER 2.0 are excluded in the table. A JW300-derived manifest fails JW300_DERIVED_DATA. No Masakhane commercial licence is held. |
| OW-120 | open | P4-012 | AfriSenti stays excluded. The creator query is recorded and has not been sent. |
| OW-121 | open | P4-013 | The PanLex permission draft is stored and has not been sent. No reply is recorded. |
| OW-122 | open | P4-014 | The NaijaVoices waiver is not purchased. The $5,000+ figure is the curriculum statement, not a quote LingAfriq received. |
| OW-123 | open | P4-015 | IgboAPI data stays excluded while EXT-05 is Open. No licence document from Nkọwa okwu is recorded. |
| OW-124 | open | P4-016 | The Kamusi commercial-licence request has not been sent. The Swahili-gap decision stays optional. |
| OW-125 | open | P4-017 | No ELRA licence is purchased. The EUR 7,500 and EUR 15,000 figures are the curriculum statement, not a quote LingAfriq received. |
| OW-126 | open | P4-018 | The Oxford quote request is stored and has not been sent. No signed commercial licence is recorded. |
| OW-127 | open | P4-019 | Abraham 1958 and Bargery 1934 stay excluded until counsel confirms public domain. The 2026-10-23 note does not decide copyright. |
| OW-128 | open | P4-020 | No restricted source is purchased. Oxford stays licence-required until a signed quote exists. |
| OW-129 | open | P4-021 | No shipped language kit file exists yet. The loader stops generation until one does. |
| OW-130 | open | P4-022 | Yoruba NERDC edition is unverified. Oxford is not held. Bámgbóṣé is not purchased. Spitch stays off while EXT-01 is pending. |
| OW-131 | open | P4-023 | EXT-22 is Open. No Bámgbóṣé edition is chosen and no purchase is logged. |
| OW-132 | open | P4-024 | Ọnwụ is unverified. IgboAPI data and Oxford are not held. Emenanjo is not purchased. The tone restorer does not approve a mark. |
| OW-133 | open | P4-025 | EXT-22 is Open. Ọnwụ has no linguist confirmation and no Emenanjo purchase is logged. |
| OW-134 | open | P4-026 | Oxford Hausa is not held. Newman is not purchased. Peace Corps Hausa stays unconfirmed. Tone marks are not model-generated. |
| OW-135 | open | P4-027 | EXT-22 is Open. No Newman purchase is logged. Bargery copyright stays unconfirmed. |
| OW-136 | open | P4-028 | Faraclas is not purchased. NSC speech licence is unverified. Intron stays off while EXT-01 is pending. The anglicisation detector is not enabled. |
| OW-137 | open | P4-029 | EXT-22 is Open. NSC speech has no verified licence and no Faraclas purchase is logged. |
| OW-138 | open | P4-030 | BAKITA and the Kenyan notes are unverified. Oxford Swahili is not held. Kamusi stays excluded. Ashton is not purchased. |
| OW-139 | open | P4-031 | EXT-22 is Open. BAKITA stays unverified and no Ashton purchase is logged. |
| OW-140 | open | P4-032 | EXT-06 is Open. The Doke–Vilakazi approach is unverified. Poulos & Msimang is not purchased. ZulMorph local-use terms are unverified. |
| OW-141 | open | P4-033 | EXT-06 and EXT-22 are Open. No Doke–Vilakazi licensor or terms are recorded. No Poulos & Msimang purchase is logged. |
| OW-142 | open | P4-034 | Oxford isiXhosa stays unheld (EXT-04). Grammar stays pending-linguist-choice. The concord checker is configured and not implemented (P4-045). SADiLaR Xhosa is evidence only until EXT-03. WAXAL is waxal-other (CC BY-SA), listed and not copied. |
| OW-143 | open | P4-035 | EXT-11 and EXT-22 are Open. No Xhosa grammar title or edition is chosen. No purchase is logged. |
| OW-144 | open | P4-038 | EXT-11 is Open. No Igbo tone-marking convention is recorded. P4-036 stays Draft until that convention exists. |
| OW-145 | open | P4-037 | load_kit reads {language}.yaml, not kit.yaml. Class prefixes, G2P pairs, code points and NLA table rows are not enumerated in §3.3. Linguist signoff is false. |
| OW-146 | open | P4-039 | runner.py main() has no registered linters, so the file CLI raises ValueError. The linter-runner job is not a required merge check. |
| OW-147 | open | P4-040 | Look-alikes outside the explicit Greek epsilon and Cyrillic a table are not flagged as LOOKALIKE_CHAR. The workflow file was not edited. |
| OW-148 | open | P4-041 | YO_NASAL_TONE uses the token syllabic flag. The linter does not decide which nasals are syllabic. |
| OW-149 | closed 2026-10-24 | P4-043 | Hausa hook, display-mark, and teaching-mark lint. 20 tests passed. Coverage 97% lines and 95% branches on hausa.py. Reviewer PASS. |
| OW-150 | open | P4-043 | test_hausa.py is not a content-engine workflow job. runner.py main() still has no registered linters. Omitting a hook is not HA_HOOKED_LETTER. |
| OW-151 | closed 2026-10-24 | P4-044 | Swahili concord lint. 9 tests passed. Coverage 100% lines and 100% branches on concord_sw.py. Reviewer PASS. |
| OW-152 | open | P4-044 | Relative and possessive concords named in §3.3 are not checked. Classes other than m/wa and ki/vi are not in the table. test_concord_sw.py is not a workflow job. |
| OW-153 | closed 2026-10-24 | P4-045 | Zulu and Xhosa concord lint. 13 tests passed. Coverage 93% lines and 86% branches on concord_zux.py. Reviewer PASS. |
| OW-154 | open | P4-045 | Prefix forms stay unenumerated. The fixture is class-number markers, not a paradigm. Relative and possessive concords are not checked. test_concord_zux.py is not a workflow job. |
| OW-155 | closed 2026-10-24 | P4-046 | ZulMorph loud-failure lint. 7 tests passed. Coverage 97% lines and 100% branches on zulmorph.py. Reviewer PASS. ZulMorph was not installed and was not enabled. |
| OW-156 | open | P4-046 | The real ZulMorph API is not wired. An unexpected import raises. Local-use terms stay unverified. test_zulmorph.py is not a workflow job. |
| OW-157 | closed 2026-10-24 | P4-043 | Teaching-mark provenance accepts dictionary/lexicon, native-author id plus review date, and Import Media id plus a span. 30 tests passed. Coverage 97% lines and 94% branches on hausa.py. Reviewer PASS. |
| OW-158 | open | P4-043 | Provenance is the token fields. A forged id still passes. There is no dictionary, speaker, or media lookup. test_hausa.py is not a workflow job. |
| OW-159 | closed 2026-10-24 | P4-047 | Pidgin NLA lint. 10 tests passed. Coverage 94% lines and 88% branches on pidgin_nla.py. Reviewer PASS. The shipped kit was not given rows. |
| OW-160 | open | P4-047 | The pcm kit still has table_included false, so live text fails PCM_NLA_TABLE_MISSING. Test rows are labels, not NLA spellings. test_pidgin_nla.py is not a workflow job. |
| OW-161 | open | P4-048 | Not built. EXT-01 is Open. The card also depends on P4-057, which is not Done. Status stays Draft. |
| OW-162 | closed 2026-10-24 | P4-049 | Claims lint. 11 tests passed. Coverage 100% lines and 100% branches on claims.py. Reviewer PASS. |
| OW-163 | open | P4-049 | runner.py main() still has no registered linters. test_claims.py is not a workflow job. |
| OW-164 | closed 2026-10-24 | P4-050 | Placeholder and schema lint. 13 tests passed. Coverage 94% lines and 91% branches on placeholders.py. Reviewer PASS. Schema file was not edited. |
| OW-165 | open | P4-050 | runner.py main() still has no registered linters. A placeholder outside item text is PLACEHOLDER_TEXT with an empty span. |
| OW-166 | closed 2026-10-24 | P4-051 | Duplicate lint. 9 tests passed. Coverage 97% lines and 93% branches on duplicates.py. Reviewer PASS. |
| OW-167 | open | P4-051 | Thresholds are on kit duplicate_config. There is no separate config file. runner.py main() still has no registered linters. |
| OW-168 | open | P4-052 | Not built. It depends on P4-036, which stays Draft until P4-038 is Done. P4-038 stays Blocked-External. |
| OW-169 | closed 2026-10-25 | P4-053 | Lexicon store. 24 tests passed. Coverage 98% lines and 96% branches on lexicon.py. Reviewer PASS. |
| OW-170 | open | P4-053 | IPA matches the caller g2p result. There is no G2P engine. Forms and counts are caller-supplied. Leipzig is not downloaded. |
| OW-171 | open | RTM | `check_rtm_coverage.py --write` on 2026-10-25 cleared TR-R3 card ids. That write was reverted. Do not run `--write` again until the script keeps existing card ids. |
| OW-172 | closed 2026-10-25 | P4-054 | Anchoring status. 9 tests passed. Coverage 91% lines and 78% branches on anchoring.py. Reviewer PASS. |
| OW-173 | open | P4-054 | high_frequency is a caller flag. §3.1 gives no cutoff. This module does not invent one. |
| OW-174 | open | P4-055 | Stays Draft. EXT-01 is Open. P4-056 through P4-059 and P4-062 wait on that chain. P4-060 and P4-061 wait on P4-042, which stays Draft while P4-038 is Blocked-External. |
| OW-175 | closed 2026-10-25 | P4-069 | Curriculum Studio scaffold. 3 tests passed. New-file coverage 99% lines. Reviewer PASS. |
| OW-176 | open | P4-069 | studio router is not mounted. index.route.ts is outside the allowlist. The admin screen was not opened in a browser. |
| OW-177 | closed 2026-10-25 | P4-071 | Source library. 3 tests passed. Missing licence fields return LICENCE_FIELD_MISSING. NC and excluded licences lock display, evidence, and training. Pending sign-off cannot be selected. Route line coverage 93%. |
| OW-178 | open | P4-071 | sourceLibrary router is not mounted. routes.tsx and the server index are outside the allowlist. The library is process memory. The admin screen was not opened in a browser. |
| OW-179 | open | P7-949 review, 2026-10-27 | `LessonSessionScreen` was added for pacing reason/override/reset but is not mounted by any route or navigation action; card AC3 UI is not reachable in-app. |
| OW-180 | open | P6-082/P6-084 review, 2026-10-27 | `nativeModelGate.ts` and `codec.ts` are validated by unit tests but are not wired into any mounted realtime API route; gate/codec policy is not enforced on live session creation. |
| OW-181 | open | P6-081/P6-083 review, 2026-10-27 | `LipSyncDriver` and `RealtimeVoiceClient` card logic compiles with unit tests but has no call site in app flows; lip-sync/PTT behaviour is not yet reachable from a mounted voice screen. |
| OW-182 | open | P7-951 review, 2026-10-27 | `LearningPathScreen` passes `const PathPacingOverlay()` so FSRS review-due and pacing reachability/skipped overlays are not supplied by scheduler data at runtime. |
| OW-183 | open | P7-952 review, 2026-10-27 | Frame budget sampling exists (`PathFrameBudgetSampler`) but no runtime gate/exported evidence path enforces or records the 16.7 ms low-end Android bar. |
| OW-184 | open | P3-075 | No native greeting recordings ship (EXT-13), so all 14 languages show "Audio coming". Add clip paths to `assets/data/onboarding/starter_pack.json` when recorded. |
| OW-185 | open | P3-076 | AC2 was checked by tap budget and a scripted web walk (about 20 s). Measure the median of 10 runs on a Tecno or Infinix class device. |
| OW-186 | open | P3-077 | `/api/ai/score/utterance` was not exercised live, and it is unknown whether it accepts guests. If it refuses them, learners see the unavailable state. E-P6-SCORER is still open, so no number is shown. |
| OW-187 | open | P3-078, F-012 | No calibrated placement items ship. The unscored warm-up ladder runs and keeps A1 (C15). |
| OW-188 | open | P3-082 | No pre-account guardian consent endpoint. Children stop at the unavailable state (C14). |
| OW-189 | open | P3-084 | Scheduled reminders and the new Android receivers are untested on a physical device. |
| OW-190 | open | P3-086 | Guest funnel events (up to 100) wait on the device until sign-in, so drop-off by learners who never sign up is invisible. Needs an anonymous, consented ingest endpoint. |
| OW-191 | open | P3-001 | B04 to B13 are Duolingo capture counts outside the five metrics named in AC2. Speak, Babbel and Memrise need captures from Tope. |
| OW-192 | open | E-P3-ONBOARDING | Starter words are Beta. Native review is needed for all 14 languages. Locales other than en, fr and ar fall back to English (EXT-24). |
| OW-193 | open | E-P3-ONBOARDING | No sound palette, usability test (SUS) or blind design panel. The scorecard in REPORT.md is a self-assessment. |
| OW-194 | open | E-P3-ONBOARDING | `lib/my_app.dart` still pins text scale to 1.0 outside onboarding v2. v1 stays behind `ONBOARDING_V1` until v2 has shipped. |
| OW-195 | open | P1-006 | Release APK scan is wired but has not run. Leonardo keys have no prefix, so only the symbol guard covers them. Revocation waits on EXT-21. |
| OW-196 | open | P1-003 | `secrets-scan` must be made a required check on `main` by Tope. |
| OW-197 | open | P1-005 | The rotation schedule starts only once merged to the default branch. |
| OW-198 | open | F-026 | Backend must send an AI marker (provenance.ai_assisted or ai_generated) and review_status on generated articles; the only known backend model has neither, nor a vocabulary list. Confirm field names against cultureArticleGenerator. |
| OW-199 | open | P4-052 | AC1 needs linguist-reviewed honorific forms: there is no kits/yo/kit.yaml and kits/zu/kit.yaml:43 leaves forms unenumerated, so the linter fails closed. Not wired into stage_lint.py, which cannot be imported without the sibling curriculum/schema/item.schema.json. Kit forms must disallow at least one form per checked register (a forbidden list or another register). |
| OW-200 | open | P3-064 | Dart wiring needed: the /village/chat-search route key in lib/my_app.dart never matches; REV-04, REV-14, REV-17, REV-19, REV-22..25 and two REV-15 tips have no entry from the live tab shell. Raw unreachable screen count is still 78 because later work added unwired screens. |
| OW-201 | open | P3-052 | AC1: Circles is fully locked for minors; a guardian-approved-only Circles view still needs building. Server-side enforcement for AC2, AC3, AC5 and the F-card gates could not be verified because the backend repo is unavailable. classroom-assignments-v2 is now adult-only as review asked, so teens lose its speaking-submission action. |
| OW-202 | open | F-060 | AC3 stays hidden until E-P6-SCORER ships (hard stop H1). Going live needs the gamekit_real_speaking_scorer flag on, picture_word_association added to gameKitRealScorerAdapterPassingGameIds after its P8-910 adapter check, and a populated FeatureFlagService passed to PictureWordScorerGate. |
| OW-203 | open | F-018 | AC1 and AC2 stay hidden until E-P6-SCORER ships (hard stop H1): AI feedback needs the gamekit_real_speaking_scorer flag on and a populated FeatureFlagService passed to WritingFeedbackGate. Confirm the uncertainty field names against tutorCorrect.ts; the client accepts common aliases. |
| OW-204 | open | F-033 | Hard stop H2: Passport stays off until E-P5-CONTENT-REAL and E-P6-SCORER are done, then needs a build with --dart-define=ENABLE_PASSPORT=true. |
