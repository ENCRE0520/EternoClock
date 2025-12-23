import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'router/app_router.dart';

/// Main app widget
class EternoApp extends StatefulWidget {
  const EternoApp({super.key});

  @override
  State<EternoApp> createState() => _EternoAppState();
}

class _EternoAppState extends State<EternoApp> {
  @override
  void initState() {
    super.initState();
    // Enable immersive mode on startup
    AppTheme.enableImmersiveMode();
    AppTheme.setPreferredOrientations();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Eterno',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
