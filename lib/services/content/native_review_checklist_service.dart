import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final nativeReviewChecklistServiceProvider =
    Provider<NativeReviewChecklistService>((ref) {
  return NativeReviewChecklistService();
});

/// Loads bundled [review_checklist.json] and persists reviewer updates locally.
class NativeReviewChecklistService {
  NativeReviewChecklistService({
    Future<String> Function()? readBundledChecklist,
    Future<Directory> Function()? documentsDirectory,
  })  : _readBundledChecklist =
            readBundledChecklist ?? _defaultReadBundledChecklist,
        _documentsDirectory =
            documentsDirectory ?? getApplicationDocumentsDirectory;

  static const _assetPath = 'assets/data/review_checklist.json';
  static const _localFileName = 'review_checklist_overrides.json';

  final Future<String> Function() _readBundledChecklist;
  final Future<Directory> Function() _documentsDirectory;

  Map<String, dynamic>? _cache;

  static Future<String> _defaultReadBundledChecklist() {
    return rootBundle.loadString(_assetPath);
  }

  Future<Map<String, dynamic>> load() async {
    if (_cache != null) return _cloneMap(_cache!);
    final bundled = await _readBundledChecklist();
    final base = _parseChecklist(bundled);
    final overrides = await _readOverrides();
    if (overrides == null) {
      _cache = base;
      return _cloneMap(base);
    }
    final merged = _merge(base, overrides);
    _cache = merged;
    return _cloneMap(merged);
  }

  Future<void> updateLanguage({
    required String languageKey,
    required String status,
    String? reviewer,
    String? signedAt,
  }) async {
    final data = await load();
    final languages = Map<String, dynamic>.from(
      data['languages'] as Map<String, dynamic>,
    );
    final stored = languages[languageKey];
    if (stored is! Map) {
      throw StateError('Language is not on the stored checklist.');
    }
    final entry = Map<String, dynamic>.from(stored);
    entry['status'] = status;
    if (reviewer != null) entry['reviewer'] = reviewer;
    if (signedAt != null) entry['signed_at'] = signedAt;
    languages[languageKey] = entry;
    data['languages'] = languages;
    await _writeOverrides(data);
    _cache = data;
  }

  Future<Map<String, dynamic>?> _readOverrides() async {
    final file = await _localFile();
    if (!await file.exists()) return null;
    final raw = await file.readAsString();
    if (raw.trim().isEmpty) return null;
    return _parseOverrides(raw);
  }

  Future<void> _writeOverrides(Map<String, dynamic> data) async {
    final file = await _localFile();
    final payload = <String, dynamic>{
      'languages': data['languages'],
    };
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
  }

  Future<File> _localFile() async {
    final dir = await _documentsDirectory();
    return File('${dir.path}/$_localFileName');
  }

  Map<String, dynamic> _parseChecklist(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Review checklist is malformed.');
    }
    final data = Map<String, dynamic>.from(decoded);
    data['languages'] = _parseLanguages(data['languages'], required: true);
    if (data.containsKey('checks')) {
      data['checks'] = _parseChecks(data['checks']);
    }
    return data;
  }

  Map<String, dynamic> _parseOverrides(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Review checklist overrides are malformed.');
    }
    final data = Map<String, dynamic>.from(decoded);
    if (data.containsKey('languages')) {
      data['languages'] = _parseLanguages(data['languages'], required: true);
    }
    return data;
  }

  Map<String, dynamic> _parseLanguages(
    Object? languages, {
    required bool required,
  }) {
    if (languages == null && !required) {
      return <String, dynamic>{};
    }
    if (languages is! Map) {
      throw const FormatException('Review checklist languages are malformed.');
    }
    final parsed = <String, dynamic>{};
    for (final entry in languages.entries) {
      if (entry.value is! Map) {
        throw const FormatException('Review checklist language row is malformed.');
      }
      parsed[entry.key.toString()] = Map<String, dynamic>.from(entry.value as Map);
    }
    return parsed;
  }

  List<String> _parseChecks(Object? checks) {
    if (checks is! List) {
      throw const FormatException('Review checklist checks are malformed.');
    }
    final parsed = <String>[];
    for (final check in checks) {
      if (check is! String) {
        throw const FormatException('Review checklist checks are malformed.');
      }
      parsed.add(check);
    }
    return parsed;
  }

  Map<String, dynamic> _merge(
    Map<String, dynamic> base,
    Map<String, dynamic> overrides,
  ) {
    final merged = _cloneMap(base);
    if (overrides['languages'] is Map) {
      final baseLangs = Map<String, dynamic>.from(
        merged['languages'] as Map<String, dynamic>,
      );
      final overrideLangs = overrides['languages'] as Map<String, dynamic>;
      for (final entry in overrideLangs.entries) {
        final existingRaw = baseLangs[entry.key];
        final existing = existingRaw is Map
            ? Map<String, dynamic>.from(existingRaw)
            : <String, dynamic>{};
        existing.addAll(Map<String, dynamic>.from(entry.value as Map));
        baseLangs[entry.key] = existing;
      }
      merged['languages'] = baseLangs;
    }
    return merged;
  }

  Map<String, dynamic> _cloneMap(Map<String, dynamic> source) {
    return Map<String, dynamic>.from(
      jsonDecode(jsonEncode(source)) as Map,
    );
  }
}
