import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/router.dart';
import 'config/theme.dart';

/// Root Application Widget wrapped in [ConsumerWidget] to watch router configuration.
class HatlyApp extends ConsumerWidget {
  const HatlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final activeTheme = ref.watch(activeThemeProvider);

    return MaterialApp.router(
      title: 'Hatly',
      theme: activeTheme.themeData,
      darkTheme: activeTheme.themeData,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child,
        );
      },
    );
  }
}
