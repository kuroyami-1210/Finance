import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';
import 'providers/app_providers.dart';

class FinanceApp extends ConsumerWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    final locale = Locale(preferences?.languageCode ?? 'id');
    final seed = preferences?.themeSeed ?? 0xFF0E6F5C;
    return MaterialApp(
      title: 'Keuangan Saya',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(seedColor: seed),
      locale: locale,
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AppShell(),
    );
  }
}
