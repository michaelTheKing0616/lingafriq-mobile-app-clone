charter: v2

# P0-VER-04: `assets/audio` in pubspec and built manifest (2027-01-02)

Claim (`docs/source/ELEVATION.md:1124`): `assets/audio` is not in pubspec assets; media was stripped from the copy.

| Check | Result |
|---|---|
| `pubspec.yaml` | **Present** at `pubspec.yaml:222` (`- assets/audio/`). Added by commit `05dfd5fd` (P5-005, 2026-10-26); absent before that. |
| Built manifest `build/web/assets/AssetManifest.bin.json` | **Absent**. The file is one base64 line (line 1). Decoded, 0 of 320 keys contain `assets/audio` and none is an audio file. |
| Working tree | Only `assets/audio/quests/kumasi_ch1_ambient.json` (`asset_path: null`, `assets/audio/quests/kumasi_ch1_ambient.json:5`). No audio files under `assets/`. |
| `assets/data/audio_manifest.json` | 2,726 `assets/audio/...` paths (first at `assets/data/audio_manifest.json:19`); none exists on disk. |

Git history has no deletion under `assets/audio`. The first commit `fc0e67da` says "Initial sanitized import from main app repo (no secrets, all current files)".

**Verdict: Not-verified.** The media is missing, but this repo does not show that it was stripped, and `assets/audio` is now listed in pubspec.
