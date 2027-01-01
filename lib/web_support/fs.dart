// Minimal dart:io stand-ins used by the local database service.
export 'fs_io.dart' if (dart.library.js_interop) 'fs_web.dart';
