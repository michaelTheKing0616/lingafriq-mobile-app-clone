import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/village/square_screen.dart';
import 'package:lingafriq/services/capability_gate.dart';

CapabilityGate _adultGate() {
  return CapabilityGate(
    get: (_) async => {
      'ok': true,
      'capabilities': {
        'is_minor': false,
        'public_snap_feed': true,
      },
    },
  );
}

ProfileModel _learner({
  int id = 7,
  String? learningLanguage,
}) {
  return ProfileModel(
    id: id,
    email: 'learner@example.com',
    username: 'learner',
    first_name: 'Amina',
    last_name: 'Yusuf',
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
    learningLanguage: learningLanguage,
  );
}

class _SignedInLearner extends UserProvider {
  _SignedInLearner(this.profile);

  final ProfileModel profile;

  @override
  ProfileModel? build() => profile;
}

Future<void> _pumpSquare(
  WidgetTester tester, {
  required CapabilityGate gate,
  Future<Map<String, dynamic>> Function()? feedLoader,
  Future<Map<String, dynamic>> Function({
    required String languageTag,
    required String body,
  })? poster,
  ProfileModel? signedIn,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (signedIn != null)
          userProvider.overrideWith(() => _SignedInLearner(signedIn)),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, __) => SquareScreen(
              capabilityGate: gate,
              feedLoader: feedLoader,
              poster: poster,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
  await tester.pump();
}

void _expectNoInventedAuthor() {
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Someone'), findsNothing);
  expect(find.text('Anonymous'), findsNothing);
}

Map<String, dynamic> _emptyFeed() => {
      'ok': true,
      'read_only': false,
      'posts': <Map<String, dynamic>>[],
    };

Map<String, dynamic> _yoFeed() => {
      'ok': true,
      'read_only': false,
      'posts': [
        {
          'id': 'p1',
          'author_display': 'Amara',
          'author_object_id': 'abc',
          'language_tag': 'yo',
          'body': 'Ẹ kú àárọ̀',
        },
      ],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SquareScreen minor-blocked state', (tester) async {
    final gate = CapabilityGate(
      get: (_) async => {
        'ok': true,
        'capabilities': {
          'is_minor': true,
          'public_snap_feed': false,
          'snaps': false,
          'ads': false,
          'purchases': false,
        },
      },
    );

    await _pumpSquare(tester, gate: gate);

    expect(find.text('Language Square'), findsOneWidget);
    expect(find.textContaining('public Square'), findsOneWidget);
    expect(find.text('Share'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('SquareScreen shows feed with language tag', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(),
      feedLoader: () async => _yoFeed(),
    );

    expect(find.text('YO'), findsOneWidget);
    expect(find.text('Amara'), findsOneWidget);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('missing or blank author stays unlabeled', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-missing-author',
            'author_object_id': 'abc',
            'language_tag': 'ig',
            'body': 'Ndewo',
          },
          {
            'id': 'p-blank-author',
            'author_display': '   ',
            'author_object_id': 'def',
            'language_tag': 'ha',
            'body': 'Sannu',
          },
        ],
      },
    );

    expect(find.text('Ndewo'), findsOneWidget);
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('IG'), findsOneWidget);
    expect(find.text('HA'), findsOneWidget);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });

  testWidgets('stored author still shows', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => _yoFeed(),
    );

    expect(find.text('Amara'), findsOneWidget);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });

  testWidgets('missing or blank language does not default to yo', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(),
      feedLoader: () async => {
        'ok': true,
        'read_only': false,
        'posts': [
          {
            'id': 'p-missing-lang',
            'author_display': 'Amara',
            'author_object_id': 'abc',
            'body': 'Ẹ kú àárọ̀',
          },
          {
            'id': 'p-blank-lang',
            'author_display': 'Kofi',
            'author_object_id': 'def',
            'language_tag': '  ',
            'body': 'Akwaaba',
          },
        ],
      },
    );

    expect(find.text('Amara'), findsOneWidget);
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('Ẹ kú àárọ̀'), findsOneWidget);
    expect(find.text('Akwaaba'), findsOneWidget);
    expect(find.text('YO'), findsNothing);
    expect(find.textContaining('Yoruba'), findsNothing);
    expect(find.textContaining('Yorùbá'), findsNothing);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsNothing);
    expect(find.bySemanticsLabel('Open Tone Lens for Akwaaba'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('stored yo still uses the stored language', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(),
      feedLoader: () async => _yoFeed(),
    );

    expect(find.text('YO'), findsOneWidget);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('failed load shows Retry, not Try again', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => {
        'ok': false,
        'posts': <Map<String, dynamic>>[],
      },
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Amara'), findsNothing);
    _expectNoInventedAuthor();

    await _unmount(tester);
  });

  testWidgets('missing signed-in id keeps Tone Lens unavailable', (tester) async {
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      feedLoader: () async => _yoFeed(),
    );

    expect(find.text('YO'), findsOneWidget);
    expect(find.text('Amara'), findsOneWidget);
    expect(find.bySemanticsLabel('Open Tone Lens for Ẹ'), findsNothing);
    expect(find.text('Share'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('composer does not default a new post to yo', (tester) async {
    String? postedLanguage;
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(),
      feedLoader: () async => _emptyFeed(),
      poster: ({required languageTag, required body}) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a language'), findsOneWidget);
    expect(find.text('YO'), findsNothing);
    expect(find.textContaining('Yoruba'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Ndewo');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(postedLanguage, isNull);
    expect(find.text('Share a phrase'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('composer uses stored learner language including yo', (tester) async {
    String? postedLanguage;
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(learningLanguage: 'yo'),
      feedLoader: () async => _emptyFeed(),
      poster: ({required languageTag, required body}) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    expect(find.text('YO'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ẹ kú àárọ̀');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(postedLanguage, 'yo');

    await _unmount(tester);
  });

  testWidgets('composer posts an explicit learner language choice', (tester) async {
    String? postedLanguage;
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(),
      feedLoader: () async => _emptyFeed(),
      poster: ({required languageTag, required body}) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IG').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Ndewo');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(postedLanguage, 'ig');

    await _unmount(tester);
  });

  testWidgets('failed post shows tappable Retry that submits again', (tester) async {
    var attempts = 0;
    await _pumpSquare(
      tester,
      gate: _adultGate(),
      signedIn: _learner(learningLanguage: 'ig'),
      feedLoader: () async => _emptyFeed(),
      poster: ({required languageTag, required body}) async {
        attempts += 1;
        if (attempts == 1) {
          throw Exception('post failed');
        }
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ndewo');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(attempts, 1);
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsWidgets);
    expect(find.textContaining('Try again'), findsNothing);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry').hitTestable());
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Share a phrase'), findsNothing);

    await _unmount(tester);
  });
}
