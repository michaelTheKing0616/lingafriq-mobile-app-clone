import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/persona_missions/persona_missions_hub_screen.dart';
import 'package:lingafriq/services/content/persona_mission_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

const String _yorubaMission = 'The Royal Messenger';
const String _hausaMission = 'The Caravan Trader';

class _SeededUserProvider extends UserProvider {
  _SeededUserProvider(this._user);

  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

class _RecordingPersonaMissionService extends PersonaMissionService {
  final List<String> loadedLanguages = <String>[];
  int loadAttempts = 0;
  bool failLoads = false;

  @override
  Future<List<PersonaMission>> missionsForLanguage(String language) async {
    loadAttempts += 1;
    loadedLanguages.add(language);
    if (failLoads) {
      throw Exception('persona missions unavailable');
    }
    return super.missionsForLanguage(language);
  }
}

ProfileModel _learner({String? learningLanguage}) {
  return ProfileModel(
    id: 1,
    email: 'ada@example.com',
    username: 'ada',
    first_name: 'Ada',
    last_name: 'Okeke',
    is_current_user: true,
    rank: 1,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
    learningLanguage: learningLanguage,
  );
}

Widget _host(Widget child, {List<Override> overrides = const <Override>[]}) {
  return ProviderScope(
    overrides: overrides,
    retry: (_, _) => null,
    child: ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Future<void> _drain(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.text('Loading...').evaluate().isEmpty) {
      break;
    }
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

void _expectNoYorubaMissions() {
  expect(find.text(_yorubaMission), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // rootBundle caches asset futures; one settled in an earlier test's
    // fake-async zone never completes for the next pump.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('blank language stays unlabeled and does not become yoruba', () {
    expect(personaMissionsLanguageKey(null), isNull);
    expect(personaMissionsLanguageKey(''), isNull);
    expect(personaMissionsLanguageKey('   '), isNull);
    expect(personaMissionsLanguageKey('hausa'), 'hausa');
    expect(personaMissionsLanguageKey('yoruba'), 'yoruba');
    expect(personaMissionsLanguageKey('Yoruba'), 'yoruba');
    expect(personaMissionsLanguageKey('yo'), 'yoruba');
  });

  testWidgets('missing language does not load Yoruba missions', (tester) async {
    final _RecordingPersonaMissionService service =
        _RecordingPersonaMissionService();
    await tester.pumpWidget(
      _host(
        const PersonaMissionsHubScreen(),
        overrides: <Override>[
          personaMissionServiceProvider.overrideWith((ref) => service),
        ],
      ),
    );
    await _drain(tester);

    expect(service.loadedLanguages, isEmpty);
    expect(find.text('Unavailable'), findsOneWidget);
    _expectNoYorubaMissions();
    expect(find.text(_hausaMission), findsNothing);
    expect(find.text('Retry'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('blank stored language does not load Yoruba missions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': '   ',
    });
    final _RecordingPersonaMissionService service =
        _RecordingPersonaMissionService();
    await tester.pumpWidget(
      _host(
        const PersonaMissionsHubScreen(),
        overrides: <Override>[
          personaMissionServiceProvider.overrideWith((ref) => service),
        ],
      ),
    );
    await _drain(tester);

    expect(service.loadedLanguages, isEmpty);
    expect(find.text('Unavailable'), findsOneWidget);
    _expectNoYorubaMissions();
    await _unmount(tester);
  });

  testWidgets('stored hausa still loads Hausa missions', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await tester.pumpWidget(_host(const PersonaMissionsHubScreen()));
    await _drain(tester);

    expect(find.text(_hausaMission), findsOneWidget);
    expect(find.text(_yorubaMission), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored yoruba still loads Yoruba missions', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await tester.pumpWidget(_host(const PersonaMissionsHubScreen()));
    await _drain(tester);

    expect(find.text(_yorubaMission), findsOneWidget);
    expect(find.text(_hausaMission), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored yo still loads Yoruba missions', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
    });
    final _RecordingPersonaMissionService service =
        _RecordingPersonaMissionService();
    await tester.pumpWidget(
      _host(
        const PersonaMissionsHubScreen(),
        overrides: <Override>[
          personaMissionServiceProvider.overrideWith((ref) => service),
        ],
      ),
    );
    await _drain(tester);

    expect(service.loadedLanguages, contains('yoruba'));
    expect(service.loadedLanguages, isNot(contains('yo')));
    expect(find.text(_yorubaMission), findsOneWidget);
    expect(find.text('Unavailable'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('profile hausa still loads Hausa missions', (tester) async {
    await tester.pumpWidget(
      _host(
        const PersonaMissionsHubScreen(),
        overrides: <Override>[
          userProvider.overrideWith(
            () => _SeededUserProvider(_learner(learningLanguage: 'hausa')),
          ),
        ],
      ),
    );
    await _drain(tester);

    expect(find.text(_hausaMission), findsOneWidget);
    expect(find.text(_yorubaMission), findsNothing);
    await _unmount(tester);
  });

  testWidgets('explicit initialLanguage wins over stored yoruba', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await tester.pumpWidget(
      _host(const PersonaMissionsHubScreen(initialLanguage: 'hausa')),
    );
    await _drain(tester);

    expect(find.text(_hausaMission), findsOneWidget);
    expect(find.text(_yorubaMission), findsNothing);
    await _unmount(tester);
  });

  testWidgets('failed language load shows Retry and Retry reruns the load', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      _host(
        PersonaMissionsHubScreen(
          loadLanguage: () async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('language store unavailable');
            }
            return 'hausa';
          },
        ),
      ),
    );
    await _drain(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(find.text(_hausaMission), findsNothing);
    _expectNoYorubaMissions();

    await tester.tap(find.text('Retry'));
    await _drain(tester);

    expect(attempts, 2);
    expect(find.text('Retry'), findsNothing);
    expect(find.text(_hausaMission), findsOneWidget);
    expect(find.text(_yorubaMission), findsNothing);
    await _unmount(tester);
  });

  testWidgets(
    'failed missions load shows Retry and Retry reruns the same language',
    (tester) async {
      final _RecordingPersonaMissionService service =
          _RecordingPersonaMissionService()..failLoads = true;
      await tester.pumpWidget(
        _host(
          const PersonaMissionsHubScreen(initialLanguage: 'hausa'),
          overrides: <Override>[
            personaMissionServiceProvider.overrideWith((ref) => service),
          ],
        ),
      );
      await _drain(tester);

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.text(_hausaMission), findsNothing);
      expect(find.text(_yorubaMission), findsNothing);
      final int attemptsAfterFailure = service.loadAttempts;
      expect(attemptsAfterFailure, greaterThanOrEqualTo(1));
      expect(service.loadedLanguages, everyElement('hausa'));

      service.failLoads = false;
      await tester.tap(find.text('Retry'));
      await _drain(tester);

      expect(service.loadAttempts, greaterThan(attemptsAfterFailure));
      expect(service.loadedLanguages, everyElement('hausa'));
      expect(find.text('Retry'), findsNothing);
      expect(find.text(_hausaMission), findsOneWidget);
      expect(find.text(_yorubaMission), findsNothing);
      await _unmount(tester);
    },
  );
}
