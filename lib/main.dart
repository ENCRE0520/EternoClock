import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Screen service (wakelock) is now managed by individual screens

  runApp(
    const ProviderScope(
      child: EternoApp(),
    ),
  );
}
