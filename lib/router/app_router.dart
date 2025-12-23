import 'package:go_router/go_router.dart';

import '../features/clock/presentation/screens/clock_screen.dart';

/// App router configuration
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'clock',
      builder: (context, state) => const ClockScreen(),
    ),
  ],
);
