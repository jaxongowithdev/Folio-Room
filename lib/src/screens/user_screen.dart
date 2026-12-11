import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'hall_shell.dart';
import 'overture_view.dart';

class UserScreen extends ConsumerWidget {
  const UserScreen({super.key});

  ThemeData _theme(HallType type) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'CormorantGaramond',
      brightness: type.dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: type.paper,
      colorScheme: ColorScheme(
        brightness: type.dark ? Brightness.dark : Brightness.light,
        primary: type.wine,
        onPrimary: Colors.white,
        secondary: HallPalette.gold,
        onSecondary: HallPalette.ink,
        error: type.wine,
        onError: Colors.white,
        surface: type.paper,
        onSurface: type.ink,
      ),
      splashColor: type.wine.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final mode = switch (data?.light ?? 'phone') {
      'bone' => ThemeMode.light,
      'ink' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp(
      title: 'Folio Room',
      debugShowCheckedModeBanner: false,
      theme: _theme(const HallType(false)),
      darkTheme: _theme(const HallType(true)),
      themeMode: mode,
      home: data == null
          ? const ColoredBox(color: HallPalette.bone)
          : AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              child: data.overtureSeen
                  ? const HallShell(key: ValueKey('hall'))
                  : const OvertureView(key: ValueKey('overture')),
            ),
    );
  }
}
