import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

QueryExecutor openLocalDriftExecutor(String path) => NativeDatabase(File(path));

QueryExecutor openMemoryDriftExecutor() => NativeDatabase.memory();
