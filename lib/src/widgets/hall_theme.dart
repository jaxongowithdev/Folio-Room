import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/hall_data.dart';

class HallPalette {
  static const straw = Color(0xFFF3EBD6);
  static const ink = Color(0xFF1C2618);
  static const muted = Color(0xFF5C6754);
  static const line = Color(0xFFD5C9A8);
  static const honey = Color(0xFFC47A24);
  static const leaf = Color(0xFF2F6B45);
  static const cream = Color(0xFFFFF8EA);
  static const mist = Color(0xFF8A927C);

  static const night = Color(0xFF121610);
  static const nightInk = Color(0xFFF3EBD6);
  static const nightMuted = Color(0xFFC9C2A4);
  static const nightLine = Color(0xFF2C3628);
  static const nightHoney = Color(0xFFE0A45A);

  static const ivory = straw;
  static const wine = honey;
  static const gold = leaf;
  static const stage = night;
  static const blush = Color(0xFFE7D7B0);
  static const key = straw;
}

class HallType {
  const HallType(this.dark);

  final bool dark;

  static HallType of(BuildContext context) {
    return HallType(Theme.of(context).brightness == Brightness.dark);
  }

  Color get paper => dark ? HallPalette.night : HallPalette.straw;
  Color get ink => dark ? HallPalette.nightInk : HallPalette.ink;
  Color get muted => dark ? HallPalette.nightMuted : HallPalette.muted;
  Color get line => dark ? HallPalette.nightLine : HallPalette.line;
  Color get wine => dark ? HallPalette.nightHoney : HallPalette.honey;
  Color get card => dark ? const Color(0xFF1C2418) : HallPalette.cream;

  TextStyle display(double size, {Color? color, FontWeight weight = FontWeight.w700}) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: -0.3,
      color: color ?? ink,
      height: 1.05,
    );
  }

  TextStyle italic(double size, {Color? color, FontWeight weight = FontWeight.w600}) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? ink,
      height: 1.25,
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
      letterSpacing: 1.3,
      color: HallPalette.leaf,
      height: 1.2,
    );
  }

  TextStyle action() {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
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
      ..color = type.line.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const radius = 16.0;
    const dx = radius * 1.8;
    const dy = radius * 1.55;
    for (var row = 0; row < size.height / dy + 2; row++) {
      for (var col = 0; col < size.width / dx + 2; col++) {
        final ox = col * dx + (row.isOdd ? dx / 2 : 8);
        final oy = row * dy + 10;
        final path = Path();
        for (var i = 0; i < 6; i++) {
          final angle = (math.pi / 3) * i - math.pi / 6;
          final x = ox + radius * math.cos(angle);
          final y = oy + radius * math.sin(angle);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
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
    required this.index,
    required this.onSelect,
    required this.onSearch,
    required this.onBench,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onSearch;
  final VoidCallback onBench;

  static const labels = ['YARD', 'BOXES', 'WATCH', 'WALK'];

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, top + 6, 6, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Linden Yard', style: type.display(28))),
              IconButton(
                tooltip: 'Search',
                onPressed: onSearch,
                icon: Icon(Icons.search, color: type.ink),
              ),
              TextButton(
                onPressed: onBench,
                child: Text(
                  'BENCH',
                  style: type.body(13, color: type.wine, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Material(
                      color: i == index ? type.wine : type.card,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => onSelect(i),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: i == index ? type.wine : type.line),
                          ),
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: i == index
                                  ? (type.dark ? HallPalette.night : HallPalette.ink)
                                  : type.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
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
      size: Size(height, height),
      painter: const _HivePainter(),
    );
  }
}

class _HivePainter extends CustomPainter {
  const _HivePainter();

  Path _hex(Size size, double inset) {
    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (math.min(size.width, size.height) / 2) - inset;
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final x = cx + radius * math.cos(angle);
      final y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = HallPalette.cream;
    final stroke = Paint()
      ..color = HallPalette.honey
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_hex(size, size.width * 0.04), fill);
    canvas.drawPath(_hex(size, size.width * 0.04), stroke);
    canvas.drawPath(_hex(size, size.width * 0.22), stroke..strokeWidth = size.width * 0.03);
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
        child: Text(text, style: type.body(18, color: HallPalette.leaf, weight: FontWeight.w700)),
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
          backgroundColor: type.wine,
          foregroundColor: type.dark ? HallPalette.night : HallPalette.ink,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color, width: 1.6),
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
      borderRadius: BorderRadius.circular(12),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: type.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: type.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: type.wine.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(leading!, style: type.body(13, color: type.wine, weight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 10),
                ] else
                  Container(
                    width: 4,
                    height: 36,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: piece.starred ? HallPalette.leaf : type.wine,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(piece.title, style: type.display(18)),
                      if (caption.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(caption, style: type.body(13, color: type.muted)),
                        ),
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
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: type.display(28)),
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
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: type.line),
    );
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: type.body(17),
      cursorColor: type.wine,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: type.card,
        hintStyle: type.body(16, color: type.muted),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: type.wine, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        title: Text(title, style: type.display(24)),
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
