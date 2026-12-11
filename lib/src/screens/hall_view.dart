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
    final queenright = data.pieces.where((piece) => piece.mark == PartMark.torn).length;
    final underLid = data.tempo;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Row(
          children: [
            _StatCard(value: '${data.pieces.length}', label: 'Hives'),
            const SizedBox(width: 8),
            _StatCard(value: '$queenright', label: 'Queenright'),
            const SizedBox(width: 8),
            _StatCard(value: '${data.cuePieces.length}', label: 'On the walk'),
          ],
        ),
        const SizedBox(height: 18),
        Text('This week’s walk', style: type.display(26)),
        const SizedBox(height: 8),
        if (programme.isEmpty)
          Text(
            data.books.isEmpty
                ? 'The bench is clear. Add a yard before the next walk.'
                : 'Nothing is queued for this walk.',
            style: type.body(16),
          )
        else
          for (final piece in programme)
            PieceTile(
              piece: piece,
              caption: pieceCaption(piece, data.bookById(piece.bookId)),
              onTap: () => _openPiece(context, piece),
            ),
        const SectionLabel('YARDS'),
        if (data.books.isEmpty)
          Text('No yards on the bench yet.', style: type.body(16))
        else
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: data.books.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final book = data.books[index];
                return _YardCard(
                  book: book,
                  count: data.piecesIn(book.id).length,
                  onTap: () => _openBook(context, book.id),
                );
              },
            ),
          ),
        ScriptLink('+ new yard', onTap: () => _newBook(context)),
        CenterAction('log a hive >', onTap: () => _filePiece(context)),
        const SectionLabel('UNDER THE LID'),
        if (underLid.isEmpty)
          Text(
            'Mark a hive Queenright when you see the queen, or Supered when the box needs room.',
            style: type.body(16),
          )
        else
          for (final piece in underLid)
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: type.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: type.line),
        ),
        child: Column(
          children: [
            Text(value, style: type.display(26)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: type.body(11, color: type.muted, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _YardCard extends StatelessWidget {
  const _YardCard({required this.book, required this.count, required this.onTap});

  final PracticeBook book;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final hives = count == 1 ? '1 hive' : '$count hives';
    return Material(
      color: type.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 168,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: type.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.kind.label.toUpperCase(), style: type.kicker()),
              const Spacer(),
              Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: type.display(18)),
              Text(hives, style: type.body(13, color: type.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
