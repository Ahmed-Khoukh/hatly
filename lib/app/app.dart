import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import 'config/locale_controller.dart';
import 'config/router.dart';
import 'config/theme.dart';

/// Root Application Widget wrapped in [ConsumerWidget] to watch router, theme, and locale configuration.
class HatlyApp extends ConsumerWidget {
  const HatlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final activeTheme = ref.watch(activeThemeProvider);
    final activeLocale = ref.watch(activeLocaleProvider);
    final resolvedTheme = activeTheme.themeDataFor(activeLocale);

    return MaterialApp.router(
      title: activeLocale.languageCode == 'ar' ? 'هاتلي' : 'Hatly',
      locale: activeLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: resolvedTheme,
      darkTheme: resolvedTheme,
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
