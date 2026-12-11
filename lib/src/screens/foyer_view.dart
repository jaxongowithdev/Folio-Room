import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/hall_share.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';

const privacyPolicy = 'https://freeprivacyone.netdummy.org/LINDENYARD_privacy.html';

class FoyerView extends ConsumerWidget {
  const FoyerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final light = data?.light ?? 'phone';

    return StaffScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 36),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, color: type.ink),
              ),
            ),
            Text('Bench', style: type.display(34)),
            const SizedBox(height: 8),
            Text(
              'Linden Yard stays on this phone. The yard log is never uploaded.',
              style: type.body(16),
            ),
            const SectionLabel('LIGHT'),
            ChoiceRow(
              label: 'Straw paper',
              selected: light == 'straw',
              onTap: () => ref.read(hallProvider.notifier).setLight('straw'),
            ),
            ChoiceRow(
              label: 'Dusk',
              selected: light == 'dusk',
              onTap: () => ref.read(hallProvider.notifier).setLight('dusk'),
            ),
            ChoiceRow(
              label: 'Match the phone',
              selected: light == 'phone',
              onTap: () => ref.read(hallProvider.notifier).setLight('phone'),
            ),
            const SectionLabel('YARD FILE'),
            _CatalogRow(
              label: 'Export yard',
              trailing: 'JSON',
              onTap: () => _export(context, ref),
            ),
            _CatalogRow(
              label: 'Restore yard',
              trailing: 'FILE',
              onTap: () => _restore(context, ref),
            ),
            const SectionLabel('ABOUT'),
            _CatalogRow(
              label: 'Privacy policy',
              trailing: 'WEB',
              onTap: () => _openPrivacy(context),
            ),
            const SizedBox(height: 8),
            Text('Version 1.0.0  ·  Offline apiary log', style: type.body(16)),
            const SizedBox(height: 6),
            Text('No account. No tracking. Local only.', style: type.body(16)),
          ],
        ),
      ),
    );
  }

  Future<void> _openPrivacy(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(privacyPolicy),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      _note(context, 'Could not open the privacy policy.');
    }
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final json = ref.read(hallProvider.notifier).exportCatalog();
      await shareHallJson(json);
    } catch (_) {
      if (!context.mounted) return;
      _note(context, 'Could not export the yard.');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      final bytes = picked?.files.single.bytes;
      if (bytes == null || !context.mounted) return;
      final ok = await confirmHall(
        context,
        title: 'Restore the yard',
        message: 'This replaces every yard and hive on this phone.',
        confirm: 'Restore',
      );
      if (!ok || !context.mounted) return;
      ref.read(hallProvider.notifier).restoreCatalog(utf8.decode(bytes));
      _note(context, 'The yard is restored.');
    } on FormatException {
      if (!context.mounted) return;
      _note(context, 'That file is not a Linden Yard log.');
    } catch (_) {
      if (!context.mounted) return;
      _note(context, 'Could not restore the yard.');
    }
  }

  void _note(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CatalogRow extends StatelessWidget {
  const _CatalogRow({
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  final String label;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: type.body(18))),
            Text(
              trailing,
              style: type.body(13, color: type.muted, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
