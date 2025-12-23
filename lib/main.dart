import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'shared/services/screen_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize screen service (wakelock)
  await ScreenService.enableWakelock();

  runApp(
    const ProviderScope(
      child: EternoApp(),
    ),
  );
}
