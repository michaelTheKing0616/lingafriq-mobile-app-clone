import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/wa_status_model.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

class WaStatusState {
  final bool loading;
  final List<WaStatusModel> feed;
  final List<WaStatusModel> mine;
  final String? errorMessage;
  final String? mineError;
  final String? feedError;

  const WaStatusState({
    required this.loading,
    required this.feed,
    required this.mine,
    this.errorMessage,
    this.mineError,
    this.feedError,
  });

  factory WaStatusState.initial() => const WaStatusState(
        loading: false,
        feed: [],
        mine: [],
        errorMessage: null,
        mineError: null,
        feedError: null,
      );

  WaStatusState copyWith({
    bool? loading,
    List<WaStatusModel>? feed,
    List<WaStatusModel>? mine,
    String? errorMessage,
    String? mineError,
    String? feedError,
    bool clearErrorMessage = false,
    bool clearMineError = false,
    bool clearFeedError = false,
  }) {
    return WaStatusState(
      loading: loading ?? this.loading,
      feed: feed ?? this.feed,
      mine: mine ?? this.mine,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      mineError: clearMineError ? null : (mineError ?? this.mineError),
      feedError: clearFeedError ? null : (feedError ?? this.feedError),
    );
  }
}

class WaStatusNotifier extends Notifier<WaStatusState> {
  @override
  WaStatusState build() => WaStatusState.initial();

  Future<void> loadFeed() async {
    state = state.copyWith(loading: true, clearFeedError: true);
    try {
      final response =
          await ApiService.get(ApiContract.url(ApiContract.wa.statusFeed));
      _ensureSuccessStatus(response.statusCode);
      final list = _requireStatusList(response.data);
      state = state.copyWith(
        loading: false,
        feed: list.map((item) => WaStatusModel.fromJson(item)).toList(),
        clearFeedError: true,
        errorMessage: state.mineError,
        clearErrorMessage: state.mineError == null,
      );
    } catch (error) {
      logger.error('Failed loading WA status feed', tag: 'wa-status', error: error);
      state = state.copyWith(
        loading: false,
        feedError: 'Could not load status feed.',
        errorMessage: 'Could not load status feed.',
      );
    }
  }

  Future<void> loadMine() async {
    state = state.copyWith(loading: true, clearMineError: true);
    try {
      final response =
          await ApiService.get(ApiContract.url(ApiContract.wa.statusMine));
      _ensureSuccessStatus(response.statusCode);
      final list = _requireStatusList(response.data);
      state = state.copyWith(
        loading: false,
        mine: list.map((item) => WaStatusModel.fromJson(item)).toList(),
        clearMineError: true,
        errorMessage: state.feedError,
        clearErrorMessage: state.feedError == null,
      );
    } catch (error) {
      logger.error('Failed loading my WA statuses', tag: 'wa-status', error: error);
      state = state.copyWith(
        loading: false,
        mineError: 'Could not load your statuses.',
        errorMessage: 'Could not load your statuses.',
      );
    }
  }

  /// Resolves a public URL from [uploadMedia] JSON (multiple backend shapes).
  static String? mediaUrlFromUploadPayload(Map<String, dynamic>? raw) {
    if (raw == null) return null;
    final data = raw['data'];
    if (data is Map) {
      final m = Map<String, dynamic>.from(data);
      for (final k in ['url', 'mediaUrl', 'fileUrl', 'src', 'path']) {
        final v = m[k];
        if (v is String && v.isNotEmpty) return v;
      }
    }
    for (final k in ['url', 'mediaUrl', 'fileUrl', 'src']) {
      final v = raw[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  /// Uploads a local file via `/media/upload`, then creates a WA status with the returned URL.
  Future<bool> createStatusFromLocalFile(
    File file, {
    required String mediaKind,
    String? caption,
  }) async {
    try {
      final uploaded = await ref.read(apiProvider.notifier).uploadMedia(
            file,
            type: mediaKind,
          );
      final url = mediaUrlFromUploadPayload(uploaded);
      if (url == null || url.isEmpty) {
        state = state.copyWith(
          errorMessage: 'Upload succeeded but no URL was returned.',
        );
        return false;
      }
      return await createStatus(
        mediaType: mediaKind,
        mediaUrl: url,
        text: caption ?? '',
        caption: caption,
      );
    } catch (e) {
      logger.error('createStatusFromLocalFile failed', tag: 'wa-status', error: e);
      state = state.copyWith(errorMessage: 'Could not upload media.');
      return false;
    }
  }

  Future<bool> createStatus({
    required String mediaType,
    String? mediaUrl,
    String? text,
    String? caption,
  }) async {
    try {
      final response = await ApiService.post(
        ApiContract.url('/api/wa/status'),
        data: {
          'media_type': mediaType,
          'media_url': mediaUrl,
          'text': text,
          'caption': caption,
        },
      );
      _ensureSuccessStatus(response.statusCode);
      final created = _storedCreatedStatus(response.data);
      if (created == null) {
        state = state.copyWith(errorMessage: 'Could not create status.');
        return false;
      }
      state = state.copyWith(
        mine: [created, ...state.mine.where((status) => status.id != created.id)],
        clearErrorMessage: true,
      );
      return true;
    } catch (error) {
      logger.error('Failed creating status', tag: 'wa-status', error: error);
      state = state.copyWith(errorMessage: 'Could not create status.');
      return false;
    }
  }

  Future<void> markViewed(String statusId) async {
    try {
      await ApiService.post(ApiContract.url(ApiContract.wa.statusView(statusId)));
    } catch (error) {
      logger.error('Failed marking status viewed', tag: 'wa-status', error: error);
    }
  }

  Future<List<Map<String, dynamic>>> loadViewers(String statusId) async {
    try {
      final response =
          await ApiService.get(ApiContract.url(ApiContract.wa.statusViewers(statusId)));
      return _extractList(response.data);
    } catch (error) {
      logger.error('Failed loading status viewers', tag: 'wa-status', error: error);
      return const [];
    }
  }

  Future<bool> deleteStatus(String statusId) async {
    // P-197: remove the row only after the server confirms the deletion.
    try {
      final response = await ApiService.delete(
        ApiContract.url(ApiContract.wa.statusDelete(statusId)),
      );
      _ensureSuccessStatus(response.statusCode);
      state = state.copyWith(
        mine: state.mine.where((item) => item.id != statusId).toList(),
      );
      return true;
    } catch (error) {
      logger.error('Failed deleting status', tag: 'wa-status', error: error);
      state = state.copyWith(errorMessage: 'Could not delete status.');
      return false;
    }
  }

  void _ensureSuccessStatus(int? statusCode) {
    final int code = statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw Exception('Status request failed with HTTP $code');
    }
  }

  /// A stored created status must include a server id. Empty or wrapper-only
  /// bodies are not treated as a posted status.
  WaStatusModel? _storedCreatedStatus(dynamic raw) {
    final Map<String, dynamic> map = _extractMap(raw);
    if (map.isEmpty) return null;

    Map<String, dynamic> candidate = map;
    final dynamic nested = map['data'];
    if (nested is Map) {
      candidate = Map<String, dynamic>.from(nested);
    } else if (nested != null) {
      return null;
    }

    final WaStatusModel created = WaStatusModel.fromJson(candidate);
    if (created.id.trim().isEmpty) return null;
    return created;
  }

  List<Map<String, dynamic>> _requireStatusList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (raw is Map && raw['data'] is List) {
      return (raw['data'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    throw Exception('Status list was malformed');
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (raw is Map && raw['data'] is List) {
      return (raw['data'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }
}

final waStatusProvider = NotifierProvider<WaStatusNotifier, WaStatusState>(
  WaStatusNotifier.new,
);
