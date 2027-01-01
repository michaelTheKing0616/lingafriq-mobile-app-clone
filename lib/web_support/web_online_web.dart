import 'package:web/web.dart' as web;

/// Browser online flag (navigator.onLine).
bool isBrowserOnline() => web.window.navigator.onLine;
