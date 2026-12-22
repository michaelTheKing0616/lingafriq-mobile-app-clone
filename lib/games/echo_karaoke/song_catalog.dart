/// Licence-cleared echo pieces for Echo Karaoke (P8-929).
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../../utils/media_url_resolver.dart';

/// Play hub slugs and ISO codes for Echo Karaoke catalogue lookup.
/// Unknown values stay unchanged so one language never inherits another
/// language's pieces.
const Map<String, String> kEchoKaraokePlaySlugToCatalogCode = {
  'yoruba': 'yo',
  'yo': 'yo',
  'igbo': 'ig',
  'ig': 'ig',
  'hausa': 'ha',
  'ha': 'ha',
  'swahili': 'sw',
  'kiswahili': 'sw',
  'sw': 'sw',
  'pidgin': 'pcm',
  'pcm': 'pcm',
  'zulu': 'zu',
  'zu': 'zu',
  'xhosa': 'xh',
  'xh': 'xh',
  'amharic': 'am',
  'am': 'am',
  'twi': 'tw',
  'tw': 'tw',
  'wolof': 'wo',
  'wo': 'wo',
  'afrikaans': 'af',
  'af': 'af',
};

/// Maps a Play language slug or ISO code to an Echo Karaoke catalogue key.
String echoKaraokeCatalogCodeForPlayLanguage(String language) {
  final raw = language.trim().toLowerCase();
  if (raw.isEmpty) return raw;
  return kEchoKaraokePlaySlugToCatalogCode[raw] ?? raw;
}

/// Commercial or public-domain clearance required for catalogue listing (AC4).
enum EchoSongLicenceKind {
  publicDomain,
  commissioned,
  unlicensed,
}

class EchoSongLicence {
  const EchoSongLicence({
    required this.kind,
    required this.licenceId,
    required this.citation,
  });

  final EchoSongLicenceKind kind;
  final String licenceId;
  final String citation;

  bool get isListable =>
      kind == EchoSongLicenceKind.publicDomain ||
      kind == EchoSongLicenceKind.commissioned;
}

/// One short rhyme / praise phrase the learner sings along with.
class EchoKaraokePiece {
  const EchoKaraokePiece({
    required this.id,
    required this.languageCode,
    required this.lyrics,
    required this.translationEn,
    required this.tonePattern,
    required this.licence,
    this.audioUri,
  });

  final String id;
  final String languageCode;
  final String lyrics;
  final String translationEn;

  /// Inventory tone codes per syllable (H/M/L etc.) for target contour.
  final List<String> tonePattern;
  final EchoSongLicence licence;

  /// Real recording URI. Empty or missing means the piece is not playable.
  final String? audioUri;

  List<String> syllableLabels() {
    return lyrics
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
  }
}

/// Built-in catalogue (FSI public-domain citations only; no commissioned music yet).
/// Seed rows have no recording asset, so live play withholds them until a real
/// recording is listed.
const List<EchoKaraokePiece> kEchoKaraokeSeedCatalog = [
  EchoKaraokePiece(
    id: 'yo.echo.mo-n-ko-edè',
    languageCode: 'yo',
    lyrics: 'Mo ń kọ́ èdè Yorùbá',
    translationEn: 'I am learning Yoruba',
    tonePattern: ['L', 'M', 'H', 'M', 'L', 'M'],
    licence: EchoSongLicence(
      kind: EchoSongLicenceKind.publicDomain,
      licenceId: 'fsi-yoruba',
      citation: 'register:fsi-yoruba; assets/data/patterns/yo.json#yo.pat.progressive',
    ),
  ),
  EchoKaraokePiece(
    id: 'yo.echo.oko-vehicle',
    languageCode: 'yo',
    lyrics: 'ọkọ̀',
    translationEn: 'vehicle (tone practice)',
    tonePattern: ['M', 'L'],
    licence: EchoSongLicence(
      kind: EchoSongLicenceKind.publicDomain,
      licenceId: 'fsi-yoruba',
      citation: 'assets/data/tone/minimal_pairs.json#yo.tone.oko_hoe_vehicle',
    ),
  ),
];

/// True when [audioUri] resolves to a real media URL or file path.
bool echoKaraokeHasRealRecording(String? audioUri) {
  final resolved = resolveMediaUrl(audioUri);
  return resolved != null && resolved.isNotEmpty;
}

List<EchoKaraokePiece> licensedPiecesForLanguage(String languageCode) {
  final code = echoKaraokeCatalogCodeForPlayLanguage(languageCode);
  return kEchoKaraokeSeedCatalog
      .where(
        (p) =>
            p.languageCode == code &&
            p.licence.isListable &&
            p.tonePattern.isNotEmpty,
      )
      .toList(growable: false);
}

/// Licensed pieces that also have a real recording. TTS is never treated as audio.
List<EchoKaraokePiece> playablePiecesForLanguage(String languageCode) {
  return licensedPiecesForLanguage(languageCode)
      .where((p) => echoKaraokeHasRealRecording(p.audioUri))
      .toList(growable: false);
}

/// Optional JSON extension path (same schema as seed); unlicensed rows are dropped.
Future<List<EchoKaraokePiece>> loadEchoCatalogFromAsset(
  String assetPath,
) async {
  try {
    final raw = await rootBundle.loadString(assetPath);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final items = map['pieces'];
    if (items is! List) return const [];
    final out = <EchoKaraokePiece>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      final piece = _pieceFromJson(item);
      if (piece != null && piece.licence.isListable) out.add(piece);
    }
    return out;
  } catch (_) {
    return const [];
  }
}

EchoKaraokePiece? _pieceFromJson(Map<String, dynamic> json) {
  final licenceRaw = json['licence'];
  if (licenceRaw is! Map<String, dynamic>) return null;
  final kindStr = (licenceRaw['kind'] ?? '').toString();
  final kind = switch (kindStr) {
    'public-domain' => EchoSongLicenceKind.publicDomain,
    'commissioned' => EchoSongLicenceKind.commissioned,
    _ => EchoSongLicenceKind.unlicensed,
  };
  final licence = EchoSongLicence(
    kind: kind,
    licenceId: (licenceRaw['licence_id'] ?? '').toString(),
    citation: (licenceRaw['citation'] ?? '').toString(),
  );
  final tones = json['tone_pattern'];
  final pattern = tones is List
      ? tones.map((e) => e.toString()).toList(growable: false)
      : const <String>[];
  final lyrics = (json['lyrics'] ?? '').toString();
  final language = (json['language'] ?? '').toString().trim();
  if (lyrics.isEmpty || pattern.isEmpty || language.isEmpty) return null;
  final audioRaw = (json['audio_uri'] ?? json['audioUri'] ?? '').toString();
  return EchoKaraokePiece(
    id: (json['id'] ?? lyrics).toString(),
    languageCode: echoKaraokeCatalogCodeForPlayLanguage(language),
    lyrics: lyrics,
    translationEn: (json['translation_en'] ?? '').toString(),
    tonePattern: pattern,
    licence: licence,
    audioUri: audioRaw.trim().isEmpty ? null : audioRaw.trim(),
  );
}

bool passesLicenceFilter(EchoKaraokePiece piece) => piece.licence.isListable;
