# Owner progress report

Date: 22 Dec 2026 (Africa/Lagos). Branch: `grokbuild/fix-high-partial-8823`. Base: `cloud-handoff`.

## What learners can do now
- Play shelves list every built catalog game and open the real game screen.
- Village School opens Live Classroom for allowed ages. Under-13 sees the guardian consent path.
- Village circles, square, status, clips, radio, elder hut, corrections, and create open the real screens after the existing age and level gates.
- Polie conversation shows the English line by default.
- Dead buttons on Polie, snaps, search, market, and share now do a real action or an honest save. Feed bookmark, copy, share, and repost are wired.
- Share Progress Save writes the card into the OS photo gallery.
- Snap story replies post to the snap API. Snap likes and snap-message replies show unavailable because those routes are not in the client contract.
- Feed bookmark posts the bookmark API. Cold-start post detail loads the post by id and offers Retry on failure.
- Point and Say asks for camera permission with a rationale. The 15MB model is downloaded after install. The 40MB APK gate is unchanged.
- Live Translate tries websocket, then polling.
- Client AI defaults name `gemini-via-backend`. Dialogue routes to Gemini via the backend.
- Pronunciation banners no longer say scoring is coming soon. Karaoke opens Echo Karaoke.
- Pronunciation Duel uploads the recorded take and shows scorer feedback or tone rows. A failed score shows Retry. No numeric score is shown.
- Tutor pronunciation shows tone rows after a successful score and Retry when scoring fails.
- Karaoke opens Echo Karaoke. If scoring is offline, the learner sees honest copy and Retry.
- Speak opens the Polie workspace. Hold to talk records audio for gateway transcription. Tapping a Polie line shows tone, gloss, and Save phrase. A gateway failure shows what failed.
- Tribe join no longer joins a classroom from the ordinary join button. Under-13 sees guardian consent. Adult and teen learners join a classroom with a class code.
- An adult is not offered a direct message to someone whose age is unknown or under 18. A reply cannot quote a message that shows a different room.
- Android no longer offers Sign in with Apple, and the screen says why. A short network blip no longer signs the learner out.
- Splash can retry a failed start. Play and Polie show a short first-use tip.
- Village Create again opens Verify and Contribute.
- Home Continue learning opens a real published course, or says there is nothing to continue. Goals, challenges, and quests no longer award XP on the phone.
- Learn screens no longer claim verified curriculum. A level note says it is local completion only. Lesson recap asks for a word from the lesson just finished.
- Batch translate calls the translation service and fails when no translation comes back.
- Review Rush opens from Words and from Learn. Writing practice keeps Yoruba and Igbo tone marks as typed. Cultural Hub opens Magazine, Heritage, History, and Mannerisms. Grammar, vocabulary, listening, and magazine show an honest empty state when reviewed content is missing.
- Phrase DNA, language quiz, dialect choice, Passport, and heritage screens no longer invent scores or lessons. Offline Downloads opens from Settings.
- Speak tutor failures no longer invent a reply. Conversation scenarios and the two speaking coaches open from Speak. Coach insights show the corrections and words already saved on the phone.
- Speak missions and persona missions no longer invent a reply or a score. LingChat opens Polie. Voice styles hide non-commercial models.
- Point and Say, Live Translate, and Import Media name a missing meaning, missing audio, unverified reading, or unsupported speech language instead of inventing one.
- A word saved from chat now appears in My Words. Words review reads the same saved list for Yoruba. Learn still opens that review as Yoruba, so another learning language does not show there yet.
- Placement no longer invents questions or a score. Skip starts the learner at A1. A retake says Path was not updated unless the server returned a validated result. Reviewed placement items are still missing.
- The old game catalogue routes now open the Play Arcade. A shelf game such as Flashcard Focus still opens.
- A finished game that uses the shared game shell now opens the shared mastery results screen. If that round has no measured skill changes, the screen says the details are unavailable. It does not invent a score.
- Word Match uses words already saved for review. If none are ready, it says so and offers Retry. A finished round opens the shared results screen and does not show a made-up score.
- Word Match Audio uses saved words or cards already loaded for the session, and plays only recordings that exist. If the words or audio are missing, it says so and offers Retry.
- Fill in the Blank no longer uses a sample word list or a made-up score. No reviewed cloze items are available yet, so the game says that and offers Retry.
- Picture-Word no longer uses emoji placeholders or a local score. If a reviewed illustration is missing, the card says the content is under review.
- Memory Map deals reviewed words or cards already loaded for the session. A flip plays a real recording, or says the audio is missing.
- Speed Challenge uses words already saved for review. If none are ready, it says so and offers Retry. A finished round opens the shared results screen and does not show a made-up score.
- Speed Round uses reviewed words or cards already loaded for the session. It does not show a made-up score. If a word has no recording, it says the audio is missing.
- Story Builder no longer uses the unreviewed bundled story pool or invented locations. If no reviewed story items are saved, it says so and offers Retry. Read-aloud plays a real recording, or says the audio is missing.
- Grammar Detective no longer invents errors by mangling words or shows an accuracy percent. If no reviewed grammar cases are saved, it says so and offers Retry.
- Grammar Jam no longer shows sample grammar rounds, a score, or XP. Yoruba, Swahili, and Zulu open expert-reviewed Word Forge. Other languages say the game is unavailable. Missing beat files are named.
- Greeting Diplomacy opens expert-reviewed greeting rounds for languages that have a register pack. Other languages say the game is unavailable. Missing recordings are named. Sample greetings are gone.
- Market Bargaining opens expert-reviewed register phrases for languages that have a register pack. Other languages say the game is unavailable. Practice rounds do not show a made-up price or a score percent. The price step stays closed until a reviewed price list exists.
- Quiz Chef no longer uses unreviewed bundled scenarios or hardcoded recipe templates. No reviewed recipe items are available yet, so the game says that and offers Retry. Missing recipe-step audio is named.
- Roleplay Adventure no longer uses unreviewed bundled scenarios, hardcoded fallback scenes, or a respect percent. No reviewed adventure scenes are available yet, so the game says that and offers Retry. Missing scene audio is named.
- Taxi Survival no longer shows unreviewed hardcoded stop calls. Swahili and Pidgin map to their own stop lists. No reviewed conductor recordings are available yet, so the game says that and offers Retry. Synthetic voice is not used.
- Tone Trainer maps Play language names to the tone inventories. Swahili does not show High-Mid-Low tone choices. If verified tonal words are missing, the game says so and offers Retry. It does not show a made-up score.
- Pronunciation Duel uses real learner cards or verified cards already in the session. Fallback cards stay out. If none are ready, the game says so and offers Retry. A missing recording is named. Synthetic voice and made-up waveforms are not used.
- Pronunciation Practice uses words already saved for review, or verified cards already loaded. The old static word list is gone. If none are ready, the game says so and offers Retry. A missing recording is named. The round does not show a made-up score.
- Pronunciation Karaoke maps the Play language to its own song list. Seed phrases without a real recording stay under review. Practice results do not show made-up Tone, Rhythm, or Fluency numbers.
- Emoji Translator no longer uses hardcoded English riddles or invented emoji sets. No reviewed emoji pack is available yet, so the game says that and offers Retry. It does not show an accuracy percent.
- Elders' Blessings no longer uses hardcoded etiquette scenes, invented answers, or respect points. No expert-reviewed blessing pack is available yet, so the game says the content is under review and offers Retry.
- Folktale Reconstruction no longer treats fallback phrase cards as a tale or invents Swahili scene captions. No expert-reviewed folktale pack is available yet, so the game says the content is under review and offers Retry. It does not show a made-up score.
- Clan Lineage no longer opens Story Chain or an invented ancestor journal. No expert-reviewed clan pack is available yet, so the game says the content is under review and offers Retry.
- Conversation Relay no longer uses unreviewed bundled prompts or invents a greeting chain. No expert-reviewed relay pack is available yet, so the game says the content is under review and offers Retry. A failed check does not invent a partner reply.
- Market Monopoly and Scrabble Sprint no longer invent market events, cowrie banks, or word lists. No expert-reviewed pack is available yet, so both games say the content is under review and offer Retry.
- The Cultural Games collection now uses translated shelf copy and does not show made-up scores or claim that a game has a reviewed pack or recording. Individual cultural games are still being fixed one by one.
- Accent Puzzle no longer uses WordMatch words, generated puzzles, fallback words, or invented regions. No expert-reviewed accent pack with recordings is available yet, so the game says the content is under review and offers Retry. It does not show an accuracy percent.
- Call & Response no longer uses unreviewed bundled prompts, generated calls, or fallback responses. No expert-reviewed call-and-response pack with recordings is available yet, so the game says the content is under review and offers Retry. It does not show an accuracy percent. If the scorer is unavailable, it says so and does not invent a score.
- Cultural Etiquette no longer uses unreviewed bundled scenarios, generated scenes, or fallback greetings. No expert-reviewed etiquette pack with recordings is available yet, so the game says the content is under review and offers Retry. It does not show an accuracy percent.
- Drum Word opens Talking Drum. Yoruba maps to the yo tone inventory. Only verified tone-marked phrases are used. If fewer than three phrases are ready, the game says the content is under review and offers Retry. Invented drum words and accuracy percents are gone.

## Progress
- Cards: 759 Done, 92 Partial, 192 Draft, 54 Blocked-External. At the start the counts were 759 / 0 / 284 / 54.
- Feature cards: 1 Done and 92 Partial out of 151.
- Problems: 38 Fixed, 100 Partial, 4 Blocked, 78 Open. By severity: 4 Critical, 33 High, 173 Medium, 10 Low. Coverage: 155 of 157 features checked.

## Still open
- The live Gemini gateway model still needs a backend check.
- The live pronunciation scorer still needs a backend check.
- Polie live speech-to-text, streaming replies, and verified gloss still need the backend and lexicon pack.
- Yoruba and other African locale ARBs still leave most UI strings in English. Missing keys fall back to English.
- Several UI_PASS FAIL screens already have later code fixes and still need a visual re-review.
- The ten approved onboarding goldens now match the Android screens without Sign in with Apple.
- Learn Words review still asks for Yoruba even when the learner chose another language.
- Direct messages stay closed until the server returns a coarse age band for the other person.
- Sign-in lockout still needs the server.

## Verification
- `flutter test test/navigation/hub_village_test.dart test/screens/social_audio/social_audio_test.dart` passed.
- `flutter test test/services/hybrid_polie/model_router_test.dart test/services/hybrid_polie/batch_processor_test.dart test/games/p1_031_practice_mode_test.dart test/tutor/p1_032_pronunciation_fallback_test.dart` passed.
- `flutter test test/screens/snap/snap_viewer_actions_test.dart` passed (4 tests). Analyze of the snap Dart files: no issues.
- `flutter test test/services/share_progress_gallery_save_test.dart test/screens/social/share_progress_screen_test.dart` passed (7 tests). Analyze of the share Dart files: no issues.
- `flutter test test/screens/feed/x_post_detail_screen_test.dart` passed (4 tests). Analyze of the feed Dart files: no issues.
- `flutter test test/games/p1_031_practice_mode_test.dart test/games/f073_duel_scoring_test.dart` passed (29 tests). Analyze of the duel Dart files: no issues.
- `flutter test test/games/p1_031_practice_mode_test.dart test/tutor/p1_032_pronunciation_fallback_test.dart test/tutor/p022_p023_pronunciation_score_honesty_test.dart test/games/p8_929_echo_karaoke_test.dart test/tutor/p6_028_shadowing_scorer_test.dart` passed (39 tests). Analyze of the tutor and karaoke Dart files: no issues.
- `flutter test test/navigation/hub_speak_test.dart test/screens/ai_chat/polie_consolidation_test.dart` passed (22 tests). Analyze of the Polie Dart files: no warnings or errors.
- `flutter test test/services/gamification/tribes_classroom_join_test.dart` passed (5 tests). Analyze of the tribe join Dart files: no issues.
- `flutter test test/services/chat/dm_safety_policy_test.dart test/screens/social/revived_social_test.dart` passed (15 tests). Analyze of the DM Dart files: no warnings or errors.
- Onboarding and auth focused tests passed (73 tests). Analyze of the touched Dart files: no warnings or errors.
- Full `flutter test` on commit bca03129 finished with exit 1: 3138 passed, 2 failed, 1 skipped. Both failures were in test/screens/contribute/verify_contribute_test.dart.
- After Village Create showed Verify and Contribute again, `flutter test test/screens/contribute/verify_contribute_test.dart test/navigation/hub_village_test.dart` passed (21 tests).
- Full `flutter test` on commit 81508354 finished with exit 1: 3131 passed, 18 failed, 1 skipped. Onboarding tests could not tap "I'm new". Three passport goldens and some onboarding goldens differed. Four offline tests failed on Hive lock errors while another test process held the lock files.
- Onboarding audit walks now follow the current order. `flutter test test/onboarding/unified_audit_test.dart` passed 5 cases. Golden walks no longer miss "I'm new". Ten onboarding goldens still differ because Android hides Sign in with Apple; the images were not regenerated.
- `flutter test test/services/vocabulary_store_test.dart test/services/offline_progress_service_test.dart test/integration/offline_flow_test.dart test/chaos/p12_019_resilience_test.dart` passed (35 tests) when no other test process held the Hive locks.
- `flutter test test/screens/vocabulary/my_words_review_srs_test.dart test/services/chat/chat_room_learning_service_test.dart test/screens/learn/words_tab_test.dart` passed (15 tests). Analyze of the My Words Dart files: no issues.
- `flutter test test/screens/onboarding/placement_honesty_test.dart` passed (7 tests). Analyze of the placement Dart files: no issues.
- `flutter test test/navigation/play_catalog_routes_test.dart test/navigation/hub_play_test.dart` passed (13 tests). Analyze of the Play catalogue Dart files: no warnings or errors.
- `flutter test test/games/gamekit_mastery_results_test.dart test/games/tone_forge/tone_forge_revive_test.dart test/navigation/hub_play_test.dart` passed (27 tests). Analyze of the game shell Dart files: no issues.
- `flutter test test/screens/games/word_match_game_test.dart` passed (3 tests). Analyze of the Word Match Dart files: no issues.
- `flutter test test/screens/games/word_match_audio_game_test.dart` passed (2 tests). Analyze of the Word Match Audio Dart files: no issues.
- `flutter test test/screens/games/fill_in_the_blank_game_test.dart` passed (3 tests). Analyze of the Fill in the Blank Dart files: no issues.
- `flutter test test/screens/games/picture_word_association_screen_test.dart` passed (3 tests). Analyze of the Picture-Word Dart files: no issues.
- `flutter test test/screens/games/memory_map_screen_test.dart` passed (3 tests). Analyze of the Memory Map Dart files: no issues.
- `flutter test test/screens/games/speed_challenge_game_test.dart` passed (3 tests). Analyze of the Speed Challenge Dart files: no issues.
- `flutter test test/screens/games/speed_round_game_test.dart` passed (5 tests). Analyze of the Speed Round Dart files: no issues.
- `flutter test test/screens/games/story_builder_game_test.dart` passed (4 tests). Analyze of the Story Builder Dart files: no issues.
- `flutter test test/screens/games/grammar_detective_game_test.dart` passed (3 tests). Analyze of the Grammar Detective Dart files: no issues.
- `flutter test test/screens/games/grammar_jam_screen_test.dart` passed (2 tests). Analyze of the Grammar Jam Dart files: no issues.
- `flutter test test/screens/games/greeting_diplomacy_screen_test.dart` passed (3 tests). Analyze of the Greeting Diplomacy Dart files: no issues.
- `flutter test test/screens/games/market_bargaining_screen_test.dart` passed (7 tests). Analyze of the Market Bargaining Dart files: no issues.
- `flutter test test/screens/games/quiz_chef_screen_test.dart` passed (3 tests). Analyze of the Quiz Chef Dart files: no issues.
- `flutter test test/screens/games/roleplay_adventure_game_test.dart` passed (3 tests). Analyze of the Roleplay Adventure Dart files: no issues.
- `flutter test test/games/p8_f071_taxi_survival_honesty_test.dart test/games/p8_923_danfo_rush_test.dart` passed (13 tests). Analyze of the Taxi Survival Dart files: no issues.
- `flutter test test/screens/games/tone_trainer_game_test.dart` passed (8 tests). Analyze of the Tone Trainer Dart files: no issues.
- `flutter test test/screens/games/pronunciation_duel_game_test.dart` passed (4 tests). Analyze of the Pronunciation Duel Dart files: no issues.
- `flutter test test/screens/games/pronunciation_game_test.dart` passed (5 tests). Analyze of the Pronunciation Game Dart files: no issues.
- `flutter test test/onboarding/unified_steps_golden_test.dart` passed (7 tests) after the ten approved golden images were updated.
- `flutter test test/games/p8_929_echo_karaoke_test.dart test/games/p145_echo_karaoke_honesty_test.dart` passed (14 tests). Analyze of the Echo Karaoke Dart files: no issues.
- `flutter test test/screens/games/emoji_translator_screen_test.dart` passed (4 tests). Analyze of the Emoji Translator Dart files: no issues.
- `flutter test test/screens/games/elders_blessings_screen_test.dart` passed (4 tests). Analyze of the Elders' Blessings Dart files: no issues.
- `flutter test test/screens/games/folktale_reconstruction_screen_test.dart` passed (4 tests). Analyze of the Folktale Reconstruction Dart files: no issues.
- `flutter test test/screens/games/clan_lineage_story_builder_screen_test.dart` passed (4 tests). Analyze of the Clan Lineage Dart files: no issues.
- `flutter test test/screens/games/conversation_relay_screen_test.dart` passed (4 tests). Analyze of the Conversation Relay Dart files: no issues.
- `flutter test test/screens/games/board_word_games_test.dart` passed (5 tests). Analyze of the Board Word Games Dart files: no issues.
- `flutter test test/screens/games/cultural_games_collection_test.dart` passed (4 tests). Analyze of the Cultural Games collection Dart files: no issues.
- `flutter test test/screens/games/accent_puzzle_game_test.dart` passed (3 tests). Analyze of the Accent Puzzle Dart files: no issues.
- `flutter test test/screens/games/call_response_game_test.dart` passed (3 tests). Analyze of the Call and Response Dart files: no issues.
- `flutter test test/screens/games/cultural_etiquette_game_test.dart` passed (3 tests). Analyze of the Cultural Etiquette Dart files: no issues.
- `flutter test test/screens/games/drum_word_game_test.dart test/games/talking_drum_test.dart test/games/talking_drum_golden_test.dart` passed (12 tests). Analyze of the Drum Word and Talking Drum Dart files: no issues. Goldens were not regenerated.
- `flutter test test/screens/dashboard/continue_learning_honesty_test.dart test/screens/today_home_rewards_honesty_test.dart` passed (10 tests). Analyze of the Today Dart files: no issues.
- `flutter test test/screens/learning/learn_client_honesty_test.dart` passed (4 tests). Analyze of the Learn Dart files: no issues.
- `flutter test test/screens/content/writing_practice_diacritics_test.dart test/screens/learn/words_tab_test.dart test/navigation/hub_learn_test.dart test/screens/learning/learn_dashboards_test.dart` passed (27 tests). Analyze of the practice and culture Dart files: no issues.
- `flutter test test/screens/learning/practice_rest_honesty_test.dart test/models/quiz_bank_test.dart` passed (8 tests). Analyze of the Phrase DNA and quiz Dart files: no issues.
- `flutter test test/screens/tutor/speak_honesty_test.dart test/navigation/hub_speak_test.dart` passed (16 tests). Analyze of the story and dialogue Dart files: no warnings or errors.
- Analyze of the High-fix Dart files: no warnings after the unused import and context-gap fixes.
- Device, nginx, LiveKit token, hosted model URL, and measured APK size are unverified here.

## Needs backend access
- Classroom join: POST /api/tribes/:id/join must reject any tribe with is_classroom true. Classroom membership must use POST /api/tribes/classrooms/join with classroom_code, and the server must apply the stored age band and under-13 guardian consent.
- Direct messages: messagingPolicy.service.ts isUserMinor must treat unknown or missing age as minor. Search, connections, and conversation participants must return a coarse age_band. Until that field is present, the app keeps inbox DMs closed.
- Replies: socket.service.ts must room-check replyToId before loading the quoted message, and group media that includes minors must be screened.
- Village voice messages: GET /api/villages/{lang}/voice-messages must require authentication.
- Sign-in lockout: login must return the same 401 body for an unknown email and a wrong password, count failed attempts per account, delay repeats, and return 429 with Retry-After after the threshold without revealing whether the account exists.
- Daily goals need a goals endpoint. Challenge claims must be verified and rewarded on the server. Quest rewards must come from journey completeNode. Snap streak counts must be computed in socket.service.ts. Reminder pushes must be deduped.
- Live Translate: nginx must allow the Socket.IO WebSocket upgrade, or polling, on admin.lingafriq.com/socket.io. The server must bind live_translate_event to the session token and ignore a client-supplied userId.
- Live Classroom: the LiveKit token endpoint must return a room token for an allowed learner.
- Point and Say: host point_say_mobilenetv4.tflite at the model URL the app downloads after install.
- Polie: the gateway must transcribe hold-to-talk audio and stream replies from the Gemini path, not llama-3.3.
- Passkeys: publish the Apple associated-domain file and the Android assetlinks file for lingafriq.com.

## Blocked
Admin and backend repos are not visible. No PAT, SSH, or copied keys were used.
