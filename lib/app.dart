import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/defaults.dart';
import 'features/shell/app_shell.dart';
import 'providers/app_providers.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    final locale = Locale(preferences?.languageCode ?? 'id');
    Intl.defaultLocale = locale.languageCode;
    final seed = preferences?.themeSeed ?? defaultThemeSeed;
    return MaterialApp(
      title: 'MyDuit',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(seedColor: seed),
      locale: locale,
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AppShell(),
    );
  }
}
