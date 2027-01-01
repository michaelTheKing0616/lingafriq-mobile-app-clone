import 'package:drift/drift.dart';
// ignore: deprecated_member_use
import 'package:drift/web.dart';

/// Web build: sql.js database kept in browser local storage under the file name.
QueryExecutor openLocalDriftExecutor(String path) =>
    // ignore: deprecated_member_use
    WebDatabase(path.split('/').last);

QueryExecutor openMemoryDriftExecutor() =>
    // ignore: deprecated_member_use
    WebDatabase.withStorage(DriftWebStorage.volatile());
