import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/village/circle_stories_screen.dart';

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

Future<void> _pumpStories(
  WidgetTester tester, {
  Future<Map<String, dynamic>> Function(String circleId)? storiesLoader,
  Future<Map<String, dynamic>> Function({
    required String circleId,
    required String languageTag,
    required String mediaKind,
    required List<int> mediaBytes,
    String caption,
  })? storyPoster,
  ProfileModel? signedIn,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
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
            builder: (_, __) => CircleStoriesScreen(
              circleId: 'circle-1',
              storiesLoader: storiesLoader ??
                  (_) async => {'ok': true, 'stories': <Map<String, dynamic>>[]},
              storyPoster: storyPoster,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CircleStoriesScreen shows copy warning and empty state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                circleName: 'Yoruba circle',
                storiesLoader: (_) async => {'ok': true, 'stories': []},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Circle stories'), findsOneWidget);
    expect(find.textContaining('Screenshots and reshares'), findsOneWidget);
    expect(find.textContaining('No stories yet'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('CircleStoriesScreen lists story row', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                storiesLoader: (_) async => {
                  'ok': true,
                  'stories': [
                    {
                      'id': 's1',
                      'uploader_display': 'Amara',
                      'language_tag': 'yo',
                      'caption': 'Ẹ kú àárọ̀',
                      'media_kind': 'image',
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amara'), findsOneWidget);
    expect(find.text('Ẹ kú àárọ̀'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('missing or blank uploader stays unlabeled', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                storiesLoader: (_) async => {
                  'ok': true,
                  'stories': [
                    {
                      'id': 's-missing-uploader',
                      'language_tag': 'ig',
                      'caption': 'Ndewo',
                      'media_kind': 'image',
                    },
                    {
                      'id': 's-blank-uploader',
                      'uploader_display': '   ',
                      'language_tag': 'ha',
                      'caption': 'Sannu',
                      'media_kind': 'image',
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ndewo'), findsOneWidget);
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('User'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('stored uploader name still shows', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                storiesLoader: (_) async => {
                  'ok': true,
                  'stories': [
                    {
                      'id': 's-named',
                      'uploader_display': 'Amara',
                      'language_tag': 'yo',
                      'caption': 'Ẹ kú àárọ̀',
                      'media_kind': 'image',
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amara'), findsOneWidget);
    expect(find.text('Learner'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('missing or blank language does not default to yo', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                storiesLoader: (_) async => {
                  'ok': true,
                  'stories': [
                    {
                      'id': 's-missing-lang',
                      'uploader_display': 'Amara',
                      'caption': 'Ẹ kú àárọ̀',
                      'media_kind': 'image',
                    },
                    {
                      'id': 's-blank-lang',
                      'uploader_display': 'Kofi',
                      'language_tag': '  ',
                      'caption': 'Akwaaba',
                      'media_kind': 'image',
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amara'), findsOneWidget);
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('YO'), findsNothing);
    expect(find.textContaining('Yoruba'), findsNothing);
    expect(find.text('L'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('failed load shows Retry, not Try again', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => CircleStoriesScreen(
                circleId: 'circle-1',
                storiesLoader: (_) async => {
                  'ok': false,
                  'stories': <Map<String, dynamic>>[],
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Learner'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  });

  testWidgets('composer does not default a new story to yo', (tester) async {
    String? postedLanguage;
    await _pumpStories(
      tester,
      signedIn: _learner(),
      storyPoster: ({
        required circleId,
        required languageTag,
        required mediaKind,
        required mediaBytes,
        caption = '',
      }) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Add story'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a language'), findsOneWidget);
    expect(find.text('YO'), findsNothing);
    expect(find.textContaining('Yoruba'), findsNothing);

    await tester.tap(find.text('Post demo photo'));
    await tester.pumpAndSettle();

    expect(postedLanguage, isNull);
    expect(find.text('Share a story'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('composer uses stored learner language including yo', (tester) async {
    String? postedLanguage;
    await _pumpStories(
      tester,
      signedIn: _learner(learningLanguage: 'yo'),
      storyPoster: ({
        required circleId,
        required languageTag,
        required mediaKind,
        required mediaBytes,
        caption = '',
      }) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Add story'));
    await tester.pumpAndSettle();

    expect(find.text('YO'), findsOneWidget);

    await tester.tap(find.text('Post demo photo'));
    await tester.pumpAndSettle();

    expect(postedLanguage, 'yo');

    await _unmount(tester);
  });

  testWidgets('composer posts an explicit learner language choice', (tester) async {
    String? postedLanguage;
    await _pumpStories(
      tester,
      signedIn: _learner(),
      storyPoster: ({
        required circleId,
        required languageTag,
        required mediaKind,
        required mediaBytes,
        caption = '',
      }) async {
        postedLanguage = languageTag;
        return {'ok': true};
      },
    );

    await tester.tap(find.text('Add story'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IG').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Post demo photo'));
    await tester.pumpAndSettle();

    expect(postedLanguage, 'ig');

    await _unmount(tester);
  });

  testWidgets('failed post shows Retry, not Try again or offline load copy', (
    tester,
  ) async {
    var submitCount = 0;
    await _pumpStories(
      tester,
      signedIn: _learner(learningLanguage: 'ig'),
      storyPoster: ({
        required circleId,
        required languageTag,
        required mediaKind,
        required mediaBytes,
        caption = '',
      }) async {
        submitCount += 1;
        throw Exception('post failed');
      },
    );

    await tester.tap(find.text('Add story'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post demo photo'));
    await tester.pumpAndSettle();

    expect(submitCount, 1);
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('Try again'), findsNothing);
    expect(find.text(kStoriesOffline), findsNothing);
    expect(find.textContaining('You are offline'), findsNothing);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await tester.pumpAndSettle();

    expect(submitCount, 2);
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsOneWidget);
    expect(find.textContaining('Try again'), findsNothing);
    expect(find.text(kStoriesOffline), findsNothing);

    await _unmount(tester);
  });
}
