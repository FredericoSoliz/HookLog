import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/constants.dart';
import 'core/router.dart';
import 'core/theme.dart';

/// Root widget that sets up the theme and the router.
class HookLogApp extends StatefulWidget {
  const HookLogApp({super.key});

  @override
  State<HookLogApp> createState() => _HookLogAppState();
}

class _HookLogAppState extends State<HookLogApp> {
  final GoRouter _router = createRouter();

  /// Releases the router when the app is closed.
  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
