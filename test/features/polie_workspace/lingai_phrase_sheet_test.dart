import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/config/sync_outbox_operation_types.dart';
import 'package:lingafriq/db/app_database.dart';
import 'package:lingafriq/features/polie_workspace/lingai_phrase_details.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_phrase_actions.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_phrase_sheet.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/learning/lingai_saved_phrase_outbox.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_worker.dart';
import 'package:lingafriq/widgets/tone_lens.dart';
import 'package:shared_preferences/shared_preferences.dart';

VerifiedLexeme _lexeme({String status = 'native_verified'}) =>
    VerifiedLexeme.fromApiJson({
      'id': 'yo.lex.omi',
      'verification_status': status,
      'lemma': 'omi',
      'senses': [
        {'gloss_en': 'water'},
      ],
      'tone_pattern': ['M', 'M'],
      'syllables': ['o', 'mi'],
    });

LingAiPhrase _phrase({bool translated = true}) => LingAiPhrase(
  reply: 'Mo fẹ́ **omi**',
  language: 'Yoruba',
  translations: [
    if (translated)
      const ConversationTranslation(
        lang: 'en',
        label: 'English',
        text: 'I want water',
      ),
  ],
  vocab: const [ConversationVocab(word: 'omi', meaning: 'some water')],
);

class _Queue implements SavedPhraseQueue, OutboxTransport {
  _Queue(this.store);

  final OutboxService store;
  bool online = false;
  int status = 201;
  final List<Map<String, dynamic>> sent = [];

  @override
  Future<String> add(Map<String, dynamic> payload) async =>
      (await store.enqueue(
        type: kLivingDictionaryAddOutboxType,
        payload: payload,
        idempotencyKey: DurableOutbox.idempotencyKeyFor(
          kLivingDictionaryAddOutboxType,
          payload,
        ),
      )).id;

  @override
  Future<void> flush() async {
    if (!online) return;
    await OutboxWorker(
      store: store,
      transport: this,
      random: Random(1),
    ).flush();
  }

  @override
  OutboxRecord? find(String id) => store.byId(id);

  @override
  Future<OutboxBatchResponse> push(List<OutboxRecord> batch) async =>
      OutboxBatchResponse(
        statusCode: 200,
        results: [
          for (final row in batch)
            await deliverSavedPhrase(
              row,
              post: (path, body) async {
                expect(path, '/api/v2/learning/living-dictionary/entries');
                sent.add(body);
                return Response<dynamic>(
                  requestOptions: RequestOptions(path: path),
                  statusCode: status,
                  data: {
                    'success': status == 201,
                    'entry': {'id': 'e1'},
                  },
                );
              },
            ),
        ],
      );
}

Widget _host(Widget child, {double scale = 1, bool dark = false}) =>
    MaterialApp(
      locale: const Locale('en'),
      theme: dark ? ThemeData.dark() : ThemeData.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(body: child),
    );

Future<Set<String>?> _yorubaTones() async => {'H', 'M', 'L', 'R', 'F'};

Future<VerifiedLexeme?> _lookUp(String word) async =>
    word == 'omi' ? _lexeme() : null;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('phrase details', () {
    test('words keep their marks in every script', () {
      expect(lingAiPhraseWords('Ẹ kú àárọ̀, ẹ!'), ['Ẹ', 'kú', 'àárọ̀']);
      expect(lingAiPhraseWords('ሰላም ነው'), ['ሰላም', 'ነው']);
      expect(lingAiPhraseWords('ɓaƙo ɗan'), ['ɓaƙo', 'ɗan']);
      expect(lingAiPlainPhrase('**Ẹ kú** [àbọ̀](x)'), 'Ẹ kú àbọ̀');
    });

    test('an explained expression stays whole', () {
      final phrase = LingAiPhrase(
        reply: 'Ẹ jọ̀wọ́, fún mi ní omi',
        language: 'Yoruba',
        translations: const [],
        vocab: const [ConversationVocab(word: 'Ẹ jọ̀wọ́', meaning: 'please')],
      );
      expect(phrase.firstWord, 'Ẹ jọ̀wọ́');
      expect(phrase.replyMeaningOf('Ẹ jọ̀wọ́'), 'please');
      expect(phrase.replyMeaningOf('Ẹ'), isNull);
    });

    test('English replies and unnamed languages have no phrase view', () {
      bool available(String replyLanguage, [String language = 'Yoruba']) =>
          lingAiPhraseDetailsAvailable(
            reply: 'Báwo ni',
            language: language,
            replyLanguage: replyLanguage,
          );
      expect(available('target'), isTrue);
      expect(available('english'), isFalse);
      expect(available('target', ' '), isFalse);
    });

    test('written tones skip unmarked letters and foreign tones', () {
      expect(lingAiWrittenTones('àárọ̀', {'H', 'M', 'L'}), [
        ('à', 'L'),
        ('á', 'H'),
        ('ọ̀', 'L'),
      ]);
      expect(lingAiWrittenTones('kâ', {'H', 'L'}), isEmpty);
    });

    test('the bundled register decides which languages show tones', () async {
      expect(lingAiLexiconCode('Yoruba'), 'yo');
      expect(await lingAiAllowedTones('yo'), contains('M'));
      expect(await lingAiAllowedTones('sw'), isEmpty);
      expect(await lingAiAllowedTones('xx'), isNull);
    });

    test('unreviewed lexicon rows are not shown as checked', () {
      final d = lingAiWordDetails(
        word: 'omi',
        lexeme: _lexeme(status: 'draft'),
        replyMeaning: 'some water',
        allowedTones: {'H', 'M', 'L'},
      );
      expect(d.meaning, 'some water');
      expect(d.isMeaningReviewed, isFalse);
      expect(d.tones, isEmpty);
    });
  });

  group('saved phrase outbox', () {
    late LingAfriqDatabase db;
    late _Queue queue;
    late LingAiSavedPhraseOutbox outbox;

    Future<SavedPhraseResult> save() => outbox.save(
      language: 'Yoruba',
      phrase: ' Mo fẹ́ omi ',
      translation: 'I want water',
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        JourneyAccountScope.ownerKey: '7',
      });
      db = LingAfriqDatabase.memory();
      final store = OutboxService();
      await store.open(db);
      queue = _Queue(store);
      outbox = LingAiSavedPhraseOutbox(queue: queue);
    });

    tearDown(() => db.close());

    test('an offline save survives a restart and syncs later', () async {
      expect(await save(), SavedPhraseResult.queued);
      expect(await save(), SavedPhraseResult.queued);

      final reopened = OutboxService();
      await reopened.open(db);
      expect(reopened.pendingCount, 1);

      final later = _Queue(reopened)..online = true;
      await later.flush();
      expect(reopened.pendingCount, 0);
      expect(later.sent.single, {
        'language': 'Yoruba',
        'lemma': 'Mo fẹ́ omi',
        'translation': 'I want water',
        'idiom': false,
        'entrySource': 'conversation',
        'reviewStatus': 'unreviewed',
        'consentAcknowledged': true,
      });
    });

    test('an online save is reported as synced', () async {
      queue.online = true;
      expect(await save(), SavedPhraseResult.synced);
    });

    test(
      'a refused phrase is rejected and a server error stays queued',
      () async {
        queue
          ..online = true
          ..status = 400;
        expect(await save(), SavedPhraseResult.rejected);
        queue.status = 503;
        expect(
          await outbox.save(language: 'Yoruba', phrase: 'Báwo ni'),
          SavedPhraseResult.queued,
        );
      },
    );

    test('a phrase never syncs into another account', () async {
      await save();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(JourneyAccountScope.ownerKey, '8');
      queue.online = true;
      await queue.flush();
      expect(queue.sent, isEmpty);
      expect(queue.store.pendingCount, 1);
    });

    test('saving without an account fails', () async {
      SharedPreferences.setMockInitialValues({});
      await expectLater(save(), throwsStateError);
    });
  });

  group('phrase sheet', () {
    testWidgets('shows the reply meaning and the tones of the picked word', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LingAiPhraseSheet(
            phrase: _phrase(),
            lookUp: _lookUp,
            loadTones: _yorubaTones,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('I want water'), findsOneWidget);
      expect(find.text('water'), findsOneWidget);
      expect(find.text('Tone Lens'), findsOneWidget);
      expect(find.byType(ToneLens), findsNWidgets(2));
      expect(find.text('Mid'), findsNWidgets(2));

      await tester.tap(find.byKey(LingAiPhraseSheet.wordKey('fẹ́')));
      await tester.pumpAndSettle();
      expect(find.text('High'), findsOneWidget);
      expect(find.text('Read from the marks on this word'), findsOneWidget);
      expect(
        find.text('We have no checked meaning for this word yet.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed lookup says so and can be retried', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _host(
          LingAiPhraseSheet(
            phrase: _phrase(translated: false),
            lookUp: (word) async {
              if (calls++ == 0) throw StateError('offline');
              return _lexeme();
            },
            loadTones: _yorubaTones,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('LingAI did not send a meaning for this phrase.'),
        findsOneWidget,
      );
      expect(find.textContaining('could not reach'), findsOneWidget);
      await tester.tap(find.byKey(LingAiPhraseSheet.wordKey('omi')));
      await tester.pumpAndSettle();
      expect(find.text('water'), findsOneWidget);
    });

    testWidgets('save reports failure, then a queued save', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _host(
          LingAiPhraseSheet(
            phrase: _phrase(),
            lookUp: _lookUp,
            loadTones: _yorubaTones,
            save: (phrase) async {
              if (calls++ == 0) throw StateError('disk full');
              return SavedPhraseResult.queued;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(LingAiPhraseSheet.saveKey));
      await tester.pumpAndSettle();
      expect(
        find.text('We could not save this phrase. Try again.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(LingAiPhraseSheet.saveKey));
      await tester.pumpAndSettle();
      expect(find.textContaining('Saved on this phone'), findsOneWidget);
      expect(find.byKey(LingAiPhraseSheet.saveKey), findsNothing);
    });

    testWidgets('the quick save under a reply reports a failure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          LingAiSavePhraseButton(
            phrase: _phrase(),
            save: (phrase) async => throw StateError('disk full'),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Save phrase'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text('We could not save this phrase. Try again.'),
        findsOneWidget,
      );
    });

    testWidgets('fits at 200 percent text in dark mode', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          LingAiPhraseSheet(
            phrase: _phrase(),
            lookUp: _lookUp,
            loadTones: _yorubaTones,
          ),
          scale: 2,
          dark: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final chip = tester.getSize(find.byKey(LingAiPhraseSheet.wordKey('Mo')));
      expect(chip.height, greaterThanOrEqualTo(48));
      expect(chip.width, greaterThanOrEqualTo(48));
    });
  });
}
