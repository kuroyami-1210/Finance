import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import 'empty_state.dart';

/// Tampilan error standar saat data gagal dimuat.
class DataErrorView extends ConsumerWidget {
  const DataErrorView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: 'Gagal memuat data',
      message:
          message ??
          'Terjadi kendala saat membaca data keuanganmu. Coba muat ulang.',
      actionLabel: 'Coba Lagi',
      onAction: () => refreshFinanceData(ref),
    );
  }
}

/// Indikator loading yang konsisten.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
    );
  }
}
