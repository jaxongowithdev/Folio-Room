import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/hall_data.dart';

class HallPalette {
  static const bone = Color(0xFFF3EEE4);
  static const ink = Color(0xFF1C1915);
  static const muted = Color(0xFF6E675C);
  static const line = Color(0xFFDDD4C4);
  static const brass = Color(0xFF8C6239);
  static const cream = Color(0xFFFBF7F0);

  static const night = Color(0xFF141311);
  static const nightInk = Color(0xFFF3EEE4);
  static const nightMuted = Color(0xFFC4BBA8);
  static const nightLine = Color(0xFF2E2A24);
  static const nightBrass = Color(0xFFD4A574);

  static const straw = bone;
  static const ivory = bone;
  static const wine = brass;
  static const gold = brass;
  static const leaf = ink;
  static const stage = night;
  static const blush = Color(0xFFE4D8C8);
  static const mist = Color(0xFF8A8174);
  static const key = bone;
}

class HallType {
  const HallType(this.dark);

  final bool dark;

  static HallType of(BuildContext context) {
    return HallType(Theme.of(context).brightness == Brightness.dark);
  }

  Color get paper => dark ? HallPalette.night : HallPalette.bone;
  Color get ink => dark ? HallPalette.nightInk : HallPalette.ink;
  Color get muted => dark ? HallPalette.nightMuted : HallPalette.muted;
  Color get line => dark ? HallPalette.nightLine : HallPalette.line;
  Color get wine => dark ? HallPalette.nightBrass : HallPalette.brass;
  Color get card => dark ? const Color(0xFF211E1A) : HallPalette.cream;

  TextStyle display(double size, {Color? color, FontWeight weight = FontWeight.w600}) {
    return TextStyle(
      fontFamily: 'CormorantGaramond',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: -0.4,
      color: color ?? ink,
      height: 0.95,
    );
  }

  TextStyle italic(double size, {Color? color, FontWeight weight = FontWeight.w500}) {
    return TextStyle(
      fontFamily: 'CormorantGaramond',
      fontStyle: FontStyle.italic,
      fontSize: size,
      fontWeight: weight,
      color: color ?? ink,
      height: 1.15,
    );
  }

  TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w500}) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? ink,
      height: 1.35,
    );
  }

  TextStyle kicker() {
    return TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
      color: wine,
      height: 1.2,
    );
  }

  TextStyle action() {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: wine,
    );
  }
}

class StaffPainter extends CustomPainter {
  StaffPainter(this.type);

  final HallType type;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = type.paper);
    final paint = Paint()
      ..color = type.line
      ..strokeWidth = 1;
    for (var y = 22.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final margin = Paint()
      ..color = type.wine.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(18, 0), Offset(18, size.height), margin);
  }

  @override
  bool shouldRepaint(StaffPainter oldDelegate) => oldDelegate.type.dark != type.dark;
}

class StaffScaffold extends StatelessWidget {
  const StaffScaffold({
    super.key,
    required this.body,
    this.bottom,
    this.floating,
  });

  final Widget body;
  final Widget? bottom;
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: type.paper,
      floatingActionButton: floating,
      bottomNavigationBar: bottom,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: StaffPainter(type))),
            body,
          ],
        ),
      ),
    );
  }
}

class BenchHeader extends StatelessWidget {
  const BenchHeader({
    super.key,
    required this.onSearch,
    required this.onRoom,
  });

  final VoidCallback onSearch;
  final VoidCallback onRoom;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, top + 4, 8, 0),
      child: Row(
        children: [
          Expanded(child: Text('Folio Room', style: type.italic(32))),
          IconButton(
            tooltip: 'Search',
            onPressed: onSearch,
            icon: Icon(Icons.search, color: type.ink),
          ),
          TextButton(
            onPressed: onRoom,
            child: Text(
              'ROOM',
              style: type.body(12, color: type.wine, weight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class FolioBar extends StatelessWidget {
  const FolioBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const labels = ['JOBS', 'QUIRES', 'NEXT', 'SEW'];

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: type.paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 0, 8, 6 + bottom),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: type.line)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: i == index ? type.wine : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                          color: i == index ? type.wine : type.muted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class HallClef extends StatelessWidget {
  const HallClef({super.key, this.height = 72});

  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(height * 0.78, height),
      painter: const _QuirePainter(),
    );
  }
}

class _QuirePainter extends CustomPainter {
  const _QuirePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.06, size.width * 0.84, size.height * 0.88),
      const Radius.circular(2),
    );
    canvas.drawRRect(sheet, Paint()..color = HallPalette.cream);
    canvas.drawRRect(
      sheet,
      Paint()
        ..color = HallPalette.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final fold = Paint()
      ..color = HallPalette.brass
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.1),
      Offset(size.width * 0.5, size.height * 0.9),
      fold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Text(text, style: HallType.of(context).kicker()),
    );
  }
}

class ScriptLink extends StatelessWidget {
  const ScriptLink(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
          minimumSize: const Size(44, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(text, style: type.italic(22, color: type.wine)),
      ),
    );
  }
}

class CenterAction extends StatelessWidget {
  const CenterAction(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: type.ink,
          foregroundColor: type.paper,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        onPressed: onTap,
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class MarkDot extends StatelessWidget {
  const MarkDot({super.key, required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.4),
        color: selected ? color : Colors.transparent,
      ),
    );
  }
}

class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            MarkDot(selected: selected, color: type.wine),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: type.body(17))),
            if (trailing != null)
              Text(
                trailing!,
                style: type.body(12, color: type.muted, weight: FontWeight.w700),
              ),
          ],
        ),
      ),
    );
  }
}

String pieceCaption(ScorePiece piece, PracticeBook? book) {
  final bits = <String>[
    if (piece.composer.trim().isNotEmpty) piece.composer.trim(),
    if (piece.movement.trim().isNotEmpty) piece.movement.trim(),
    if (book != null) book.title,
  ];
  return bits.join(' · ');
}

class PieceTile extends StatelessWidget {
  const PieceTile({
    super.key,
    required this.piece,
    required this.caption,
    required this.onTap,
    this.leading,
  });

  final ScorePiece piece;
  final String caption;
  final VoidCallback onTap;
  final String? leading;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: type.card,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: type.wine, width: 3),
                bottom: BorderSide(color: type.line),
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  SizedBox(
                    width: 28,
                    child: Text(leading!, style: type.display(22, color: type.wine)),
                  ),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(piece.title, style: type.display(24)),
                      if (caption.isNotEmpty)
                        Text(caption, style: type.body(13, color: type.muted)),
                    ],
                  ),
                ),
                Text(
                  piece.mark.label,
                  style: type.body(11, color: type.wine, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyStand extends StatelessWidget {
  const EmptyStand({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HallClef(height: 84),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: type.italic(32)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: type.body(16, color: type.muted),
          ),
        ],
      ),
    );
  }
}

class HallField extends StatelessWidget {
  const HallField({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: type.display(28),
      cursorColor: type.wine,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: type.italic(26, color: type.muted),
        border: UnderlineInputBorder(borderSide: BorderSide(color: type.line)),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: type.line)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: type.wine, width: 1.4)),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    );
  }
}

Future<bool> confirmHall(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
}) async {
  final type = HallType.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: type.card,
        title: Text(title, style: type.display(28)),
        content: Text(message, style: type.body(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep it', style: type.body(16, color: type.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm, style: type.body(16, color: type.wine, weight: FontWeight.w800)),
          ),
        ],
      );
    },
  );
  return answer ?? false;
}
