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
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const Spacer(flex: 2),
                    const HallClef(height: 88),
                    const SizedBox(height: 20),
                    Text('A YARD BOOK', style: type.kicker()),
                    const SizedBox(height: 8),
                    Text('Linden Yard', style: type.display(44, color: type.ink)),
                    const SizedBox(height: 14),
                    Text(
                      'One card per hive. See which box is queenright before the first lid comes off.',
                      style: type.body(17, color: type.ink),
                    ),
                    const Spacer(flex: 3),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: HallPalette.leaf,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: () => ref.read(hallProvider.notifier).finishOverture(),
                        child: const Text(
                          'Start the walk',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
