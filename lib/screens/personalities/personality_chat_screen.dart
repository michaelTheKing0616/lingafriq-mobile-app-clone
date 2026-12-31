// Historical Personality Chat Screen
// Chat with historical African personalities
// 
// Production-ready implementation (December 2025)

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/ai/historical_personality_service.dart';
import '../../utils/pan_african_design_system.dart';
import '../../utils/error_handler.dart';
import '../../services/monitoring/sentry_service.dart';
import '../../providers/dio_provider.dart';
import '../../providers/user_provider.dart';
import '../lesson/widgets/lq_kit.dart';
import 'persona_gallery_data.dart';
import '../voice/realtime_voice_chat_screen.dart';
import 'personality_profile_screen.dart' show PersonaLessonCard;

const _personaAiDisclosure = 'This is an AI recreation based on sources.';

class PersonalityChatScreen extends HookConsumerWidget {
  final HistoricalPersonality personality;

  const PersonalityChatScreen({
    super.key,
    required this.personality,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalityService = ref.read(historicalPersonalityServiceProvider);
    final user = ref.watch(userProvider);
    final messageController = useTextEditingController();
    final messages = useState<List<PersonalityMessage>>([]);
    final isLoading = useState(false);
    final session = useState<PersonalityChatSession?>(null);
    final isInitializingSession = useState(false);
    final sessionError = useState<String?>(null);
    final learnerLanguage = user?.learningLanguage;
    final exchanges = useState(0);
    final rewardState = useState<_PersonaRewardState>(_PersonaRewardState.none);
    // The reward is an inline note. It never ends or limits the conversation.
    final rewardNoteAfter = useState<int?>(null);
    final rewardNoteDismissed = useState(false);
    final learnerContext = <String, dynamic>{
      if ((learnerLanguage ?? '').trim().isNotEmpty)
        'target_language': learnerLanguage!.trim(),
      if ((user?.level ?? '').trim().isNotEmpty)
        'learner_level': user!.level!.trim(),
    };
    final replyKey = personaReplyLanguageKey(personality.id, user?.id);
    final replyPrefs = useMemoized(() => _ReplyPrefs(), [replyKey]);
    final replyMode = useState<String>('mix');
    final starters = useState<List<String>>(const []);

    useEffect(() {
      var active = true;
      replyMode.value = 'mix';
      replyPrefs.loaded = () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          final saved = prefs.get(replyKey);
          if (!replyPrefs.changed) {
            replyPrefs.mode =
                saved is String && personaReplyLanguages.contains(saved)
                    ? saved
                    : 'mix';
          }
          String? clean(Object? v) =>
              v is String && v.trim().isNotEmpty ? v.trim() : null;
          var proficiency = clean(prefs.get('proficiency_language'));
          final onboarding = prefs.get('onboarding_data');
          if (proficiency == null && onboarding is String) {
            try {
              final decoded = jsonDecode(onboarding);
              if (decoded is Map) {
                proficiency = clean(decoded['proficiency_language']);
              }
            } catch (_) {}
          }
          replyPrefs.proficiency = proficiency;
          replyPrefs.uiLanguage = clean(prefs.get('app_language'));
        } catch (_) {}
        if (active) replyMode.value = replyPrefs.mode;
      }();
      return () => active = false;
    }, [replyKey]);

    Future<void> selectReplyLanguage(String mode) async {
      replyPrefs.changed = true;
      replyPrefs.mode = mode;
      replyMode.value = mode;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(replyKey, mode);
      } catch (_) {
        // The current conversation still uses the selected mode.
      }
    }

    useEffect(() {
      var active = true;
      personaConversationStarters(personality, learnerLanguage: learnerLanguage)
          .then((list) {
        if (active) starters.value = list;
      });
      return () => active = false;
    }, [personality.id, learnerLanguage]);

    Future<void> claimReward() async {
      rewardState.value = _PersonaRewardState.pending;
      try {
        final res = await ref.read(client).post(
          '/api/rewards/learning-event',
          data: {
            'evidence_id': 'persona_conversation_${personality.id}',
            'rule_id': 'persona_conversation_completed',
          },
        );
        final data = res.data is Map ? (res.data['data'] ?? res.data) : null;
        final awarded = data is Map
            ? (num.tryParse((data['cowries_awarded'] ?? 0).toString()) ?? 0)
            : 0;
        final duplicate = data is Map && data['duplicate'] == true;
        rewardState.value = duplicate
            ? _PersonaRewardState.alreadyClaimed
            : awarded > 0
                ? _PersonaRewardState.awarded
                : _PersonaRewardState.unavailable;
      } catch (_) {
        rewardState.value = _PersonaRewardState.unavailable;
      }
    }

    // Initialize chat session
    useEffect(() {
      if (user?.id != null && session.value == null) {
        _initializeSession(
          context,
          personalityService,
          user!.id.toString(),
          session,
          isInitializingSession,
          sessionError,
        learnerContext,
              replyPrefs,
        );
      }
      return null;
    }, [user?.id]);

    Future<void> sendMessage() async {
      if (messageController.text.trim().isEmpty || isLoading.value) return;
      if (session.value == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chat session is not ready yet. Please wait a moment.')),
          );
        }
        if (user?.id != null && !isInitializingSession.value) {
          await _initializeSession(
            context,
            personalityService,
            user!.id.toString(),
            session,
            isInitializingSession,
            sessionError,
          learnerContext,
              replyPrefs,
          );
        }
        return;
      }

      final userMessage = messageController.text.trim();
      messageController.clear();

      // Add user message to UI
      messages.value = [
        ...messages.value,
        PersonalityMessage(
          role: 'user',
          content: userMessage,
          timestamp: DateTime.now(),
        ),
      ];

      try {
        isLoading.value = true;
        await replyPrefs.loaded;
        final response = await personalityService.sendMessage(
          sessionId: session.value!.sessionId,
          message: userMessage,
          context: {...learnerContext, ...replyPrefs.toJson()},
        );

        // Add personality response
        messages.value = [
          ...messages.value,
          response,
        ];
        if (response.content.trim().isNotEmpty) {
          exchanges.value = exchanges.value + 1;
          if (exchanges.value == kPersonaCompletionExchanges) {
            rewardNoteAfter.value = messages.value.length;
            claimReward();
          }
        }
      } catch (e) {
        if (context.mounted && messageController.text.trim().isEmpty) {
          messageController.text = userMessage;
          messageController.selection =
              TextSelection.collapsed(offset: userMessage.length);
        }
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
        SentryService().captureException(
          e,
          context: {
            'screen': 'PersonalityChatScreen',
            'action': 'sendMessage',
            'personality': personality.id,
          },
        );
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      backgroundColor: LqColors.canvas,
      appBar: AppBar(
        backgroundColor: LqColors.canvas,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(personality.name),
            Text(
              personality.country,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Voice chat',
            icon: const Icon(Icons.record_voice_over_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RealtimeVoiceChatScreen(
                    language: personality.language,
                    partner: 'persona',
                    personaName: personality.name,
                    personaId: personality.id,
                    replyLanguage: replyMode.value,
                    requestContext: {
                      ...learnerContext,
                      ...replyPrefs.toJson(),
                    },
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showPersonalityInfo(context, personality);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              _personaAiDisclosure,
              semanticsLabel: _personaAiDisclosure,
              textAlign: TextAlign.center,
            ),
          ),
          if (isInitializingSession.value || sessionError.value != null)
            Container(
              width: double.infinity,
              color: sessionError.value != null
                  ? Theme.of(context).colorScheme.errorContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              padding: EdgeInsets.all(PanAfricanSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    sessionError.value != null ? Icons.warning_amber_rounded : Icons.hourglass_top_rounded,
                    size: 16,
                  ),
                  SizedBox(width: PanAfricanSpacing.xs),
                  Expanded(
                    child: Text(
                      sessionError.value ??
                          'Connecting to ${personality.name}...',
                      style: PanAfricanTypography.bodySmall(context),
                    ),
                  ),
                  if (sessionError.value != null)
                    TextButton(
                      onPressed: () async {
                        if (user?.id != null) {
                          await _initializeSession(
                            context,
                            personalityService,
                            user!.id.toString(),
                            session,
                            isInitializingSession,
                            sessionError,
                          learnerContext,
              replyPrefs,
                          );
                        }
                      },
                      child: const Text('Retry'),
                    ),
                ],
              ),
            ),
          // Messages
          Expanded(
            child: messages.value.isEmpty
                ? ListView(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    children: [
                      Text(
                        'Start a conversation with ${personality.name}',
                        style: lqText(18, weight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: PanAfricanSpacing.md),
                      if (personaLesson(personality).isNotEmpty) ...[
                        PersonaLessonCard(lesson: personaLesson(personality)),
                        SizedBox(height: PanAfricanSpacing.md),
                      ],
                      if (starters.value.isNotEmpty) ...[
                        Text('Try asking',
                            style: lqText(14,
                                weight: FontWeight.w700,
                                color: LqColors.muted)),
                        SizedBox(height: PanAfricanSpacing.sm),
                        for (final starter in starters.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _StarterChip(
                              text: starter,
                              onTap: () {
                                messageController.text = starter;
                                messageController.selection =
                                    TextSelection.collapsed(
                                        offset: starter.length);
                              },
                            ),
                          ),
                      ],
                    ],
                  )
                : Builder(builder: (context) {
                    final showReward = rewardNoteAfter.value != null &&
                        !rewardNoteDismissed.value;
                    final anchor = rewardNoteAfter.value ?? -1;
                    return ListView.builder(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    itemCount: messages.value.length + (showReward ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (showReward && index == anchor) {
                        return _PersonaCompletionCard(
                          key: const ValueKey('persona-reward-note'),
                          personalityName: personality.name,
                          reward: rewardState.value,
                          onDismiss: () => rewardNoteDismissed.value = true,
                        );
                      }
                      final messageIndex =
                          showReward && index > anchor ? index - 1 : index;
                      final message = messages.value[messageIndex];
                      return _MessageBubble(
                        message: message,
                        isUser: message.role == 'user',
                        personalityName: personality.name,
                      );
                    },
                  );
                  }),
          ),
          // Reply language and hints
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            child: _ReplyLanguageControl(
              value: replyMode.value,
              targetLabel: personaReplyTargetLabel(personality, learnerLanguage),
              onChanged: selectReplyLanguage,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: LqHintButton(
                key: ValueKey('persona-hint-${replyMode.value}'),
                steps: personaReplyHintSteps(
                  personality,
                  mode: replyMode.value,
                  learnerLanguage: learnerLanguage,
                ),
              ),
            ),
          ),
          // Input
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: const Border(top: BorderSide(color: LqColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                      ),
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                SizedBox(width: PanAfricanSpacing.sm),
                IconButton(
                  icon: isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  onPressed: (isLoading.value || session.value == null) ? null : sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _initializeSession(
    BuildContext context,
    HistoricalPersonalityService service,
    String userId,
    ValueNotifier<PersonalityChatSession?> session,
    ValueNotifier<bool> isInitializingSession,
    ValueNotifier<String?> sessionError,
    Map<String, dynamic> learnerContext,
    _ReplyPrefs replyPrefs,
  ) async {
    try {
      isInitializingSession.value = true;
      sessionError.value = null;
      await replyPrefs.loaded;
      final newSession = await service.startChatSession(
        personalityId: personality.id,
        userId: userId,
        initialContext: {...learnerContext, ...replyPrefs.toJson()},
      );
      session.value = newSession;
    } catch (e) {
      sessionError.value =
          'Unable to start a secure chat session right now. Please retry.';
      if (context.mounted) {
        ErrorHandler.showError(context, e);
      }
      SentryService().captureException(
        e,
        context: {
          'screen': 'PersonalityChatScreen',
          'action': 'initializeSession',
          'personality': personality.id,
        },
      );
    } finally {
      isInitializingSession.value = false;
    }
  }

  void _showPersonalityInfo(BuildContext context, HistoricalPersonality personality) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(personality.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${personality.country} • ${personality.language}'),
              if (personality.birthDate != null || personality.deathDate != null)
                Text('${personality.birthDate ?? ''} - ${personality.deathDate ?? ''}'),
              SizedBox(height: PanAfricanSpacing.md),
              Text(
                personality.biography,
                style: PanAfricanTypography.bodyMedium(context),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              Text(
                'Key Achievements:',
                style: PanAfricanTypography.labelLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              ...personality.achievements.map((a) => Padding(
                    padding: EdgeInsets.only(left: PanAfricanSpacing.md, top: 4),
                    child: Text('• $a', style: PanAfricanTypography.bodySmall(context)),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Message Bubble Widget
class _MessageBubble extends StatelessWidget {
  final PersonalityMessage message;
  final bool isUser;
  final String personalityName;

  const _MessageBubble({
    required this.message,
    required this.isUser,
    required this.personalityName,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(PanAfricanRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Text(
                personalityName,
                style: PanAfricanTypography.labelSmall(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            SizedBox(height: PanAfricanSpacing.xs),
            Text(
              message.content,
              style: PanAfricanTypography.bodyMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.xs),
            Text(
              _formatTime(message.timestamp),
              style: PanAfricanTypography.bodySmall(context).copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}


/// Learner replies needed before a persona conversation counts as complete.
const int kPersonaCompletionExchanges = 3;

enum _PersonaRewardState { none, pending, awarded, alreadyClaimed, unavailable }

class _StarterChip extends StatelessWidget {
  const _StarterChip({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LqColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: LqColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.chat_bubble_outline_rounded,
                  size: 18, color: LqColors.accent),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: lqText(14))),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonaCompletionCard extends StatelessWidget {
  const _PersonaCompletionCard({
    super.key,
    required this.personalityName,
    required this.reward,
    required this.onDismiss,
  });
  final String personalityName;
  final _PersonaRewardState reward;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final rewardLine = switch (reward) {
      _PersonaRewardState.awarded => 'You earned Cowries for this conversation.',
      _PersonaRewardState.alreadyClaimed =>
        'Cowries for this conversation were already collected.',
      _ => null,
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LqColors.goldTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LqColors.gold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              color: LqColors.success, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Practice milestone',
                    style: lqText(14, weight: FontWeight.w800)),
                Text(
                  'Keep the conversation going. Ask $personalityName about any topic.',
                  style: lqText(13, color: LqColors.muted),
                ),
                if (rewardLine != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(rewardLine,
                        style: lqText(13, weight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss note',
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 20, color: LqColors.ink),
          ),
        ],
      ),
    );
  }
}


const List<String> personaReplyLanguages = ['native', 'target', 'mix'];

/// SharedPreferences key for the reply-language choice of one persona.
String personaReplyLanguageKey(String personalityId, [Object? userId]) =>
    "persona_reply_language_${userId ?? 'guest'}_$personalityId";

const Map<String, String> _replyLanguageNames = {
  'yo': 'Yoruba', 'ha': 'Hausa', 'ig': 'Igbo', 'sw': 'Swahili',
  'zu': 'Zulu', 'xh': 'Xhosa', 'am': 'Amharic', 'tw': 'Twi',
  'af': 'Afrikaans', 'pcm': 'Pidgin', 'wo': 'Wolof', 'so': 'Somali',
  'ln': 'Lingala', 'sn': 'Shona', 'en': 'English', 'fr': 'French',
};

/// Name shown for the target-language choice.
String personaReplyTargetLabel(HistoricalPersonality p, String? learnerLanguage) {
  final learner = learnerLanguage?.trim() ?? '';
  final raw = learner.isNotEmpty ? learner : p.language.trim();
  if (raw.isEmpty) return 'Target language';
  final mapped = _replyLanguageNames[raw.toLowerCase()];
  if (mapped != null) return mapped;
  return raw[0].toUpperCase() + raw.substring(1);
}

/// Hints for the selected reply language.
List<String> personaReplyHintSteps(
  HistoricalPersonality p, {
  required String mode,
  String? learnerLanguage,
}) {
  final steps = personaHintSteps(p, learnerLanguage: learnerLanguage);
  if (mode == 'native') {
    return [
      'Write in your own language. You can ask about any topic.',
      'Ask a follow-up about daily life, family, work or an event from their time.',
      if (steps.isNotEmpty) 'If you want to try a new phrase: ${steps.first}',
    ];
  }
  if (mode == 'mix') {
    return [
      ...steps,
      'You can also write in your own language. Change the reply language above at any time.',
    ];
  }
  return steps;
}

class _ReplyPrefs {
  String mode = 'mix';
  String? proficiency;
  String? uiLanguage;
  bool changed = false;
  Future<void> loaded = Future<void>.value();

  Map<String, dynamic> toJson() => {
        'replyLanguage': mode,
        if (proficiency != null) 'proficiencyLanguage': proficiency,
        if (uiLanguage != null) 'uiLanguage': uiLanguage,
      };
}

class _ReplyLanguageControl extends StatelessWidget {
  const _ReplyLanguageControl({
    required this.value,
    required this.targetLabel,
    required this.onChanged,
  });

  final String value;
  final String targetLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <String, String>{
      'native': 'My language',
      'target': targetLabel,
      'mix': 'Mix',
    };
    return Semantics(
      container: true,
      label: 'Reply language',
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: LqColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LqColors.border),
        ),
        child: Row(
          children: [
            for (final option in options.entries)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == option.key,
                  child: Material(
                    color: value == option.key
                        ? LqColors.goldTint
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                      side: BorderSide(
                        color: value == option.key
                            ? LqColors.accent
                            : Colors.transparent,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('persona-reply-${option.key}'),
                      onTap: () => onChanged(option.key),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 38),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 6),
                          child: Center(
                            child: Text(
                              option.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: lqText(
                                13,
                                weight: value == option.key
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: LqColors.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
