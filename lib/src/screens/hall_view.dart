import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';
import 'piece_page.dart';

class HallView extends ConsumerWidget {
  const HallView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    if (data == null) return const SizedBox.expand();

    final programme = data.programme;
    final featured = programme.isEmpty ? null : programme.first;
    final atFrame = data.tempo;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
      children: [
        Text('ON THE BENCH', style: type.kicker()),
        const SizedBox(height: 8),
        if (featured == null)
          Text(
            data.books.isEmpty
                ? 'The bench is clear. Add a job before the next sewing.'
                : 'Nothing is on the bench this week.',
            style: type.italic(26),
          )
        else ...[
          Text(featured.title, style: type.display(44)),
          const SizedBox(height: 4),
          Text(
            pieceCaption(featured, data.bookById(featured.bookId)),
            style: type.italic(20, color: type.muted),
          ),
          if (programme.length > 1) ...[
            const SizedBox(height: 14),
            for (final piece in programme.skip(1))
              PieceTile(
                piece: piece,
                caption: pieceCaption(piece, data.bookById(piece.bookId)),
                onTap: () => _openPiece(context, piece),
              ),
          ],
        ],
        const SectionLabel('THE JOBS'),
        if (data.books.isEmpty)
          Text('No jobs on the shelf yet.', style: type.body(16))
        else
          for (final book in data.books)
            _JobLine(
              book: book,
              count: data.piecesIn(book.id).length,
              onTap: () => _openBook(context, book.id),
            ),
        ScriptLink('+ new job', onTap: () => _newBook(context)),
        CenterAction('log a signature >', onTap: () => _filePiece(context)),
        const SectionLabel('AT THE FRAME'),
        if (atFrame.isEmpty)
          Text(
            'Mark a signature Sewn when the thread is through, or Cased when the boards are on.',
            style: type.body(16),
          )
        else
          for (final piece in atFrame)
            PieceTile(
              piece: piece,
              caption: piece.note.isEmpty ? piece.mark.label : piece.note,
              onTap: () => _openPiece(context, piece),
            ),
      ],
    );
  }

  void _newBook(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const BookEditor()));
  }

  void _filePiece(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PieceEditor()));
  }

  void _openBook(BuildContext context, String id) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetail(bookId: id)));
  }

  void _openPiece(BuildContext context, ScorePiece piece) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)));
  }
}

class _JobLine extends StatelessWidget {
  const _JobLine({required this.book, required this.count, required this.onTap});

  final PracticeBook book;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final signatures = count == 1 ? '1 signature' : '$count signatures';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(book.title, style: type.display(28))),
            Text(
              '${book.kind.label} · $signatures',
              style: type.body(12, color: type.muted, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
