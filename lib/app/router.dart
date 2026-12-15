import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/screens/placeholder_screen.dart';

// go_router only detects the old `package:flutter/material.dart` MaterialApp,
// not `material_ui`'s. Without an explicit pageBuilder it falls back to pages
// with no transition, so each route builds a material_ui MaterialPage itself.
final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => MaterialPage<void>(
        key: state.pageKey,
        child: const PlaceholderScreen(),
      ),
    ),
  ],
);
