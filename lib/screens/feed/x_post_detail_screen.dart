import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/feed_post_model.dart';
import 'package:lingafriq/providers/x_feed_provider.dart';
import 'package:lingafriq/screens/feed/ui/x_theme.dart';
import 'package:share_plus/share_plus.dart';

class XPostDetailScreen extends ConsumerStatefulWidget {
  const XPostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<XPostDetailScreen> createState() => _XPostDetailScreenState();
}

class _XPostDetailScreenState extends ConsumerState<XPostDetailScreen> {
  final _replyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadPost();
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() {
    return ref.read(xFeedProvider.notifier).loadPostById(widget.postId);
  }

  FeedPostModel? _resolvePost(XFeedState state) {
    if (state.detailPostId == widget.postId && state.detailPost != null) {
      return state.detailPost;
    }
    final selected = state.posts.where((p) => p.id == widget.postId).toList();
    return selected.isNotEmpty ? selected.first : null;
  }

  Future<void> _copyPost(FeedPostModel post) async {
    await Clipboard.setData(ClipboardData(text: post.content));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post copied')),
    );
  }

  Future<void> _toggleBookmark(FeedPostModel post) async {
    await ref.read(xFeedProvider.notifier).toggleBookmark(post.id);
    if (!mounted) return;
    final latest = _resolvePost(ref.read(xFeedProvider));
    final bookmarked = latest?.isBookmarked ?? !post.isBookmarked;
    final error = ref.read(xFeedProvider).timelineError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == 'Could not update bookmark.'
              ? error!
              : (bookmarked ? 'Bookmarked' : 'Bookmark removed'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(xFeedProvider);
    final post = _resolvePost(state);
    final showLoader =
        post == null && (state.detailLoading || state.detailPostId != widget.postId);

    return Scaffold(
      backgroundColor: XUi.scaffoldBg(isDark),
      appBar: AppBar(
        backgroundColor: XUi.scaffoldBg(isDark),
        title: const Text('Post'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: XUi.cardBg(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: XUi.divider(isDark)),
            ),
            child: post == null
                ? showLoader
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Could not load this post',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.detailError ?? 'This post is unavailable.',
                              style: TextStyle(
                                color: XUi.secondaryText(isDark),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID: ${widget.postId}',
                              style: TextStyle(
                                color: XUi.secondaryText(isDark),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _loadPost,
                              child: const Text('Retry'),
                            ),
                          ],
                        )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(child: Icon(Icons.person_outline)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              post.displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post.handle.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(
                              post.handle,
                              style: TextStyle(color: XUi.secondaryText(isDark)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        post.content.isEmpty ? '(empty post)' : post.content,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      ..._storedEngagement(post, isDark),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => ref
                                .read(xFeedProvider.notifier)
                                .toggleLike(post.id),
                            icon: const Icon(Icons.favorite_border_rounded),
                          ),
                          IconButton(
                            tooltip: 'Repost',
                            onPressed: () => ref
                                .read(xFeedProvider.notifier)
                                .toggleRepost(post.id),
                            icon: const Icon(Icons.repeat_rounded),
                          ),
                          IconButton(
                            tooltip: 'Bookmark',
                            onPressed: () => _toggleBookmark(post),
                            icon: Icon(
                              post.isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy',
                            onPressed: () => _copyPost(post),
                            icon: const Icon(Icons.copy_outlined),
                          ),
                          IconButton(
                            tooltip: 'Share',
                            onPressed: () => Share.share(
                              '${post.content}\n\n— LingAfriq',
                              subject: 'LingAfriq feed post',
                            ),
                            icon: const Icon(Icons.share_outlined),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: XUi.cardBg(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: XUi.divider(isDark)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  child: Icon(Icons.person, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: const InputDecoration(
                      hintText: 'Post your reply',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () {
                    _replyController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reply queued')),
                    );
                  },
                  style: FilledButton.styleFrom(backgroundColor: XUi.accent()),
                  child: const Text('Reply'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _storedEngagement(FeedPostModel post, bool isDark) {
  final parts = <String>[
    if (post.storedLikeCount != null) '${post.storedLikeCount} likes',
    if (post.storedReplyCount != null) '${post.storedReplyCount} replies',
    if (post.storedViewCount != null) '${post.storedViewCount} views',
  ];
  if (parts.isEmpty) return const <Widget>[];
  return <Widget>[
    const SizedBox(height: 12),
    Text(
      parts.join(' · '),
      style: TextStyle(color: XUi.secondaryText(isDark)),
    ),
  ];
}
