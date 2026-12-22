import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/utils/api_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';

/// Loads live Village Café room activity from route args or an existing API.
typedef VillageCafeLoader = Future<Map<String, dynamic>?> Function({
  Map<String, dynamic>? routeArgs,
});

/// Reads named participants, messages, and optional counts from a payload.
/// Returns null when the payload has no real room activity.
Map<String, dynamic>? villageCafePayloadFromMap(Map<String, dynamic> raw) {
  final nested = raw['cafe'] ?? raw['room'] ?? raw['data'] ?? raw['payload'];
  final source = nested is Map
      ? Map<String, dynamic>.from(nested)
      : Map<String, dynamic>.from(raw);

  final messages = _namedMessages(
    source['messages'] ??
        source['posts'] ??
        source['feed'] ??
        source['items'] ??
        raw['messages'] ??
        raw['posts'] ??
        raw['feed'],
  );
  final voiceMessages = _namedVoiceMessages(
    source['voiceMessages'] ??
        source['voice_messages'] ??
        raw['voiceMessages'] ??
        raw['voice_messages'],
  );
  final participants = _namedParticipants(
    source['participants'] ??
        source['learners'] ??
        source['members'] ??
        raw['participants'] ??
        raw['learners'],
  );

  if (messages.isEmpty && voiceMessages.isEmpty && participants.isEmpty) {
    return null;
  }

  final language = _nonEmpty(
    source['language'] ??
        source['languageName'] ??
        source['lang'] ??
        raw['language'] ??
        raw['lang'],
  );
  final onlineCount = _optionalCount(
    source['onlineCount'] ??
        source['online_count'] ??
        source['online'] ??
        raw['onlineCount'] ??
        raw['online_count'],
  );
  final learnerCount = _optionalCount(
    source['learnerCount'] ??
        source['learner_count'] ??
        raw['learnerCount'] ??
        raw['learner_count'],
  );

  return <String, dynamic>{
    if (language != null) 'language': language,
    if (onlineCount != null) 'onlineCount': onlineCount,
    if (learnerCount != null) 'learnerCount': learnerCount,
    'participants': participants,
    'messages': messages,
    'voiceMessages': voiceMessages,
  };
}

List<Map<String, dynamic>> _namedParticipants(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is String) {
      final name = item.trim();
      if (name.isEmpty) continue;
      out.add(<String, dynamic>{'name': name});
      continue;
    }
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _personName(map);
    if (name == null) continue;
    out.add(<String, dynamic>{
      'name': name,
      if (_nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']) != null)
        'id': _nonEmpty(map['id'] ?? map['user_id'] ?? map['userId']),
    });
  }
  return out;
}

List<Map<String, dynamic>> _namedMessages(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _personName(map);
    final text = _nonEmpty(
      map['text'] ??
          map['body'] ??
          map['message'] ??
          map['content'] ??
          map['swahili'],
    );
    if (name == null || text == null) continue;
    final translation = _nonEmpty(
      map['translation'] ?? map['english'] ?? map['gloss'],
    );
    out.add(<String, dynamic>{
      'name': name,
      'text': text,
      if (translation != null) 'translation': translation,
      'isElder': map['isElder'] == true || map['is_elder'] == true,
    });
  }
  return out;
}

List<Map<String, dynamic>> _namedVoiceMessages(dynamic raw) {
  if (raw is! List) return const [];
  final out = <Map<String, dynamic>>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final name = _personName(map);
    if (name == null) continue;
    final amplitudes = _amplitudesFrom(map['amplitudes'] ?? map['waveform']);
    final duration = _nonEmpty(map['duration'] ?? map['durationLabel']);
    out.add(<String, dynamic>{
      'name': name,
      if (amplitudes != null) 'amplitudes': amplitudes,
      if (duration != null) 'duration': duration,
    });
  }
  return out;
}

List<double>? _amplitudesFrom(dynamic raw) {
  if (raw is! List || raw.isEmpty) return null;
  final out = <double>[];
  for (final item in raw) {
    if (item is num) {
      out.add(item.toDouble());
    } else {
      return null;
    }
  }
  return out.isEmpty ? null : out;
}

String? _personName(Map<String, dynamic> map) {
  return _nonEmpty(
    map['name'] ??
        map['user_name'] ??
        map['userName'] ??
        map['display_name'] ??
        map['displayName'] ??
        map['author'] ??
        map['username'] ??
        map['sender'],
  );
}

String? _nonEmpty(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

int? _optionalCount(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _languageCodeFrom(Map<String, dynamic>? routeArgs) {
  final raw = _nonEmpty(
    routeArgs?['languageCode'] ??
        routeArgs?['language_code'] ??
        routeArgs?['lang'] ??
        routeArgs?['language'],
  );
  if (raw == null) return 'sw';
  final lower = raw.toLowerCase();
  if (lower.length == 2) return lower;
  if (lower == 'swahili') return 'sw';
  return lower;
}

Future<Map<String, dynamic>?> _getMap(String path) async {
  final response = await ApiService.get(path);
  final data = response.data;
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is List) return <String, dynamic>{'data': data};
  return null;
}

/// Default loader: route payload, then village feed and voice-message APIs.
Future<Map<String, dynamic>?> defaultVillageCafeLoader({
  Map<String, dynamic>? routeArgs,
}) async {
  if (routeArgs != null) {
    final fromRoute = villageCafePayloadFromMap(routeArgs);
    if (fromRoute != null) return fromRoute;
  }

  final lang = _languageCodeFrom(routeArgs);
  Map<String, dynamic>? feed;
  Map<String, dynamic>? voices;
  try {
    await ApiService.initialize();
    feed = await _getMap(
      ApiContract.url('${ApiContract.villages.byLanguage(lang)}/feed'),
    );
  } catch (_) {
    feed = null;
  }
  try {
    await ApiService.initialize();
    voices = await _getMap(
      ApiContract.url('${ApiContract.villages.byLanguage(lang)}/voice-messages'),
    );
  } catch (_) {
    voices = null;
  }

  if (feed == null && voices == null) return null;
  return villageCafePayloadFromMap(<String, dynamic>{
    ...?feed,
    if (voices != null) ...voices,
    if (feed != null) 'feed': feed['data'] ?? feed['posts'] ?? feed['feed'] ?? feed['messages'],
    if (voices != null)
      'voice_messages': voices['data'] ??
          voices['voice_messages'] ??
          voices['voiceMessages'] ??
          voices['messages'],
  });
}

class VillageCafeScreen extends ConsumerStatefulWidget {
  const VillageCafeScreen({
    super.key,
    this.cafeLoader = defaultVillageCafeLoader,
  });

  final VillageCafeLoader cafeLoader;

  @override
  ConsumerState<VillageCafeScreen> createState() => _VillageCafeScreenState();
}

class _VillageCafeScreenState extends ConsumerState<VillageCafeScreen> {
  final _scrollController = ScrollController();
  final _chatController = TextEditingController();

  bool _loading = true;
  bool _roomAvailable = false;
  String? _language;
  int? _onlineCount;
  int? _learnerCount;
  List<_CafeParticipant> _participants = const [];
  List<_CafeMessage> _messages = const [];
  List<_CafeVoiceMessage> _voiceMessages = const [];
  final List<String> _localMessages = <String>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoom());
  }

  Future<void> _loadRoom() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _roomAvailable = false;
    });

    final route = ModalRoute.of(context)?.settings.arguments;
    Map<String, dynamic>? routeArgs;
    if (route is Map) {
      routeArgs = Map<String, dynamic>.from(route);
    }

    Map<String, dynamic>? payload;
    try {
      payload = await widget.cafeLoader(routeArgs: routeArgs);
    } catch (_) {
      payload = null;
    }

    if (!mounted) return;
    final parsed = payload == null ? null : villageCafePayloadFromMap(payload);
    if (parsed == null) {
      setState(() {
        _loading = false;
        _roomAvailable = false;
        _language = null;
        _onlineCount = null;
        _learnerCount = null;
        _participants = const [];
        _messages = const [];
        _voiceMessages = const [];
        _localMessages.clear();
      });
      return;
    }

    final participants = (parsed['participants'] as List)
        .whereType<Map>()
        .map((item) => _CafeParticipant(name: item['name']?.toString() ?? ''))
        .where((p) => p.name.isNotEmpty)
        .toList(growable: false);
    final messages = (parsed['messages'] as List)
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          return _CafeMessage(
            name: map['name']?.toString() ?? '',
            text: map['text']?.toString() ?? '',
            translation: map['translation']?.toString(),
            isElder: map['isElder'] == true,
          );
        })
        .where((m) => m.name.isNotEmpty && m.text.isNotEmpty)
        .toList(growable: false);
    final voiceMessages = (parsed['voiceMessages'] as List)
        .whereType<Map>()
        .map((item) {
          final map = Map<String, dynamic>.from(item);
          final rawAmplitudes = map['amplitudes'];
          return _CafeVoiceMessage(
            name: map['name']?.toString() ?? '',
            amplitudes: rawAmplitudes is List
                ? rawAmplitudes.whereType<num>().map((n) => n.toDouble()).toList()
                : null,
            duration: map['duration']?.toString(),
          );
        })
        .where((m) => m.name.isNotEmpty)
        .toList(growable: false);

    setState(() {
      _loading = false;
      _roomAvailable = true;
      _language = parsed['language']?.toString();
      _onlineCount = parsed['onlineCount'] is int ? parsed['onlineCount'] as int : null;
      _learnerCount =
          parsed['learnerCount'] is int ? parsed['learnerCount'] as int : null;
      _participants = participants;
      _messages = messages;
      _voiceMessages = voiceMessages;
    });
  }

  void _submitLocalMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty || !_roomAvailable) return;
    HapticFeedback.lightImpact();
    setState(() {
      _localMessages.add(text);
      _chatController.clear();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GriotScaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : !_roomAvailable
                ? _buildUnavailable(l10n)
                : Column(
                    children: [
                      _buildHeader(context),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 16.h),
                              if (_participants.isNotEmpty) ...[
                                _buildWhoBrewing(context),
                                SizedBox(height: 20.h),
                              ],
                              ..._messages.map((m) => _buildChatBubble(context, m)),
                              ..._voiceMessages
                                  .map((m) => _buildVoiceMessage(context, m)),
                              ..._localMessages
                                  .map((text) => _buildLocalBubble(context, text)),
                              SizedBox(height: 80.h),
                            ],
                          ),
                        ),
                      ),
                      _buildChatInput(context),
                    ],
                  ),
      ),
    );
  }

  Widget _buildUnavailable(AppLocalizations? l10n) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Icon(Icons.arrow_back_rounded, size: 24.sp),
            ),
          ),
          const Spacer(),
          Icon(Icons.coffee_outlined,
              size: 48.sp, color: ModernGriotColors.onSurfaceVariant),
          SizedBox(height: 16.h),
          Text(
            l10n?.commonStateUnavailable ?? '',
            style: ModernGriotTypography.titleMedium(),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            l10n?.content_not_available_yet ?? '',
            style: ModernGriotTypography.bodySmall(
              color: ModernGriotColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          FilledButton.icon(
            onPressed: _loadRoom,
            icon: const Icon(Icons.refresh),
            label: Text(l10n?.lessonRetry ?? ''),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final subtitleParts = <String>[
      if (_language != null && _language!.isNotEmpty) _language!,
      if (_onlineCount != null) '$_onlineCount online',
    ];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: ModernGriotColors.surfaceContainerLow,
        boxShadow: ModernGriotShadows.sm,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Icon(Icons.arrow_back_rounded, size: 24.sp),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: ModernGriotColors.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.coffee_rounded,
                size: 18.sp, color: ModernGriotColors.primary),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Village Café',
                    style: ModernGriotTypography.titleSmall()),
                if (subtitleParts.isNotEmpty)
                  Text(
                    subtitleParts.join(' · '),
                    style: ModernGriotTypography.labelSmall(
                        color: ModernGriotColors.secondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhoBrewing(BuildContext context) {
    final shown = _participants.take(5).toList(growable: false);
    final countLabel = _learnerCount ?? _participants.length;
    return Row(
      children: [
        SizedBox(
          width: (24.r * shown.length) + 12.w,
          height: 36.r,
          child: Stack(
            children: List.generate(shown.length, (i) {
              return Positioned(
                left: i * 20.0.w,
                child: Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ModernGriotColors.surface, width: 2.5),
                  ),
                  child: Center(
                    child: Text(
                      _initialsFor(shown[i].name),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            '$countLabel learners',
            style: ModernGriotTypography.labelSmall(
                color: ModernGriotColors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(BuildContext context, _CafeMessage msg) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: msg.isElder
                  ? ModernGriotColors.secondary
                  : ModernGriotColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initialsFor(msg.name),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg.name,
                    style: ModernGriotTypography.labelSmall(
                        color: ModernGriotColors.onSurface)),
                SizedBox(height: 4.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: msg.isElder
                        ? ModernGriotColors.secondaryContainer.withAlpha(60)
                        : ModernGriotColors.surfaceContainerLow,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(ModernGriotRadius.xl),
                      bottomLeft: Radius.circular(ModernGriotRadius.xl),
                      bottomRight: Radius.circular(ModernGriotRadius.xl),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.text,
                          style: ModernGriotTypography.bodyMedium(
                              color: ModernGriotColors.onSurface)),
                      if (msg.translation != null &&
                          msg.translation!.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(msg.translation!,
                            style: ModernGriotTypography.bodySmall(
                                color: ModernGriotColors.onSurfaceVariant)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceMessage(BuildContext context, _CafeVoiceMessage msg) {
    final amplitudes = msg.amplitudes;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: const BoxDecoration(
              color: ModernGriotColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initialsFor(msg.name),
                style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg.name,
                    style: ModernGriotTypography.labelSmall(
                        color: ModernGriotColors.onSurface)),
                SizedBox(height: 4.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: const BoxDecoration(
                    color: ModernGriotColors.surfaceContainerLow,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(ModernGriotRadius.xl),
                      bottomLeft: Radius.circular(ModernGriotRadius.xl),
                      bottomRight: Radius.circular(ModernGriotRadius.xl),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.play_circle_filled_rounded,
                          size: 28.sp,
                          color: ModernGriotColors.primaryContainer),
                      if (amplitudes != null && amplitudes.isNotEmpty) ...[
                        SizedBox(width: 10.w),
                        Expanded(
                          child: GriotWaveformVisualizer(
                            amplitudes: amplitudes,
                            height: 32,
                            barWidth: 3,
                            gap: 2,
                          ),
                        ),
                      ] else
                        const Spacer(),
                      if (msg.duration != null && msg.duration!.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        Text(msg.duration!,
                            style: ModernGriotTypography.labelSmall(
                                color: ModernGriotColors.onSurfaceVariant)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalBubble(BuildContext context, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: ModernGriotColors.primary.withAlpha(24),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(ModernGriotRadius.xl),
              bottomLeft: Radius.circular(ModernGriotRadius.xl),
              bottomRight: Radius.circular(ModernGriotRadius.xl),
            ),
          ),
          child: Text(
            text,
            style: ModernGriotTypography.bodyMedium(
                color: ModernGriotColors.onSurface),
          ),
        ),
      ),
    );
  }

  Widget _buildChatInput(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: ModernGriotColors.surfaceContainerLow,
        boxShadow: [
          BoxShadow(
            color: ModernGriotColors.onSurface.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              height: 40.h,
              decoration: BoxDecoration(
                color: ModernGriotColors.surfaceContainerHighest,
                borderRadius: ModernGriotRadius.borderPill,
              ),
              child: TextField(
                controller: _chatController,
                style: ModernGriotTypography.bodySmall(),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submitLocalMessage(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Andika ujumbe... (Type a message)',
                  hintStyle: ModernGriotTypography.bodySmall(
                      color: ModernGriotColors.onSurfaceVariant.withAlpha(120)),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: _submitLocalMessage,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: const BoxDecoration(
                gradient: ModernGriotGradients.signatureGradient,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.send_rounded,
                  size: 18.sp, color: ModernGriotColors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) return '';
  if (parts.length == 1) {
    final value = parts.first;
    return value.substring(0, value.length >= 2 ? 2 : 1).toUpperCase();
  }
  return ('${parts.first[0]}${parts.last[0]}').toUpperCase();
}

class _CafeParticipant {
  const _CafeParticipant({required this.name});
  final String name;
}

class _CafeMessage {
  const _CafeMessage({
    required this.name,
    required this.text,
    this.translation,
    this.isElder = false,
  });
  final String name;
  final String text;
  final String? translation;
  final bool isElder;
}

class _CafeVoiceMessage {
  const _CafeVoiceMessage({
    required this.name,
    this.amplitudes,
    this.duration,
  });
  final String name;
  final List<double>? amplitudes;
  final String? duration;
}
