// F-137 AC1 (P-206): Settings and Profile open the same profile edit flow.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Settings edit profile opens ProfileEditScreen, not the legacy EditProfileScreen', () {
    final String settings = File('lib/screens/settings/settings_screen_material3.dart').readAsStringSync();
    expect(settings.contains('const ProfileEditScreen()'), isTrue);
    expect(RegExp(r'\bEditProfileScreen\(').hasMatch(settings), isFalse);
  });

  test('no other screen in lib opens the legacy EditProfileScreen', () {
    final List<String> callers = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .where((File f) => !f.path.endsWith('lib/screens/settings/edit_profile_screen.dart'))
        .where((File f) => RegExp(r'\bEditProfileScreen\(').hasMatch(f.readAsStringSync()))
        .map((File f) => f.path)
        .toList();
    expect(callers, isEmpty);
  });
}
