import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'src/presentation/focus_trace_app.dart';
import 'src/presentation/screens/block_screen.dart';
import 'src/presentation/screens/take_a_break_screen.dart';
import 'src/application/services/background_sync.dart';

@pragma('vm:entry-point')
Future<void> backgroundSync() => backgroundSyncEntrypoint();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const ProviderScope(child: FocusTraceApp()));
}

/// BreakActivity's entry point: only the Take a breather screen.
@pragma('vm:entry-point')
void takeABreakMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: TakeABreakApp()));
}

/// BlockActivity's entry point: only the block screen.
@pragma('vm:entry-point')
void blockScreenMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: BlockScreenApp()));
}
