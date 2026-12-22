import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/feed_post_model.dart';
import 'package:lingafriq/providers/x_feed_provider.dart';
import 'package:lingafriq/screens/feed/x_post_detail_screen.dart';

FeedPostModel _post({
  String id = 'post-1',
  String content = 'Hello from the feed',
  bool isBookmarked = false,
}) {
  return FeedPostModel(
    id: id,
    authorId: 'author-1',
    content: content,
    type: 'text',
    likeCount: 2,
    replyCount: 1,
    repostCount: 0,
    viewCount: 4,
    authorDisplayName: 'Amina',
    authorUsername: 'amina',
    isBookmarked: isBookmarked,
  );
}

class _FakeXFeedNotifier extends XFeedNotifier {
  _FakeXFeedNotifier(this.seed);

  final XFeedState seed;
  int loadPostCalls = 0;
  int bookmarkCalls = 0;
  int repostCalls = 0;
  String? lastLoadedId;

  @override
  XFeedState build() => seed;

  @override
  Future<void> loadPostById(String postId) async {
    loadPostCalls += 1;
    lastLoadedId = postId;
  }

  @override
  Future<void> toggleBookmark(String postId) async {
    bookmarkCalls += 1;
    final current = state.detailPost ??
        state.posts.cast<FeedPostModel?>().firstWhere(
              (p) => p?.id == postId,
              orElse: () => null,
            );
    if (current == null) return;
    final next = current.copyWith(isBookmarked: !current.isBookmarked);
    state = state.copyWith(
      detailPost: next,
      posts: [
        for (final post in state.posts) post.id == postId ? next : post,
      ],
    );
  }

  @override
  Future<void> toggleRepost(String postId) async {
    repostCalls += 1;
  }

  @override
  Future<void> toggleLike(String postId) async {}
}

XFeedState _state({
  List<FeedPostModel> posts = const [],
  FeedPostModel? detailPost,
  String? detailPostId,
  bool detailLoading = false,
  String? detailError,
}) {
  return XFeedState.initial().copyWith(
    posts: posts,
    detailPost: detailPost,
    detailPostId: detailPostId,
    detailLoading: detailLoading,
    detailError: detailError,
  );
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  required _FakeXFeedNotifier notifier,
  String postId = 'post-1',
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        xFeedProvider.overrideWith(() => notifier),
      ],
      child: MaterialApp(
        home: XPostDetailScreen(postId: postId),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') return null;
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': ''};
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('FeedPostModel parses bookmark flags from API payloads', () {
    final bookmarked = FeedPostModel.fromJson({
      '_id': 'p1',
      'author_id': 'a1',
      'content': 'Saved',
      'bookmarked': true,
    });
    final notBookmarked = FeedPostModel.fromJson({
      'id': 'p2',
      'authorId': 'a1',
      'content': 'Open',
    });

    expect(bookmarked.isBookmarked, isTrue);
    expect(notBookmarked.isBookmarked, isFalse);
  });

  testWidgets('detail actions are bookmark, copy, share, and repost', (tester) async {
    final post = _post();
    final notifier = _FakeXFeedNotifier(
      _state(posts: [post], detailPost: post, detailPostId: post.id),
    );

    await _pumpDetail(tester, notifier: notifier);

    expect(find.byTooltip('Bookmark'), findsOneWidget);
    expect(find.byTooltip('Copy'), findsOneWidget);
    expect(find.byTooltip('Share'), findsOneWidget);
    expect(find.byTooltip('Repost'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
    expect(find.byIcon(Icons.copy_outlined), findsOneWidget);

    await tester.tap(find.byTooltip('Copy'));
    await tester.pump();
    expect(find.text('Post copied'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(Scaffold))).hideCurrentSnackBar();
    await tester.pump();

    await tester.tap(find.byTooltip('Bookmark'));
    await tester.pump();
    expect(notifier.bookmarkCalls, 1);
    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    expect(find.text('Bookmarked'), findsOneWidget);

    await tester.tap(find.byTooltip('Repost'));
    await tester.pump();
    expect(notifier.repostCalls, 1);
  });

  testWidgets('cold-start detail fetches the post by id', (tester) async {
    final notifier = _FakeXFeedNotifier(_state());

    await _pumpDetail(tester, notifier: notifier, postId: 'cold-9');

    expect(notifier.loadPostCalls, 1);
    expect(notifier.lastLoadedId, 'cold-9');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Post unavailable'), findsNothing);
  });

  testWidgets('empty post content stays unlabeled', (tester) async {
    final post = _post(content: '');
    final notifier = _FakeXFeedNotifier(
      _state(posts: [post], detailPost: post, detailPostId: post.id),
    );

    await _pumpDetail(tester, notifier: notifier);

    expect(find.text('(empty post)'), findsNothing);
    expect(find.text('Hello from the feed'), findsNothing);
  });

  testWidgets('missing engagement counts stay unlabeled on detail', (tester) async {
    const post = FeedPostModel(
      id: 'post-missing',
      authorId: 'author-1',
      content: 'Stored body without counts',
      type: 'text',
      authorDisplayName: 'Amina',
      authorUsername: 'amina',
    );
    final notifier = _FakeXFeedNotifier(
      _state(posts: [post], detailPost: post, detailPostId: post.id),
    );

    await _pumpDetail(tester, notifier: notifier, postId: post.id);

    expect(find.text('Stored body without counts'), findsOneWidget);
    expect(find.textContaining('likes'), findsNothing);
    expect(find.textContaining('replies'), findsNothing);
    expect(find.textContaining('views'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('(empty post)'), findsNothing);
  });

  testWidgets('stored zero engagement still shows on detail', (tester) async {
    const post = FeedPostModel(
      id: 'post-zero',
      authorId: 'author-1',
      content: 'Stored body with zero counts',
      type: 'text',
      likeCount: 0,
      replyCount: 0,
      repostCount: 0,
      viewCount: 0,
      authorDisplayName: 'Amina',
      authorUsername: 'amina',
    );
    final notifier = _FakeXFeedNotifier(
      _state(posts: [post], detailPost: post, detailPostId: post.id),
    );

    await _pumpDetail(tester, notifier: notifier, postId: post.id);

    expect(find.text('Stored body with zero counts'), findsOneWidget);
    expect(find.text('0 likes · 0 replies · 0 views'), findsOneWidget);
  });

  testWidgets('failed cold-start detail shows error and retry', (tester) async {
    final notifier = _FakeXFeedNotifier(
      _state(
        detailPostId: 'missing-1',
        detailError: 'Could not load this post.',
      ),
    );

    await _pumpDetail(tester, notifier: notifier, postId: 'missing-1');

    expect(find.text('Could not load this post'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Post unavailable'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(notifier.loadPostCalls, 2);
    expect(notifier.lastLoadedId, 'missing-1');
  });
}
