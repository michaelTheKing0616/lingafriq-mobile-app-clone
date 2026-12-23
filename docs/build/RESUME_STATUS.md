# Resume status

Wave: fix-high-partial. Branch: `grokbuild/fix-high-partial-8823`. Base: `grokbuild/fix-medium-games-8823`.

## Ledger
| task | kind | notes |
|---|---|---|
| audit | done | docs/audit/FEATURE_PROBLEMS.tsv and FEATURE_COVERAGE.tsv |
| critical games | done | P-003 Play shelves open real games |
| high village + Polie English + dead buttons | done | Village places open real screens; Polie English defaults on; dead buttons wired |
| P-011 share gallery | done | Save writes the progress card into the OS gallery |
| P-013 snap actions | partial | Story reply posts; like and snap-message reply have no client API |
| P-019 feed bookmark | done | Bookmark posts the feed bookmark API; copy is separate |
| P-040 cold-start post | done | Detail loads GET /api/feed/posts/:id with error and Retry |
| P-024 duel scoring | done | Duel uploads the take and shows feedback or tone rows, with Retry |
| P-022 tutor scoring | done | Tutor shows tone rows on success and Retry on failure |
| P-023 karaoke scoring | done | Echo Karaoke scores the take and offers Retry when offline |
| P-007 Polie workspace | partial | Speak opens Polie; hold-to-talk, lens, save-phrase, and ai_unavailable are on the client. Live STT and verified gloss need the backend |
| P-036 classroom join | partial | Mobile refuses classroom join without the class-code path. Server must still reject POST /api/tribes/:id/join for classrooms |
| P-037 unknown-age DMs | partial | Mobile offers DMs only between proven adults. Server must return a coarse age band and treat unknown age as minor |
| P-038 reply room check | partial | Mobile drops a quote from another visible room. Server must still room-check replyToId |
| onboarding and auth | partial | Android Apple sign-in hidden; session survives a blip; splash retry and first-use tips landed. A missing splash language does not become yo or Báwo. Stored yo or yoruba still shows Báwo. A failed splash start shows Retry. A missing onboarding language does not become yo. Resume or reask without a chosen language asks the learner to pick one. Chosen Twi, Wolof, Pidgin, Xhosa, Darija, or Tamazight does not show Yoruba lesson copy. Lockout still needs the server |
| full test suite | recorded | flutter test on 81508354: 3131 passed, 18 failed, 1 skipped. Onboarding could not tap I'm new. Passport and some onboarding goldens differed. Four offline tests hit Hive locks while another test process was running |
| Today and Home | partial | Continue learning is honest. Client reward minting stopped. Missing Home streak and header XP stay unlabeled. Stored 0 streak shows 0 days. Stored 0 XP still shows. Failed Home loads show Retry. Tope approved the Home error and offline goldens so they show Retry. Both app drawers keep a missing username unlabeled. Ubuntu lesson donation omits a missing learner language and does not post yoruba. Goals, challenge rewards, quest rewards, and streak counts still need the server |
| Learn and lessons | partial | Missing curriculum stays empty. Certificates say they are local only. Recap retrieves a word from the finished lesson. A missing path language does not become yo or show Yoruba scenery. A failed path load shows Retry and reruns the same load. A missing curriculum language does not open as yoruba. A stored learner language still opens. A failed curriculum language load shows Retry. Reviewed content and verified certificates still missing |
| Practice and culture | partial | Review Rush opens from Words and Learn. Writing keeps tone marks. Culture shelf opens magazine, heritage, history, and mannerisms. Grammar, vocab, listening, and magazine stay empty without reviewed content. Live magazine keeps a missing category unlabeled and shows Retry on a failed load. A missing culture content language stays unlabeled and does not become English. Heritage archive and detail hide a missing language chip. A failed heritage archive load shows Retry. Phrase DNA, quiz, dialect, passport, and heritage screens no longer invent content. Dialect preference uses a stored language and does not default a missing language to yo. Stored yoruba or hausa maps to yo or ha. A failed dialect load shows Retry. Tone and Rhythm, voice styles, and Point and Say routes do not open a missing language as yoruba. Settings voice styles uses a stored learner language and does not open a missing language as yoruba. A failed language load shows Retry. A missing grammar topic language stays unlabeled and does not become yoruba. Stored hausa, yoruba, or yo still requests that language. A failed grammar lesson load shows Retry. Offline Downloads opens from Settings. FSRS unification and licensed audio still missing |
| Speak and AI tutor | partial | Tutor and Polie failures no longer invent a reply. Scenarios and the two coaches open from Speak. Coach insights show stored corrections. Missions and personas fail loud. LingChat opens Polie. A missing learner language does not open LingChat or Learner Polie as Yoruba. A failed language load shows Retry. Tutor Progress loads the passed language and does not invent Yoruba. A failed tutor progress load shows Retry. A missing persisted Polie conversation language stays unlabeled and does not become Yoruba. Stored Yoruba, yo, or Hausa still loads. A missing persona missions language does not load Yoruba missions. Stored hausa, yoruba, or yo still loads. A failed persona missions language load shows Retry. Approved curriculum, live STT, and server scores are still missing |
| Point and Say, Live Translate, Import Media | partial | Language pickers use the existing list. Missing gloss, audio, verified OCR, and unsupported on-device speech are named. A missing point-and-say route language does not become yoruba. Lens Point and Say uses a stored learner language and does not default a missing language to yoruba. A failed language load shows Retry. The Lens language chip keeps a missing profile language unlabeled and does not add yoruba. A failed Lens language load shows Retry. AppTopBar keeps a missing language unlabeled and does not open Lens as yoruba. A stored learner language still opens. A failed language load shows Retry. Live Translate keeps a missing source or target language unlabeled and does not become english or yoruba. A stored learner language still opens as the target. A failed language load shows Retry. Translation feedback keeps a missing source or target language unlabeled and does not become en or yo. Stored yo, yoruba, hausa, ha, or en still loads. Socket auth still needs the server |
| onboarding audit walks | done | Audit and golden walks tap I'm new after first-win. Five audit cases passed. Tope approved all 10 onboarding goldens. Those images now match the Android UI without Sign in with Apple |
| offline Hive lock rerun | done | vocabulary_store, offline_progress, offline_flow, and p12_019 passed when no other tester held /tmp locks |
| P-085 My Words SRS | partial | Chat saves write VocabularyStore. yo and yoruba match. Learn Words, My Words, Review Rush, and Living Dictionary use the stored learner language. Missing language stays missing. Failed language load shows Retry. Chat save does not fall back to yo. Insights and other SRS screens remain |
| P-082 Placement | partial | Reviewed items only. Beginner skip starts at A1 with no score. Retake does not claim Path moved without a server result. Reviewed bank and Path retake entry still missing |
| P-064 Play catalogues | done | games, games_api_languages, and games_enhanced_catalog open PlayHub |
| P-125 Games Arcade | partial | One Arcade route. Mastery chips and lazy shelf loading remain |
| P-126 Game shell results | partial | Finished BaseGameScreen sessions open shared mastery results. Missing skill data stays unavailable. Mistake audio, add-to-review, and learner-model writeback remain |
| P-127 Word Match | partial | Due or reviewed saved words only. Empty and unavailable states offer Retry. Shared results, no numeric score. Tone-twin scoring and skill writeback remain |
| P-128 Word Match audio | partial | Real learner words and existing recordings only. Missing content or audio offers Retry. Autoplay lock, speaker rotation, and skill writeback remain |
| P-129 Fill in the Blank | partial | Sample pool and score screen removed. No reviewed cloze bank is wired, so the game stays empty with Retry. Diacritics are kept when a real item is supplied |
| P-130 Picture-Word | partial | Missing illustrations show content under review. No emoji placeholders or local numeric score. Reviewed art, item audio, and verified say-it scoring remain |
| P-131 Memory Map | partial | Reviewed or non-fallback cards only. Flip plays real audio or says it is missing. Family deck stays unavailable without reviewed kinship items. Mastery summary of matched words remains |
| P-132 Speed Challenge | partial | Due or reviewed words only. Empty and unavailable offer Retry. No numeric score or client points. Shared results. Adaptive pacing, calm mode, item audio, and skill writeback remain |
| P-133 Speed Round | partial | Reviewed or non-fallback cards only. No numeric score or point popups. Missing audio is named. Shared results via finishGame. Sprint and Rounds merge into Speed Challenge remains |
| P-134 Story Builder | partial | Reviewed dialogue or story items only. Unreviewed bundled pool and invented notes stay out. Empty and unavailable offer Retry. Read-aloud plays real audio or says it is missing. Circle share and under-18 gates remain |
| P-135 Grammar Detective | partial | Reviewed grammar cases only. No mangled errors, invented notes, or accuracy percent. Empty and unavailable offer Retry. Missing audio is named. Shared results via finishGame. Pattern Library unlocks and case audio remain |
| P-136 Grammar Jam | partial | Expert-reviewed Word Forge for yo/sw/zu. Other languages unavailable with Retry. No legacy templates, score, or XP. Missing licensed beats are named. Syllable-aligned beats and skill writeback remain |
| P-137 Greeting Diplomacy | partial | Play slugs map to register files. Expert-reviewed Gauntlet rounds only. Fallback greetings stay out. Missing recordings are named. Unavailable languages offer Retry. GameKit registry still uses the raw slug. Recordings and gesture elevation remain |
| P-138 Market Bargaining | partial | Play slugs map to register files. Expert-reviewed phrases only. Fallback scenarios, invented prices, and practice score percents stay out. Unavailable languages offer Retry. Reviewed price list, mic-verified speech, and scorer output remain |
| P-139 Quiz Chef | partial | Expert-reviewed recipe or listening items only. None exist, so the game stays empty with Retry. Bundled scenarios, templates, XP, and made-up scores stay out. Missing audio is named. Reviewed recipes, recordings, and skill writeback remain |
| P-140 Roleplay Adventure | partial | Expert-reviewed adventure scenes only. None exist, so the game stays empty with Retry. Fallback scenes, invented options, and respect percents stay out. Missing audio is named. Scenario Theatre, reviewed packs, recordings, and skill writeback remain |
| P-141 Taxi Survival | partial | Play slugs map to sw and pcm. Unreviewed hardcoded stops stay out. No reviewed human recordings exist, so the game stays empty with Retry. Native-speed recordings and listening writeback remain |
| P-142 Tone Trainer | partial | Play slugs map to tone-model codes. Bundled models.json loads. Swahili shows no HML UI. Verified lexemes only. Empty and unavailable offer Retry. No invented pairs, notes, scores, or TTS. Downstep scoring, Tone Gym writeback, and live scorer remain |
| P-143 Pronunciation Duel | partial | Fallback-tagged cards stay out. Empty and unavailable offer Retry. Missing recordings are named. Fake waveforms are gone. Utterance scoring stays honest. Friend duels, under-18 invite gates, licensed recordings, and learner-model writeback remain |
| P-144 Pronunciation Game | partial | Due or reviewed words and verified cards only. Static pool, TTS-as-recording, scores, and points stay out. Empty and unavailable offer Retry. Missing audio is named. Shared results say practice was not scored. Tone Gym ladder, verified scoring, and server tier progress remain |
| P-145 Pronunciation Karaoke | partial | Play slugs map to catalog codes. Seed pieces without recordings stay under review with Retry. No invented contour or practice-mode score numbers. Verified F0 compare and licensed recordings remain |
| P-146 Emoji Translator | partial | No reviewed emoji pack exists, so live play stays empty with Retry. Fallback riddles, invented emoji combos, accuracy percents, and TTS stay out. Lexicon sentences, audio preview, sticker share, and under-18 gates remain |
| P-147 Elders' Blessings | partial | No expert-reviewed blessing pack exists, so live play shows content under review with Retry. Fallback scenes, invented answers, respect points, and ranks stay out. Elder animation, reviewed audio, and learner-model writeback remain |
| P-148 Folktale Reconstruction | partial | No expert-reviewed folktale pack exists, so live play shows content under review with Retry. Fallback cards, invented captions, and numeric scores stay out. Living Archive reorder, narration scoring, and learner-model writeback remain |
| P-149 Clan Lineage | partial | Live play no longer opens Story Chain or the invented legacy tablet. No expert-reviewed clan pack exists, so the game shows content under review with Retry. Invented ancestors, VillageQuest scenes, and always-correct turns stay out. Family tree, audio, and learner-model writeback remain |
| P-150 Conversation Relay | partial | No expert-reviewed relay pack exists, so live play shows content under review with Retry. Invented greeting chains, Groq partner replies, and fake partial scores stay out. A failed check says the check is unavailable. Classroom voice relay, audio playback, learner-model writeback, and under-18 gating remain |
| P-151 Board Word Games | partial | Market Monopoly and Scrabble Sprint load only reviewed packs. No such pack exists, so both games show content under review with Retry. Invented events, cowrie banks, hardcoded word banks, and the Swahili fallback stay out. Diacritic Wordle, audio, and learner-model writeback remain |
| P-152 Cultural Games collection | partial | The collection launcher uses ARB copy and does not show scores, accuracy, reviewed-pack claims, or recording claims. Empty collections show content under review with Retry. Individual cultural games remain on later cards |
| P-153 Accent Puzzle | partial | No expert-reviewed accent pack with recordings exists, so live play shows content under review with Retry and names missing audio. WordMatch words, Polie puzzles, fallback words, invented regions, and accuracy percents stay out. Multi-accent listening and learner-model writeback remain |
| P-154 Call & Response | partial | No expert-reviewed call-and-response pack with recordings exists, so live play shows content under review with Retry and names missing audio. Unreviewed CallAndResponse rows, Polie content, fallback calls, fallback responses, and accuracy percents stay out. Scorer-unavailable shows an honest unavailable state. Musical stems, live Scorer rhythm and tone scoring, and learner-model writeback remain |
| P-155 Cultural Etiquette | partial | No expert-reviewed cultural etiquette pack with recordings exists, so live play shows content under review with Retry and names missing audio. Unreviewed CulturalEtiquette rows, Polie content, fallback scenarios, fallback options, and accuracy percents stay out. Reviewed packs, bundled recordings, and learner-model writeback remain |
| P-156 Drum Word | partial | Drum Word opens Talking Drum. Play slugs map to tone-model codes. Verified tone-marked lexemes only. Empty and unavailable offer Retry. Invented WordMatch prompts, fallback words, DUM rhythms, and accuracy percents stay out. Missing contour points are omitted. Bundled audio, why-wrong tone replay, and extra learner-model writeback remain |
| P-157 Flashcard Safari | partial | No expert-reviewed Flashcard Safari pack with recordings exists, so live play shows content under review with Retry and names missing audio. Unreviewed FlashcardSafari words, Polie content, fallback words, fallback translations, padded options, TTS, and accuracy percents stay out. Point and Say camera hunt and learner-model writeback remain |
| P-041 Social API contract | partial | SocialLearningService and revived social GET/POST wrap existing paths with ApiContract.url(). /connections stays because it is the live contract path. Empty-list fallbacks on failed SocialLearningService calls and F-118 search controls remain |
| P-060 Offline outbox | done | OfflineHandler stays gone. Live flush still runs from app start, first frame, and resume. A permanent 4xx stays dead-lettered with lastError and is not retried as success |
| P-062 Sentry PII | done | Sentry init sets sendDefaultPii false. beforeSend keeps only the user id. Screenshots stay off |
| P-047 Profile UI_PASS | done | Badges, week strip, share, matched skeleton, error header with Retry, and bidi handle at Arabic 200% are on the live profile. Focused widget tests cover those FAIL items |
| P-158 Food Quest | partial | No expert-reviewed Food Quest pack exists, so live play shows content under review with Retry. Unreviewed FoodQuest rows, Polie content, fallback foods, padded options, scores, and accuracy percents stay out. Reviewed packs, recipe quests, audio, and learner-model writeback remain |
| P-048 Progress UI_PASS | done | Streak hero, error back with Retry, matched skeleton, and labeled bars are on the live dashboard. Focused widget tests cover those FAIL items |
| P-159 Liar Liar | partial | No expert-reviewed Liar Liar pack exists, so live play shows content under review with Retry. Unreviewed bundled rounds, Polie content, fallback sentences, random error flags, scores, and accuracy percents stay out. Reviewed packs, audio, under-18 gating, and learner-model writeback remain |
| P-050 Child messages UI_PASS | done | At 320dp and 200% the headline wraps, the empty title stays on screen, Messages stopped stays unclipped, and error offers Retry. Focused widget tests cover those FAIL items |
| P-160 Multilingual Relay | partial | No expert-reviewed Multilingual Relay pack exists, so live play shows content under review with Retry. GreetingDiplomacy scenarios, Polie content, fallback phrases, padded options, scores, and accuracy percents stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-051 Class code join UI_PASS | done | Class preview comes from the preview API. At 320dp, 200%, and Arabic the guardian hint stays fully visible. Tope approved the one matching golden update |
| P-161 Phrase Sniper | partial | No expert-reviewed Phrase Sniper pack exists, so live play shows content under review with Retry. Unreviewed bundled rows, Polie content, fallback phrases, padded options, scores, and accuracy percents stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-052 Student requests UI_PASS | partial | Allow-until chips use only the server expiry. Locked rows keep full-contrast text. A verified badge waits for an API verified flag |
| P-053 Family hub UI_PASS | partial | Human NDPA copy, named child header cards, and Arabic retry are on the live hub. Remaining empty, invite, offline, and load-error copy still needs reviewed Arabic |
| P-075 Seasonal Events | partial | Live events come only from the events API. Failure or an empty list shows Retry and no hardcoded festivals. Reviewed calendar, Today banner, activity bundles, and review labels remain |
| P-162 Proverb Unlocker | partial | No expert-reviewed Proverb Unlocker pack exists, so Play shows content under review with Retry and GameKit loadContent fails loud. Harvested proverbs stay out of Play and GameKit. dealProverbUnlocker requires an explicit catalog. Reviewed packs, learner-model writeback, and ARB play copy remain |
| P-056 Circles UI_PASS | partial | Empty primary stays fully visible at 320dp, 200%, and RTL. Joined and Suggested wait for an API section field. Tope approved the one matching golden update |
| P-163 Rhythm Typing | partial | No expert-reviewed Rhythm Typing pack exists, so live play shows content under review with Retry. SpeedRound words, Polie content, fallback phrases, default rhythms, scores, and accuracy percents stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-179 Flashcard Focus | partial | Co-learners come only from the roster API. Empty, missing, failed, and solo rosters show empty copy. Online avatar status, the mock deck, and remaining F-109 ACs remain |
| P-178 Practice session | partial | Live session shows only real named participants and payload speakers. Missing data shows Unavailable with Retry. Matching claim, invented room ids, Guest, and You stay out. A missing collaborative-room language does not become yo. Failed live loads show Retry. Safety controls, summary vocab, and collaborative flashcards remain |
| P-164 Tongue Twister | partial | No expert-reviewed Tongue Twister pack exists, so live play shows content under review with Retry. Bundled proverb rows, Polie content, fallback twisters, fallback guides, scores, and accuracy percents stay out. Reviewed packs, native audio, Scorer fluency, and learner-model writeback remain |
| P-180 Matching Pairs | partial | No expert-reviewed Matching Pairs pack exists, so live play shows content under review with Retry. Hardcoded pairs and point scores stay out. Reviewed packs, launch language, and multiplayer value remain |
| P-176 Village Café | partial | No-argument Café stays Unavailable with Retry. Fake names, counts, lines, and waveforms stay out. Default loader does not call village feed or voice-messages. Open tables and live room counts remain |
| P-165 Village Quest | partial | No expert-reviewed Village Quest pack exists, so live play shows content under review with Retry. Bundled rows, Polie content, fallback NPC lines, fallback responses, and accuracy percents stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-177 Elder Hut | partial | No expert-reviewed Elder Hut pack exists, so the no-argument route shows content under review with Retry. Hardcoded proverbs, Elder Otieno dialogue, the 3 Elders Consulted count, and Ask / Explain / Practice stay out. Reviewed packs and micro-mentor booking remain |
| P-175 Village Market | partial | No-argument Market stays Unavailable with Retry. Hardcoded packs, invented ratings, prices, the 1,250 balance, category counts, and the Weekend Culture Bundle stay out. Haggle drills, Magic Items, and a weekly market-day event remain |
| P-166 Ayo | partial | No expert-reviewed Ayo pack exists, so live play shows content under review with Retry. Bundled mancala and vocabulary words, invented capture glosses, and invented distractors stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-174 Swahili Village Map | partial | Missing presence hides 245 Active and the AS, MW, and JK avatars. Buildings stay reachable. Default loader does not call village feed or voice-messages. Shared maps for other languages and live presence remain |
| P-167 Snakes and Ladders | partial | No expert-reviewed Snakes and Ladders pack exists, so live play shows content under review with Retry. Bundled proverbs and words, invented distractors, and auto-counted language credit stay out. Reviewed packs, audio, pass-and-play, and learner-model writeback remain |
| P-173 Language Villages | partial | The Village tab opens from the stored learner language. Missing language stays Unavailable with Retry and does not default to Yoruba. Invented counts and avatars stay out. Live presence and illustrated maps remain |
| P-181 Tribe circles | partial | Invented tribe seekers, counts, feed lines, and leaderboard names stay out. Live My Tribe loads the authenticated tribes API. No tribe stays Unavailable with Retry. Circle stories keep a missing uploader unlabeled and do not default a missing language to yo. Failed loads show Retry. The composer uses a stored language or an explicit choice. A failed post shows Retry and resubmits. Circles rename, sockets, and the inter-tribe leaderboard remain |
| P-168 Language Ludo | partial | No expert-reviewed Language Ludo pack exists, so live play shows content under review with Retry. Bundled ludo and vocabulary words, invented distractors, and auto-counted language credit stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-171 Drum Rhythm | partial | No expert-reviewed Drum Rhythm pack exists, so live play shows content under review with Retry. Polie fallback rounds, invented options, and accuracy percents stay out. Reviewed packs, recordings, and learner-model writeback remain |
| P-169 Suwe | partial | No expert-reviewed Suwe pack exists, so live play shows content under review with Retry. Bundled hopscotch and vocabulary words, invented distractors, and auto-counted language credit stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-182 Circle Clash | partial | Invented Warriors, Scholars, Night Owls, and XP totals stay out. Live ranking uses real competition or tribe rows. Missing ranking stays Unavailable with Retry. Verified scoring remains |
| P-172 Tone Forge | partial | Live practice and Play use verified tone lexemes and the stored learner language. Missing language stays Unavailable with Retry. Scoring with a missing language stays unavailable and does not send yo. Tone Forge speaking scores no longer fall back to the session language. Shared GameKit fromContext still does for other games. Licensed audio and learner-model writeback remain |
| P-170 Whot | partial | No expert-reviewed Whot pack exists, so live play shows content under review with Retry. Bundled suit and vocabulary words, invented distractors, and auto-counted language credit stay out. Reviewed packs, audio, and learner-model writeback remain |
| P-184 Call History | partial | History uses stored API fields only. Missing duration and peer names stay omitted. Minutes and words learned are not invented. Labeled takeaway copy and transcript save remain |
| P-183 Global Chat | partial | Messages without a stored sender name stay hidden. Failed report or block does not look successful. Age gate stays closed. Village Square feed keeps a missing author unlabeled and does not default a missing language to yo. Failed Square loads show Retry. The composer uses a stored language or an explicit choice. A failed post shows Retry and resubmits. A missing learner id does not become 0. Chat socket connect omits a missing or blank username and does not emit Learner. Steward moderation and Language Squares remain |
| P-193 Micro-Mentors | partial | Live hub uses stored learner language and does not default to Yoruba. Missing language stays Unavailable with Retry. Nameless mentors, missing ratings, and missing verification stay hidden. Safeguarding, payouts, and sample audio remain |
| P-192 Ancestral Tree | partial | Only stored mentor and mentee rows render. Nameless rows stay hidden. Malformed payloads show Retry. Curriculum links, kinship labels, invites, and the under-18 gate remain |
| P-185 Chat Welcome | partial | Adult Global Chat shows the guidelines pledge before send. Acceptance is stored for the signed-in learner. Placeholder ids and a missing user id do not unlock send. Illustrated cards, Me → Safety revisit, and reviewed locale pledge copy remain |
| P-188 Friend Quests | partial | Stored reward and progress only. Nameless friends stay hidden. Failed loads show Retry. Failed create or send does not look successful. Challenge scoring can still be faked |
| Circle quest and Heritage Tree | partial | Missing member slots stay unlabeled and are not shown as Learner. Missing XP, can-do count, and stage stay unlabeled. Stored 0 still shows. A failed load shows Retry and does not stay on Loading. Circle word goals keep a missing slot unlabeled and do not show missing counts as 0 |
| P-186 Moderation Tools | partial | Stewards see stored queue rows. Non-stewards see denial and no queue content. Failed loads show Retry. Mute, timeout, slow mode, escalation, training, and the under-18 gate remain |
| P-187 Social Hub | partial | Stored names, languages, XP, and online flags only. Nameless rows stay hidden. Feed rows keep stored names, types, timestamps, and details only. Failed loads show Retry. Remaining search privacy controls remain |
| P-189 Share Progress | partial | Stored streak, weekly stats, and achievements only. Missing data stays unavailable with Retry. Milestone branding, privacy checks, and the under-18 share block remain |
| P-190 Social Gifting | partial | Stored balance and catalog costs only. Missing cost does not become 50 Cowries. Failed sends do not look successful. Friend profile receiver, server-validated currency, and the under-18 gate remain |
| P-191 Community Corrections | partial | Village and Social Hub feeds show stored correction text only. Missing status, votes, reputation, and language stay unlabeled. Failed loads show Retry. Reputation percent and content-review routing remain |
| P-196 Social Audio Rooms | partial | Radio discovery and room detail show stored names, counts, language, and status only. Missing counts stay unlabeled. Failed loads show Retry. Join and create failures show Retry. Scheduling, following, and minor moderation remain |
| P-195 Teacher Classroom Dashboard | partial | Stored roster names and metrics only. Nameless members stay hidden. Failed loads show Retry. Heatmap, assignment tools, and live game launch remain |
| P-194 Live Classroom | partial | Room hides fake speakers, listeners, vocab, and Yoruba title. Catalog, pickers, route args, roster, and speaker-queue show stored names only. Missing fields stay unlabeled. Speaker-queue keeps a missing queue_total unlabeled. School provisioning shows Retry, leaves missing student fields unlabeled, and refuses an invented birth year. Live participant fetch and LiveKit token unverified |
| P-198 Starred Messages and Media Gallery | partial | Stored starred and chat media only. Sample phrases and placeholder gallery rows stay out. Failed loads show Retry. My Words feed, older media pages, search, and under-18 gate remain |
| P-199 Snaps and Streaks | partial | Stored captions, media types, usernames, and streak counts only. Failed loads show Retry. Send needs a stored created snap. Real deletion, kids circles, and verified bilingual streaks remain |
| P-197 Status | partial | Stored caption or stored text only. Blank rows stay hidden. Failed loads show Retry. Create needs a stored status id. Optimistic delete, local reply, friends-only delivery, stickers, reactions, and under-18 gating remain |
| P-200 Community Feed | partial | Stored names, counts, language, and list descriptions only. Missing engagement counts stay unlabeled after like and repost. Empty post content stays unlabeled. Thread header uses a stored reply count only. Missing unread notification counts stay unlabeled. Stored 0 still shows. Failed loads show Retry. Feed profile UI still does not render unread notifications |
| P-201 Explore, Search and Community Profile | partial | Stored tags, scores, and names only. Missing scores stay unlabeled. Nameless search people stay hidden. Failed loads show Retry. Duplicate discover routes, phrases, events, correctors, languages, badges, and under-18 gate remain |
| P-202 Create Content | partial | Stored learner language or an explicit choice. Failed create or share does not look successful. Hub shows stored titles only. Failed loads show Retry. Editorial review and under-18 gate remain |
| P-205 Native Content Review | partial | Stored checklist rows, statuses, and reviewer names only. Missing status stays unlabeled. Failed loads show Retry. Failed save does not look signed off. Dashboard counts, disagreements, linguist escalations, and reviewer-role gating remain |
| P-206 Profile | partial | Stored identity and stats only. Missing name, handle, level, streak, and rank stay unlabeled. Stored 0 rank still shows. Failed loads show Retry. ProfileTab failed loads show Retry. A missing ProfileTab rank stays unlabeled. ProfileTab missing streak, XP, and blank level stay unlabeled. Stored 0 streak shows 0 days. Stored 0 XP still shows. Save needs a stored profile id. Tope approved the Retry and missing-rank goldens. Tope approved profile_state_empty.png so a stored 0 streak shows 0 days. Home keeps a missing streak unlabeled. A stored 0 streak shows 0 days. The header keeps missing XP unlabeled. Failed Home loads show Retry. Tope approved the Home Retry goldens and the signed-out lesson goldens that hide missing XP. Duplicate edit flows, passport stamps, and currency widget internals remain |
| P-203 Voice Contribution | partial | Stored prompts and stored language only. Missing language asks the learner to choose. Failed loads show Retry. Submit needs a stored created id. Consent still loads prompts first, and remaining F-134 ACs remain |
| P-209 Achievements | partial | Stored XP, rank, and unlocked badges only. Invented honor, ranks, certificates, and totems stay out. Failed loads show Retry. Dead download and share stay gone. Named badges route, locked catalog, and remaining F-140 ACs remain |
| P-204 Verify queue | partial | Live Village Verify loads stored lesson rows. Missing language does not default to Yoruba. Failed or malformed loads show Retry. Swipe, inline fix, audio, reject, and reputation remain |
| P-207 Global Handle | partial | Stored global_id only. Missing handle is not painted as username. Failed loads show Retry. Save needs the stored returned handle. Onboarding picker, suggestions, and inline availability remain |
| P-208 Progress Dashboard | partial | Stored words and hours only. Missing counts stay unlabeled. Stored 0 still shows. Failed loads show Retry. CEFR can-do, skill radar, evidence links, and Me/Languages/Global tabs remain |
| P-211 Magic Items | partial | Stored catalog and stored balances only. Failed loads show Retry. Purchase needs a stored receipt. Regional outfits, try-on, and full server-validated economy remain |
| P-210 Leaderboards | partial | Stored XP, rank, username, streak, and level only. Missing fields stay unlabeled. Stored 0 XP still shows. Failed or malformed loads show Retry. Leagues of 30, weekly promotion, opt-out, and verified-event points remain |
| P-212 Settings Privacy | partial | Stored privacy flags, export receipts, and password success only. Omitted flags stay unlabeled. Debug password prefills are gone. Grouped search, NDPA, theme, and notification defaults remain |
| P-215 About and Policy | partial | Live About stays empty without a stored story. Live Policy no longer paints pre-launch marketing. Our Story, consented photos, and AI transparency remain |
| P-213 Subscription | partial | Stored store prices only. Failed price load shows Retry. Plus is active only after server verification. Mobile-money, family sharing, and Me → Plus placement remain |
| P-214 Family and Guardian | partial | Live Me Family uses the live client. Missing names, minutes, and counts stay unlabeled. Weekly report, kids mode, and circles-only DM policy remain |
| P-054 Guardian approvals | partial | Approve stays one line at 320/200%/RTL. Primary is navy. Not now is present. UI_PASS re-review remains |
| P-055 Messaging guide | partial | Headline wraps at 320/200%/Arabic. Topics are cards. UI_PASS re-review remains |
| P-044 Home language tiles | partial | Native name shows. Four languages use bundled art. Other tiles still use a coloured monogram motif |
| P-220 Staff reports | partial | Non-staff cannot open the queue. Search and stitch-hub hide the staff entry. Missing fields stay unlabeled. Admin console and mentor-session open remain |
| P-061 Streak notification timing | partial | Main tabs start FCM without a permission prompt. Reminder settings asks when reminders are turned on. iOS local-notification setup, onboarding save after a denied prompt, and server streak truth remain |
| P-057 Private chat | partial | Report or block is on the live chat. The client does not offer a DM to an unknown or under-18 peer. Chat search keeps a missing sender unlabeled. A failed chat search shows Retry and does not look empty. Private chat keeps a missing contact name unlabeled. Failed list loads show Retry. A failed voice-note send shows Retry and resubmits the same file. Device reconfirm and the server age band remain |
| P-068 Theme tokens | done | Former Color(0x) literals now use exact design tokens. Rendered colours are unchanged. No Color(0x) literals remain under lib/ except the generated token file |
| onboarding goldens | done | Tope approved all 10 images. unified_steps_golden_test passed. No other golden was kept |

## Cards
- F-053 Live Translate: Partial (client polling fallback; nginx unverified)
- F-052 Point & Say camera: Fixed on client; APK host/size Partial
- F-055 Games Arcade: Partial (legacy catalogue routes open PlayHub; mastery chips and lazy shelf loading remain)
- F-056 Game shell: Partial (shared mastery results; mistake audio, add-to-review, and learner-model writeback remain)
- F-057 Word Match: Partial (due or reviewed words; tone-twin scoring and skill writeback remain)
- F-058 Word Match audio: Partial (real words and recordings; autoplay lock and speaker rotation remain)
- F-059 Fill in the Blank: Partial (honest empty state; reviewed cloze bank and line audio remain)
- F-060 Picture-Word: Partial (missing art stays under review; reviewed illustrations and say-it scoring remain)
- F-061 Memory Map: Partial (reviewed cards and real flip audio; mastery summary of matched words remains)
- F-062 Speed Challenge: Partial (due or reviewed words and shared results; calm mode and skill writeback remain)
- F-063 Speed Round: Partial (reviewed cards and shared results; Sprint and Rounds merge remains)
- F-064 Story Builder: Partial (honest empty state; reviewed story audio and circle share remain)
- F-065 Grammar Detective: Partial (honest empty state; reviewed case audio and Pattern Library unlocks remain)
- F-066 Grammar Jam: Partial (Word Forge path; licensed beats and skill writeback remain)
- F-067 Greeting Diplomacy: Partial (reviewed register rounds; recordings and GameKit registry slug remain)
- F-068 Market Bargaining: Partial (reviewed register phrases; reviewed prices and verified scorer remain)
- F-069 Quiz Chef: Partial (honest empty state; reviewed recipes, recordings, and skill writeback remain)
- F-070 Roleplay Adventure: Partial (honest empty state; Scenario Theatre, reviewed scenes, and recordings remain)
- F-071 Taxi Survival: Partial (honest empty state; native-speed recordings and listening writeback remain)
- F-072 Tone Trainer: Partial (mapped inventories and honest empty state; downstep scoring and Tone Gym writeback remain)
- F-073 Pronunciation Duel: Partial (reviewed cards and honest audio; friend duels and licensed recordings remain)
- F-074 Pronunciation Game: Partial (reviewed words and honest audio; Tone Gym ladder and verified scoring remain)
- F-075 Pronunciation Karaoke: Partial (honest empty and score states; licensed recordings and verified F0 compare remain)
- F-076 Emoji Translator: Partial (honest empty state; reviewed emoji pack, audio preview, and sticker share remain)
- F-077 Elders' Blessings: Partial (honest empty state; reviewed blessing packs, audio, and elder animation remain)
- F-078 Folktale Reconstruction: Partial (honest empty state; reviewed folktale packs, Living Archive reorder, and narration scoring remain)
- F-079 Clan Lineage: Partial (honest empty state; reviewed clan packs, family tree, audio, and learner-model writeback remain)
- F-080 Conversation Relay: Partial (honest empty state; reviewed relay packs, gateway checks, audio, and under-18 gating remain)
- F-081 Board Word Games: Partial (honest empty state; reviewed market and board-word packs, audio, and diacritic Wordle remain)
- F-082 Cultural Games collection: Partial (honest launcher; individual cultural games, audio, and learner-model writeback remain)
- F-083 Accent Puzzle: Partial (honest empty state; reviewed accent packs with recordings and learner-model writeback remain)
- F-084 Call & Response: Partial (honest empty state; reviewed call-and-response packs, singer stems, and live Scorer remain)
- F-085 Cultural Etiquette: Partial (honest empty state; reviewed etiquette packs, recordings, and learner-model writeback remain)
- F-086 Drum Word: Partial (Talking Drum with verified tone phrases; bundled audio and why-wrong replay remain)
- F-087 Flashcard Safari: Partial (honest empty state; reviewed packs, recordings, and camera hunt remain)
- F-088 Food Quest: Partial (honest empty state; reviewed packs, recipe quests, audio, and learner-model writeback remain)
- F-089 Liar Liar: Partial (honest empty state; reviewed packs, audio, under-18 gating, and learner-model writeback remain)
- F-090 Multilingual Relay: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-091 Phrase Sniper: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-005 Seasonal Events: Partial (API-only events; reviewed calendar, Today banner, activity bundles, and review labels remain)
- F-092 Proverb Unlocker: Partial (honest empty state; GameKit and dealProverbUnlocker no longer deal harvested proverbs by default; reviewed packs and learner-model writeback remain)
- F-093 Rhythm Typing: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-108 Practice Rooms and Sessions: Partial (real participants only; missing collaborative-room language stays unlabeled; safety controls, summary vocab, and collaborative flashcards remain)
- F-109 Flashcard Focus: Partial (roster-only co-learners; online avatar status, mock deck, and remaining ACs remain)
- F-094 Tongue Twister: Partial (honest empty state; reviewed packs, native audio, Scorer fluency, and learner-model writeback remain)
- F-110 Matching Pairs: Partial (honest empty state; reviewed packs, launch language, and multiplayer value remain)
- F-106 Village Café: Partial (honest empty state; Café room API, open tables, and under-18 gates remain)
- F-095 Village Quest: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-107 Elder Hut: Partial (honest empty state; reviewed packs, proverb of the day, and micro-mentor booking remain)
- F-105 Village Market: Partial (honest empty state; reviewed catalog, haggle drills, and Magic Items remain)
- F-096 Ayo: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-104 Swahili Village Map: Partial (invented presence hidden; shared maps and live presence remain)
- F-097 Snakes and Ladders: Partial (honest empty state; reviewed packs, audio, pass-and-play, and learner-model writeback remain)
- F-103 Language Villages: Partial (stored language opens the tab; invented presence and Yoruba default stay out; live presence remains)
- F-111 Tribe circles: Partial (invented roster and feed hidden; live My Tribe uses the tribes API; circle stories missing uploader and language stay unlabeled; composer uses stored language or an explicit choice; failed posts Retry; Circles rename and sockets remain)
- F-098 Language Ludo: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-101 Drum Rhythm: Partial (honest empty state; reviewed packs, recordings, and learner-model writeback remain)
- F-099 Suwe: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-112 Circle Clash: Partial (invented rankings hidden; real competition rows only; verified scoring remains)
- F-102 Tone Forge: Partial (Play uses verified lexemes and stored language; scoring no longer treats a missing language as yo; Tone Forge speaking input no longer falls back to the session language; shared GameKit fallback and licensed audio remain)
- F-100 Whot: Partial (honest empty state; reviewed packs, audio, and learner-model writeback remain)
- F-115 Call History: Partial (stored history fields only; labeled takeaway and transcript save remain)
- F-113 Global Chat: Partial (stored sender names; failed moderation stays failed; Square feed missing author and language stay unlabeled; composer uses stored language or an explicit choice; failed posts Retry; missing learner id stays unlabeled; missing socket username stays unlabeled; Squares remain)
- F-124 Micro-Mentors: Partial (stored language and named mentors only; safeguarding, payouts, and sample audio remain)
- F-123 Ancestral Tree: Partial (stored ancestry rows only; curriculum links, kinship labels, invites, and the under-18 gate remain)
- F-116 Chat Welcome: Partial (pledge before first send; illustrated cards, Me → Safety revisit, and reviewed locale copy remain)
- F-119 Friend Quests: Partial (stored rewards and named friends only; challenge scoring can still be faked)
- F-117 Moderation Tools: Partial (stored queue rows; non-steward denial; mute, timeout, slow mode, and under-18 gate remain)
- F-118 Social Hub: Partial (stored names, stats, and feed fields only; remaining search privacy controls remain)
- F-120 Share Progress: Partial (stored values only; milestone branding, privacy checks, and under-18 share block remain)
- F-121 Social Gifting: Partial (stored balance and catalog costs; friend profile receiver, server-validated currency, and under-18 gate remain)
- F-122 Community Corrections: Partial (Village and Social Hub stored rows only; reputation percent and content-review routing remain)
- F-127 Social Audio Rooms: Partial (discovery and room detail stored fields only; join and create failures show Retry; scheduling, following, and minor moderation remain)
- F-126 Teacher Classroom Dashboard: Partial (stored roster and metrics; heatmap, assignment tools, and live game launch remain)
- F-031 Offline Downloads: Partial (live outbox flush and dead-letter proven; Offline Downloads card ACs remain)
- F-035 / F-050 Polie English: client default now true; client model labels now gemini-via-backend
- F-125 Live Classroom: Partial (stored names, roles, roster counts, queue totals, and school-provision fields only; live participant fetch and LiveKit token remain)
- F-129 Starred Messages and Media Gallery: Partial (stored chat rows only; My Words feed, older media, search, and under-18 gate remain)
- F-130 Snaps and Streaks: Partial (stored snap rows only; real deletion, kids circles, and verified bilingual streaks remain)
- F-128 Status: Partial (stored caption or text only; optimistic delete, local reply, friends-only delivery, stickers, reactions, and under-18 gating remain)
- F-131 Community Feed: Partial (stored names, counts, language, list descriptions, and unread counts; feed profile UI still does not render unread notifications)
- F-132 Explore, Search and Community Profile: Partial (stored tags, scores, and names; duplicate discover routes, phrases, events, correctors, languages, badges, and under-18 gate remain)
- F-133 Create Content: Partial (stored language and titles; editorial review and under-18 gate remain)
- F-136 Native Content Review: Partial (stored checklist rows and statuses; dashboard counts, disagreements, linguist escalations, and reviewer-role gating remain)
- F-137 Profile: Partial (stored identity, stats, and rank; ProfileTab Retry, missing rank, missing streak, missing XP, and blank level landed; stored 0 streak shows 0 days; empty golden shows 0 days; Home and header keep missing streak and XP unlabeled; Home Retry goldens and signed-out lesson goldens hide missing XP)
- F-134 Voice Contribution: Partial (stored prompts and language; consent-before-load, Preview coverage, and remaining card ACs remain)
- F-140 Achievements: Partial (stored XP and unlocked badges; named badges route, locked catalog, and remaining card ACs remain)
- F-135 Verify queue: Partial (live stored lesson rows; swipe, inline fix, audio, reject, and reputation remain)
- F-138 Global Handle: Partial (stored global_id only; onboarding picker, suggestions, and inline availability remain)
- F-139 Progress Dashboard: Partial (stored words and hours; CEFR can-do, skill radar, evidence links, and remaining tabs remain)
- F-142 Magic Items: Partial (stored catalog and balances; outfits, try-on, and server-validated economy remain)
- F-141 Leaderboards: Partial (stored ranks and XP; leagues of 30, weekly promotion, opt-out, and verified-event points remain)
- F-143 Settings, Privacy & Appearance: Partial (stored privacy, export, and password success; grouped search, NDPA, theme, and notification defaults remain)
- F-146 About & Policy: Partial (empty About and unavailable Policy without reviewed copy; Our Story, consented photos, and AI transparency remain)
- F-144 Subscription & Plans: Partial (stored prices and server-verified Plus; mobile-money, family sharing, and Me → Plus placement remain)
- F-145 Family / Guardian Dashboard: Partial (live Me Family client; stored names and minutes; weekly report, kids mode, and circles-only policy remain)
- F-151 Staff & Micro-mentor Reports: Partial (role-gated queue; search and stitch-hub hide the staff entry; admin console remains)
- Village social places: client routes now open real screens
- Android APK size: 40MB gate unchanged

## Deferred (do not start unless Tope asks)
P0-VER-*, P3-001, P3-064, P3-072, P3-099, P5-086, P5-089, P5-090, P6-058–P6-064, P11-024–P11-027, P11-044, P12-021, P10-926, P10-928, P1-039, EXT-*, audits, evidence docs, coverage, RTM, card re-validation, benchmarks, verify/measure/inspect/scan cards.

## Blocked-External
Backend and admin repos are not visible. P-039, P-059, P-066, and P-067 stay Blocked.
