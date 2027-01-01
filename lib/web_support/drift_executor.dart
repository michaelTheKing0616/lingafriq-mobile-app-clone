// Picks the Drift executor: native sqlite on mobile/desktop, sql.js on web.
export 'drift_executor_io.dart' if (dart.library.js_interop) 'drift_executor_web.dart';
