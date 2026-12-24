import 'package:flutter/material.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart'
    show AppLanguage;
import 'package:uuid/uuid.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/screens/tutor/tutor_ai_honesty.dart';

/// Dialogue roles for role selection (friend, teacher, market seller, elder).
const List<Map<String, dynamic>> kDialogueRoles = [
  {
    'id': 'friend',
    'label': 'Friend',
    'icon': Icons.people_rounded,
    'desc': 'Casual chat',
  },
  {
    'id': 'teacher',
    'label': 'Teacher',
    'icon': Icons.school_rounded,
    'desc': 'Patient guidance',
  },
  {
    'id': 'market_seller',
    'label': 'Market seller',
    'icon': Icons.store_rounded,
    'desc': 'Market scenario',
  },
  {
    'id': 'elder',
    'label': 'Elder',
    'icon': Icons.face_rounded,
    'desc': 'Respectful dialogue',
  },
];

/// Dialogue Mode — premium chat (PolieChatBubble), role selection, real-time correction overlay, tone/difficulty slider.
class TutorDialogueModeScreen extends HookConsumerWidget {
  const TutorDialogueModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messageController = useTextEditingController();
    final selectedLanguage = useState<AppLanguage>(AppLanguage.yoruba);
    final messages = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(false);
    final scrollController = useScrollController();
    final availableLanguages = AppLanguage.values;
    final selectedRole = useState<String>('friend');
    final difficulty = useState<double>(0.5); // 0 = easier, 1 = harder

    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<Map<String, dynamic>> generateDialogueTurnWithGroq({
      required String language,
      required String userMessage,
      required List<Map<String, String>> contextTurns,
      required String role,
      required double difficultyLevel,
    }) async {
      final roleDesc =
          kDialogueRoles.firstWhere(
                (r) => r['id'] == role,
                orElse: () => kDialogueRoles.first,
              )['label']
              as String;
      final difficultyDesc = difficultyLevel < 0.4
          ? 'Use simple vocabulary and short sentences.'
          : (difficultyLevel > 0.7
                ? 'Use richer vocabulary and longer sentences; correct subtle errors.'
                : 'Use moderate complexity.');
      final prompt =
          '''
You are Polie, an elite African language tutor.
Run a realistic practice dialogue in the TARGET_LANGUAGE. You are playing the role of: $roleDesc. $difficultyDesc
Respond in TARGET_LANGUAGE in the "response" field only. Put short English hints in "hints" only.

TARGET_LANGUAGE: $language
ROLE: $roleDesc

Conversation context (most recent last):
${contextTurns.map((t) => '${t['role']}: ${t['content']}').join('\n')}

User message: $userMessage

Return STRICT JSON ONLY (no markdown) in this exact shape:
{
  "response": "Polie's reply in $language (with correct diacritics if applicable)",
  "corrections": [
    {"original": "user text snippet", "corrected": "corrected snippet", "reason": "short explanation"},
    {"original": "...", "corrected": "...", "reason": "..."}
  ],
  "hints": ["One actionable tip or micro-exercise only when it would genuinely help the learner"]
}

Rules:
- If user message is already correct, return an empty array for "corrections".
- Be concise: response 1-4 sentences.
- Contextual hints (prompt-side): Provide "hints" only when genuinely helpful (e.g. after a correction, when the user made a clear mistake, or when they might be stuck). When the user wrote well or the reply is straightforward, return an empty array for "hints". Do not add hints on every turn.
''';

      final messages = <Map<String, String>>[
        {'role': 'user', 'content': prompt},
      ];
      final resp = await ApiService.post(
        '/api/ai/chat/completion',
        data: {
          'messages': messages
              .map((m) => {'role': m['role'], 'content': m['content']!})
              .toList(),
          'systemPrompt':
              'You output only valid JSON. Never include markdown or commentary.',
          'temperature': 0.3,
          'max_tokens': 700,
          'language': language,
          'languageCode': selectedLanguage.value.code,
          'sourceLanguage': 'en',
          'targetLanguage': selectedLanguage.value.code,
          'cefr': 'A1',
          'mode': 'dialogue',
        },
      );
      if (resp.statusCode != 200 || resp.data == null) {
        throw Exception('AI request failed. Please try again.');
      }
      final content = (resp.data is Map)
          ? (resp.data['content']?.toString() ?? '')
          : '';
      if (content.trim().isEmpty)
        throw Exception('AI returned an empty response. Please try again.');
      return parseTutorJsonOrThrow(content);
    }

    Future<void> sendMessage() async {
      if (messageController.text.isEmpty) return;

      final userMessage = {
        'id': const Uuid().v4(),
        'text': messageController.text,
        'sender': 'user',
        'timestamp': DateTime.now(),
      };

      messages.value = [...messages.value, userMessage];
      messageController.clear();

      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });

      isLoading.value = true;
      await safeAsync(
        context: context,
        operation: () async {
          final contextTurns = messages.value
              .map(
                (m) => {
                  'role': (m['sender'] == 'user') ? 'user' : 'assistant',
                  'content': (m['text'] ?? '').toString(),
                },
              )
              .toList();

          final result = await generateDialogueTurnWithGroq(
            language: selectedLanguage.value.name,
            userMessage: userMessage['text'].toString(),
            contextTurns: contextTurns,
            role: selectedRole.value,
            difficultyLevel: difficulty.value,
          );

          final String reply = (result['response'] ?? '').toString().trim();
          if (reply.isEmpty) {
            throw Exception(
              'No reply came back. The tutor cannot answer right now. Try again later. Polie did not speak for you.',
            );
          }

          final polieMessage = {
            'id': const Uuid().v4(),
            'text': reply,
            'sender': 'polie',
            'timestamp': DateTime.now(),
            'corrections': result['corrections'],
            'hints': result['hints'],
          };

          messages.value = [...messages.value, polieMessage];
        },
        errorContext: 'sendMessage',
        showError: true,
        onError: (_) {
          messageController.text = userMessage['text'].toString();
          messages.value = messages.value
              .where(
                (Map<String, dynamic> turn) => turn['id'] != userMessage['id'],
              )
              .toList();
        },
      );
      isLoading.value = false;
    }

    return LoadingOverlay(
      isLoading: isLoading.value,
      message: 'Sending message...',
      child: Scaffold(
        backgroundColor: LqColors.canvas,
        // The AI disclosure stays reachable from the "AI" info button in the
        // header (opens AiDisclosureBar details plus the curriculum note).
        body: SafeArea(
          child: Container(
            color: LqColors.canvas,
            child: SafeArea(
              child: Column(
                children: [
                  // Header: back, title, language
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: PolieSpacing.sm,
                      vertical: PolieSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          label: 'Go back',
                          button: true,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: LqColors.ink,
                              semanticLabel: 'Back',
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                'Practice Dialogue',
                                maxLines: 1,
                                style: lqText(22, weight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ),
                        Semantics(
                          label:
                              'Select language. Current: ${selectedLanguage.value.displayName}',
                          button: true,
                          child: PolieLanguagePill(
                            label: selectedLanguage.value.displayName,
                            isSelected: true,
                            accentColor: LqColors.accent,
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: LqColors.canvas,
                                showDragHandle: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (ctx) => Container(
                                  padding: EdgeInsets.all(PolieSpacing.lg),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Language',
                                        style: lqText(20, weight: FontWeight.w800),
                                      ),
                                      SizedBox(height: PolieSpacing.md),
                                      ...availableLanguages.map(
                                        (lang) => ListTile(
                                          title: Text(
                                            lang.displayName,
                                            style: lqText(
                                              16,
                                              weight:
                                                  lang == selectedLanguage.value
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                          trailing: lang == selectedLanguage.value
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  color: LqColors.accent,
                                                )
                                              : null,
                                          onTap: () {
                                            selectedLanguage.value = lang;
                                            Navigator.pop(ctx);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const _TutorAiInfoButton(),
                        SizedBox(width: PolieSpacing.xs),
                      ],
                    ),
                  ),
                  // Role selection chips
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: PolieSpacing.md,
                      vertical: PolieSpacing.xs,
                    ),
                    child: Wrap(
                      spacing: PolieSpacing.sm,
                      runSpacing: PolieSpacing.xs,
                      children: kDialogueRoles.map((r) {
                        final id = r['id'] as String;
                        final isSelected = selectedRole.value == id;
                        return Semantics(
                            label:
                                'Role: ${r['label']}. ${isSelected ? 'Selected' : ''}',
                            button: true,
                            child: FilterChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    r['icon'] as IconData,
                                    size: 16.sp,
                                    color: isSelected
                                        ? LqColors.accent
                                        : LqColors.muted,
                                    semanticLabel: r['label'] as String,
                                  ),
                                  SizedBox(width: PolieSpacing.xs),
                                  Text(
                                    r['label'] as String,
                                    style: lqText(
                                      14,
                                      weight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? LqColors.accent
                                          : LqColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                              selected: isSelected,
                              onSelected: (v) {
                                HapticFeedback.selectionClick();
                                selectedRole.value = id;
                              },
                              showCheckmark: false,
                              selectedColor: LqColors.accentTint,
                              backgroundColor: LqColors.canvas,
                              side: BorderSide(
                                color: isSelected
                                    ? LqColors.accent
                                    : LqColors.border,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                        );
                      }).toList(),
                    ),
                  ),
                  // Tone / difficulty slider
                  Semantics(
                    label:
                        'Difficulty: Easier to Harder. Adjust to change response complexity.',
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: PolieSpacing.lg,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Easier',
                            style: lqText(13, weight: FontWeight.w600, color: LqColors.muted),
                          ),
                          Expanded(
                            child: Slider(
                              value: difficulty.value,
                              onChanged: (v) => difficulty.value = v,
                              activeColor: LqColors.accent,
                              inactiveColor: LqColors.track,
                            ),
                          ),
                          Text(
                            'Harder',
                            style: lqText(13, weight: FontWeight.w600, color: LqColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (messages.value.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: PolieSpacing.lg,
                        vertical: PolieSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: LqProgress(
                              value:
                                  messages.value
                                      .where((m) => m['sender'] == 'user')
                                      .length /
                                  5,
                              height: 10,
                            ),
                          ),
                          SizedBox(width: PolieSpacing.sm),
                          Text(
                            '${messages.value.where((m) => m['sender'] == 'user').length.clamp(0, 5)} of 5 turns',
                            style: lqText(
                              13,
                              weight: FontWeight.w800,
                              color: LqColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: messages.value.isEmpty
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.all(PolieSpacing.lg),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const LingAiMascot(
                                    pose: LingAiMascotPose.wave,
                                    size: 120,
                                  ),
                                  SizedBox(height: PolieSpacing.md),
                                  Text(
                                    'Start a conversation with LingAI',
                                    textAlign: TextAlign.center,
                                    style: lqText(17, weight: FontWeight.w700),
                                  ),
                                  SizedBox(height: PolieSpacing.xs),
                                  Text(
                                    'Pick a role above, or tap a starter.',
                                    textAlign: TextAlign.center,
                                    style: lqText(14, color: LqColors.muted),
                                  ),
                                  SizedBox(height: PolieSpacing.lg),
                                  Text(
                                    'Conversation starters',
                                    style: lqText(
                                      13,
                                      weight: FontWeight.w800,
                                      color: LqColors.muted,
                                    ),
                                  ),
                                  SizedBox(height: PolieSpacing.sm),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: PolieSpacing.sm,
                                    runSpacing: PolieSpacing.sm,
                                    children: [
                                      for (final starter
                                          in _dialogueStarters(
                                            selectedLanguage.value.code,
                                          ))
                                        LqChip(
                                          text: starter,
                                          fontSize: 15,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            messageController.text = starter;
                                            sendMessage();
                                          },
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            padding: EdgeInsets.all(PolieSpacing.md),
                            itemCount: messages.value.length,
                            itemBuilder: (context, index) {
                              final message = messages.value[index];
                              return _DialogueMessageItem(
                                    message: message,
                                    isDark: isDark,
                                  )
                                  .animate(delay: (index * 50).ms)
                                  .fadeIn(duration: 200.ms)
                                  .slideX(
                                    begin: message['sender'] == 'user'
                                        ? 0.2
                                        : -0.2,
                                  );
                            },
                          ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: LqColors.canvas,
                      border: Border(top: BorderSide(color: LqColors.border)),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      PolieSpacing.md,
                      PolieSpacing.sm,
                      PolieSpacing.md,
                      PolieSpacing.sm,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            label: 'Type your message',
                            child: TextField(
                              controller: messageController,
                              decoration: InputDecoration(
                                hintText: 'Type your message...',
                                hintStyle: lqText(16, color: LqColors.muted),
                                filled: true,
                                fillColor: LqColors.slot,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(
                                    color: LqColors.accent,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              style: lqText(16),
                              onSubmitted: (_) => sendMessage(),
                            ),
                          ),
                        ),
                        SizedBox(width: PolieSpacing.sm),
                        Semantics(
                          label: isLoading.value ? 'Sending' : 'Send message',
                          button: true,
                          child: IconButton(
                            icon: isLoading.value
                                ? SizedBox(
                                    width: 24.w,
                                    height: 24.h,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        LqColors.accent,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.send_rounded,
                                    color: isLoading.value
                                        ? LqColors.muted
                                        : LqColors.accent,
                                    semanticLabel: 'Send',
                                  ),
                            onPressed: isLoading.value ? null : sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Expression state for Polie avatar micro-expressions.
enum _PolieExpression { neutral, thinking, encouraging }

/// Single message row: AI avatar for Polie, PolieChatBubble, correction overlay, confidence nudges (hints).
class _DialogueMessageItem extends StatefulWidget {
  final Map<String, dynamic> message;
  final bool isDark;

  const _DialogueMessageItem({required this.message, required this.isDark});

  @override
  State<_DialogueMessageItem> createState() => _DialogueMessageItemState();
}

class _DialogueMessageItemState extends State<_DialogueMessageItem> {
  bool _hintsExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message['sender'] == 'user';
    final text = widget.message['text']?.toString() ?? '';
    final corrections = widget.message['corrections'] as List?;
    final hints = widget.message['hints'] as List?;
    final hasHints = hints != null && hints.isNotEmpty;

    String? correctionText;
    if (corrections != null && corrections.isNotEmpty) {
      correctionText = corrections
          .map((c) {
            if (c is Map) return '${c['original']} → ${c['corrected']}';
            return c.toString();
          })
          .join(' • ');
    }

    final expression = !isUser
        ? (hasHints
              ? _PolieExpression.thinking
              : (correctionText != null && correctionText.isNotEmpty)
              ? _PolieExpression.encouraging
              : _PolieExpression.neutral)
        : _PolieExpression.neutral;

    return Padding(
      padding: EdgeInsets.only(bottom: PolieSpacing.sm),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                LingAiMascot(
                  pose: switch (expression) {
                    _PolieExpression.thinking => LingAiMascotPose.determined,
                    _PolieExpression.encouraging =>
                      LingAiMascotPose.thumbsUp,
                    _ => LingAiMascotPose.idle,
                  },
                  size: 44.w,
                  decorative: true,
                ),
                SizedBox(width: PolieSpacing.sm),
              ],
              Flexible(
                child: _DialogueBubble(
                  text: text,
                  isUser: isUser,
                  correctionText: correctionText,
                ),
              ),
              if (isUser) SizedBox(width: PolieSpacing.sm),
            ],
          ),
          if (hasHints)
            Padding(
              padding: EdgeInsets.only(
                top: PolieSpacing.xs,
                left: PolieSpacing.md,
                right: PolieSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: _hintsExpanded
                        ? 'Hide hint'
                        : 'Need a hint? Tap to expand',
                    button: true,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _hintsExpanded = !_hintsExpanded);
                      },
                      child: _HintCard(
                        padding: EdgeInsets.symmetric(
                          horizontal: PolieSpacing.sm,
                          vertical: PolieSpacing.xs,
                        ),
                        borderRadius: PolieRadius.sm,
                        child: Row(
                          children: [
                            Icon(
                              _hintsExpanded
                                  ? Icons.lightbulb_rounded
                                  : Icons.lightbulb_outline_rounded,
                              size: 16.sp,
                              color: LqColors.warm,
                              semanticLabel: _hintsExpanded
                                  ? 'Hint expanded'
                                  : 'Hint',
                            ),
                            SizedBox(width: PolieSpacing.xs),
                            Text(
                              _hintsExpanded ? 'Hide hint' : 'Need a hint?',
                              style: PolieTypography.label(
                                context,
                              ).copyWith(
                                color: LqColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: PolieSpacing.xs),
                            Icon(
                              _hintsExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 18.sp,
                              color: LqColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_hintsExpanded)
                    Padding(
                      padding: EdgeInsets.only(top: PolieSpacing.xs),
                      child: _HintCard(
                        padding: EdgeInsets.symmetric(
                          horizontal: PolieSpacing.sm,
                          vertical: PolieSpacing.xs,
                        ),
                        borderRadius: PolieRadius.sm,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: hints
                              .map<Widget>(
                                (h) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom: PolieSpacing.xs,
                                  ),
                                  child: Text(
                                    h.toString(),
                                    style: PolieTypography.bodySmall(context),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Chat bubble in the lesson/quiz style: soft red tint for the learner,
/// light grey for LingAI, with a gentle correction card underneath.
class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    required this.text,
    required this.isUser,
    this.correctionText,
  });

  final String text;
  final bool isUser;
  final String? correctionText;

  @override
  Widget build(BuildContext context) {
    final correction = correctionText;
    final hasCorrection = correction != null && correction.isNotEmpty;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: PolieSpacing.xs,
          horizontal: PolieSpacing.xs,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: PolieSpacing.md,
          vertical: PolieSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isUser ? LqColors.accentTint : LqColors.slot,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: Border.all(
            color: isUser
                ? LqColors.accent.withValues(alpha: 0.35)
                : LqColors.border,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: lqText(16, height: 1.4)),
            if (hasCorrection) ...[
              SizedBox(height: PolieSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: LqColors.goldTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_note_rounded,
                      size: 18,
                      color: LqColors.ink,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        correction,
                        style: lqText(13, weight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Flat hint card: soft gold tint with a light border (no glass, no glow).
class _HintCard extends StatelessWidget {
  const _HintCard({required this.child, this.padding, this.borderRadius});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LqColors.goldTint,
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
        border: Border.all(color: LqColors.gold, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Tappable conversation starters for the Dialogue start screen.
List<String> _dialogueStarters(String code) {
  switch (code.toLowerCase()) {
    case 'yo':
    case 'yoruba':
      return const ['Ẹ káàsán!', 'How do I greet an elder?', 'Báwo ni?'];
    case 'ha':
    case 'hausa':
      return const ['Ina kwana!', 'How do I greet an elder?', 'Yaya kake?'];
    case 'ig':
    case 'igbo':
      return const ['Kedu!', 'How do I greet an elder?', 'Ị bọọla chi?'];
    case 'sw':
    case 'swahili':
      return const ['Habari!', 'How do I greet an elder?', 'Hujambo?'];
  }
  return const ['Say hello to me', 'How do I greet an elder?', 'Let us practice introductions'];
}

/// Small "AI" info button: opens the AI disclosure and the curriculum note.
class _TutorAiInfoButton extends StatelessWidget {
  const _TutorAiInfoButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'About AI in this mode',
      child: InkWell(
        key: const ValueKey('tutor-ai-info'),
        borderRadius: BorderRadius.circular(999),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: LqColors.canvas,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            side: BorderSide(color: LqColors.border),
          ),
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Text(
                    'About AI in LingAfriq',
                    style: lqText(18, weight: FontWeight.w800),
                  ),
                ),
                const AiDisclosureBar(),
                const TutorCurriculumNotice(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: LqButton(
                    label: 'Got it',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: Container(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LqColors.border, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: LqColors.muted,
              ),
              const SizedBox(width: 4),
              Text(
                'AI',
                style: lqText(13, weight: FontWeight.w800, color: LqColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
