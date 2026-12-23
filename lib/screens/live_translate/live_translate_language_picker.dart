import 'package:flutter/material.dart';
import 'package:lingafriq/services/live_translate/live_translate_stt_support.dart';
import 'package:lingafriq/utils/supported_languages.dart';

String liveTranslateLanguageLabel(String code) {
  if (code == 'english') return 'English';
  final info = SupportedLanguages.getLanguageInfo(code);
  final name = info['name']?.toString();
  if (name != null && name.isNotEmpty) return name;
  return code;
}

/// Closed language list. Learners cannot type a language code.
///
/// A missing [value] stays unlabeled. The picker does not invent English
/// or Yoruba for a blank selection.
class LiveTranslateLanguagePicker extends StatelessWidget {
  const LiveTranslateLanguagePicker({
    super.key,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final choices = liveTranslateLanguageChoices();
    final selected = (value != null && choices.contains(value)) ? value : null;
    return DropdownButtonFormField<String>(
      key: ValueKey<String>('$label-${selected ?? ''}'),
      initialValue: selected,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final code in choices)
          DropdownMenuItem<String>(
            value: code,
            child: Text(liveTranslateLanguageLabel(code)),
          ),
      ],
      onChanged: enabled
          ? (next) {
              if (next != null) onChanged(next);
            }
          : null,
    );
  }
}
