import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app.dart';
import '../../core/config/demo_mode_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final demoController = await DemoModeController.create();
  runApp(
    ProviderScope(
      overrides: [
        demoModeProvider.overrideWith((ref) => demoController),
      ],
      child: const HamyarApp(),
    ),
  );
}
