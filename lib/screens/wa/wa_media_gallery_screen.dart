import 'package:flutter/material.dart';
import 'package:lingafriq/screens/wa/ui/wa_theme.dart';
import 'package:lingafriq/utils/api.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

/// Shared chat media loaded from stored conversations and messages.
class WaMediaGalleryScreen extends StatefulWidget {
  const WaMediaGalleryScreen({super.key});

  @override
  State<WaMediaGalleryScreen> createState() => _WaMediaGalleryScreenState();
}

class _WaMediaGalleryScreenState extends State<WaMediaGalleryScreen> {
  static final _urlPattern = RegExp(r'https?://[^\s]+', caseSensitive: false);
  static const _mediaTypes = {
    'image',
    'photo',
    'video',
    'audio',
    'voice',
    'voice_note',
  };
  static const _docTypes = {
    'document',
    'doc',
    'file',
    'pdf',
  };

  List<_GalleryMediaItem> _media = const [];
  List<_GalleryLinkItem> _links = const [];
  List<_GalleryDocItem> _docs = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final conversationsRes = await ApiService.get(Api.waConversations);
      final conversations = _parseMapList(conversationsRes.data);
      if (conversations == null) {
        throw StateError('Conversations payload was not a list.');
      }

      final peerIds = <String>{};
      for (final row in conversations) {
        peerIds.addAll(_peerIdsFromConversation(row));
      }
      if (conversations.isNotEmpty && peerIds.isEmpty) {
        throw StateError('Stored conversations did not include peer ids.');
      }

      final messages = <Map<String, dynamic>>[];
      final seenMessageKeys = <String>{};
      var loadedAnyThread = false;
      Object? lastThreadError;
      for (final peerId in peerIds) {
        try {
          // P-198: walk every stored page of the thread (server caps limit at
          // 100) so older media is not missing from the gallery.
          var page = 1;
          while (true) {
            final messagesRes = await ApiService.get(
              Api.chatPrivateMessages(peerId),
              queryParameters: {'page': page, 'limit': _threadPageSize},
            );
            final parsed = _parseMessageRows(messagesRes.data);
            if (parsed == null) {
              throw StateError('Chat messages payload was not a list.');
            }
            loadedAnyThread = true;
            for (final message in parsed) {
              final key = _messageKey(message);
              if (seenMessageKeys.add(key)) {
                messages.add(message);
              }
            }
            if (parsed.isEmpty ||
                page >= _maxThreadPages ||
                !_hasNextThreadPage(messagesRes.data, parsed.length, page)) {
              break;
            }
            page += 1;
          }
        } catch (error) {
          lastThreadError = error;
        }
      }
      if (peerIds.isNotEmpty && !loadedAnyThread) {
        throw lastThreadError ??
            StateError('Could not load stored chat messages.');
      }

      final media = <_GalleryMediaItem>[];
      final links = <_GalleryLinkItem>[];
      final docs = <_GalleryDocItem>[];
      for (final message in messages) {
        final mediaItem = _GalleryMediaItem.fromStored(message);
        if (mediaItem != null) media.add(mediaItem);
        links.addAll(_GalleryLinkItem.fromStored(message));
        final docItem = _GalleryDocItem.fromStored(message);
        if (docItem != null) docs.add(docItem);
      }

      if (!mounted) return;
      setState(() {
        _media = media;
        _links = links;
        _docs = docs;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _media = const [];
        _links = const [];
        _docs = const [];
        _loading = false;
        _error = 'Could not load media gallery.';
      });
    }
  }

  static List<Map<String, dynamic>>? _parseMapList(dynamic raw) {
    final List<dynamic>? source;
    if (raw is List) {
      source = raw;
    } else if (raw is Map && raw['data'] is List) {
      source = raw['data'] as List<dynamic>;
    } else {
      return null;
    }
    return source
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static const int _threadPageSize = 100;
  static const int _maxThreadPages = 50;

  /// True when the server reports more pages, or (when it reports none) when
  /// the page came back full. Stops at the server's totalPages when given.
  static bool _hasNextThreadPage(dynamic raw, int rowCount, int page) {
    Map<String, dynamic>? data;
    if (raw is Map && raw['data'] is Map) {
      data = Map<String, dynamic>.from(raw['data'] as Map);
    } else if (raw is Map) {
      data = Map<String, dynamic>.from(raw);
    }
    if (data != null) {
      final totalPages = data['totalPages'];
      if (totalPages is num) return page < totalPages.toInt();
      final hasNext = data['hasNextPage'];
      if (hasNext is bool) return hasNext;
    }
    return rowCount >= _threadPageSize;
  }

  static List<Map<String, dynamic>>? _parseMessageRows(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map && raw['data'] is List) {
      return (raw['data'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (raw is Map && raw['data'] is Map) {
      final data = Map<String, dynamic>.from(raw['data'] as Map);
      final docs = data['docs'] ?? data['messages'];
      if (docs is! List) return null;
      return docs
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return null;
  }

  static Iterable<String> _peerIdsFromConversation(Map<String, dynamic> row) {
    final ids = <String>{};
    for (final key in const [
      'other_user_id',
      'otherUserId',
      'peer_user_id',
      'peerUserId',
    ]) {
      final value = row[key];
      if (value is Map) {
        final nested = value['id'] ?? value['_id'] ?? value['user_id'];
        final parsed = nested?.toString().trim() ?? '';
        if (parsed.isNotEmpty) ids.add(parsed);
      } else {
        final parsed = value?.toString().trim() ?? '';
        if (parsed.isNotEmpty) ids.add(parsed);
      }
    }
    final participants = row['participants'];
    if (participants is List) {
      for (final participant in participants.whereType<Map>()) {
        final map = Map<String, dynamic>.from(participant);
        final parsed =
            (map['id'] ?? map['_id'] ?? map['user_id'] ?? map['userId'])
                ?.toString()
                .trim() ??
            '';
        if (parsed.isNotEmpty) ids.add(parsed);
      }
    }
    return ids;
  }

  static String _messageKey(Map<String, dynamic> message) {
    for (final key in const ['id', '_id', 'message_id', 'messageId']) {
      final value = message[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return [
      message['file_url'] ?? message['fileUrl'] ?? '',
      message['message'] ?? '',
      message['timestamp'] ?? message['createdAt'] ?? '',
    ].join('|');
  }

  static String? _storedFileUrl(Map<String, dynamic> message) {
    for (final key in const [
      'file_url',
      'fileUrl',
      'media_url',
      'mediaUrl',
    ]) {
      final value = message[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  static String _storedMessageType(Map<String, dynamic> message) {
    return (message['message_type'] ?? message['messageType'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
  }

  static String? _storedFileName(Map<String, dynamic> message) {
    for (final key in const [
      'file_name',
      'fileName',
      'filename',
      'original_name',
      'originalName',
    ]) {
      final value = message[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: WaUi.scaffoldBg(isDark),
        appBar: AppBar(
          backgroundColor: WaUi.scaffoldBg(isDark),
          title: const Text('Media gallery'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Media'), Tab(text: 'Links'), Tab(text: 'Docs')],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _UnavailableState(
                    message: _error!,
                    onRetry: _load,
                  )
                : TabBarView(
                    children: [
                      _media.isEmpty
                          ? _EmptyTabState(
                              label: 'No shared media yet',
                              onRetry: _load,
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: _media.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 6,
                                mainAxisSpacing: 6,
                              ),
                              itemBuilder: (_, i) =>
                                  _MediaTile(item: _media[i], isDark: isDark),
                            ),
                      _links.isEmpty
                          ? _EmptyTabState(
                              label: 'No shared links yet',
                              onRetry: _load,
                            )
                          : ListView.builder(
                              itemCount: _links.length,
                              itemBuilder: (_, i) {
                                final link = _links[i];
                                return ListTile(
                                  title: Text(link.url),
                                  subtitle: link.subtitle == null
                                      ? null
                                      : Text(link.subtitle!),
                                );
                              },
                            ),
                      _docs.isEmpty
                          ? _EmptyTabState(
                              label: 'No shared docs yet',
                              onRetry: _load,
                            )
                          : ListView.builder(
                              itemCount: _docs.length,
                              itemBuilder: (_, i) {
                                final doc = _docs[i];
                                return ListTile(
                                  leading:
                                      const Icon(Icons.description_outlined),
                                  title: Text(doc.name),
                                  subtitle: doc.subtitle == null
                                      ? null
                                      : Text(doc.subtitle!),
                                );
                              },
                            ),
                    ],
                  ),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.item, required this.isDark});

  final _GalleryMediaItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveMediaUrl(item.url);
    return Container(
      decoration: BoxDecoration(
        color: WaUi.cardBg(isDark),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: resolved == null
          ? Icon(item.icon)
          : Image.network(
              resolved,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(item.icon),
            ),
    );
  }
}

class _EmptyTabState extends StatelessWidget {
  const _EmptyTabState({required this.label, required this.onRetry});

  final String label;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _UnavailableState extends StatelessWidget {
  const _UnavailableState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _GalleryMediaItem {
  const _GalleryMediaItem({required this.url, required this.icon});

  final String url;
  final IconData icon;

  static _GalleryMediaItem? fromStored(Map<String, dynamic> message) {
    final url = _WaMediaGalleryScreenState._storedFileUrl(message);
    if (url == null) return null;
    final type = _WaMediaGalleryScreenState._storedMessageType(message);
    final fileName =
        _WaMediaGalleryScreenState._storedFileName(message)?.toLowerCase() ?? '';
    final isDoc = _WaMediaGalleryScreenState._docTypes.contains(type) ||
        fileName.endsWith('.pdf') ||
        fileName.endsWith('.doc') ||
        fileName.endsWith('.docx');
    if (isDoc) return null;
    final isMedia = _WaMediaGalleryScreenState._mediaTypes.contains(type) ||
        type.isEmpty ||
        _looksLikeMediaUrl(url);
    if (!isMedia) return null;
    return _GalleryMediaItem(
      url: url,
      icon: type == 'video'
          ? Icons.play_circle_outline
          : type == 'audio' || type == 'voice' || type == 'voice_note'
              ? Icons.mic_none_outlined
              : Icons.image_outlined,
    );
  }

  static bool _looksLikeMediaUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('.jpg') ||
        lower.contains('.jpeg') ||
        lower.contains('.png') ||
        lower.contains('.gif') ||
        lower.contains('.webp') ||
        lower.contains('.mp4') ||
        lower.contains('.mp3') ||
        lower.contains('.m4a') ||
        lower.contains('.wav');
  }
}

class _GalleryLinkItem {
  const _GalleryLinkItem({required this.url, this.subtitle});

  final String url;
  final String? subtitle;

  static List<_GalleryLinkItem> fromStored(Map<String, dynamic> message) {
    final text = (message['message'] ?? message['text'] ?? '').toString();
    final matches = _WaMediaGalleryScreenState._urlPattern.allMatches(text);
    if (matches.isEmpty) return const [];
    final timestamp = (message['timestamp'] ?? message['createdAt'] ?? '')
        .toString()
        .trim();
    return matches
        .map(
          (match) => _GalleryLinkItem(
            url: match.group(0)!,
            subtitle: timestamp.isEmpty ? null : timestamp,
          ),
        )
        .toList();
  }
}

class _GalleryDocItem {
  const _GalleryDocItem({required this.name, this.subtitle});

  final String name;
  final String? subtitle;

  static _GalleryDocItem? fromStored(Map<String, dynamic> message) {
    final type = _WaMediaGalleryScreenState._storedMessageType(message);
    final fileName = _WaMediaGalleryScreenState._storedFileName(message);
    final url = _WaMediaGalleryScreenState._storedFileUrl(message);
    final looksLikeDoc = fileName != null &&
        (fileName.toLowerCase().endsWith('.pdf') ||
            fileName.toLowerCase().endsWith('.doc') ||
            fileName.toLowerCase().endsWith('.docx'));
    if (!_WaMediaGalleryScreenState._docTypes.contains(type) && !looksLikeDoc) {
      return null;
    }
    final name = fileName ?? url;
    if (name == null || name.isEmpty) return null;
    final size = message['file_size'] ?? message['fileSize'] ?? message['size'];
    String? subtitle;
    if (size is num && size > 0) {
      subtitle = '${size.toInt()} B';
    } else if (size is String && size.trim().isNotEmpty) {
      subtitle = size.trim();
    }
    return _GalleryDocItem(name: name, subtitle: subtitle);
  }
}
