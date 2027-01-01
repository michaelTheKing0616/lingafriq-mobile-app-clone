import 'dart:ui' as ui;

String get platformOperatingSystem => 'web';
String get platformLocaleName => ui.PlatformDispatcher.instance.locale.toString();
