import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';

class OvertureView extends ConsumerWidget {
  const OvertureView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = HallType.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: type.paper,
        body: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: StaffPainter(type))),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => ref.read(hallProvider.notifier).finishOverture(),
                        child: Text(
                          'Later',
                          style: type.body(15, color: type.muted, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    const HallClef(height: 96),
                    const SizedBox(height: 22),
                    Text('A BINDERY', style: type.kicker()),
                    const SizedBox(height: 10),
                    Text('Folio Room', textAlign: TextAlign.center, style: type.italic(58)),
                    const SizedBox(height: 16),
                    Text(
                      'One card per signature. Know which gathering is sewn before the boards go on.',
                      textAlign: TextAlign.center,
                      style: type.body(17),
                    ),
                    const Spacer(flex: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: type.ink,
                          foregroundColor: type.paper,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(),
                        ),
                        onPressed: () => ref.read(hallProvider.notifier).finishOverture(),
                        child: const Text(
                          'Open a job',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
