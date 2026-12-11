import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';

class BooksView extends ConsumerWidget {
  const BooksView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final filter = ref.watch(bookFilterProvider);
    final type = HallType.of(context);
    final books = (data?.books ?? const <PracticeBook>[])
        .where((book) => filter == null || book.kind == filter)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 8, 0),
          child: Row(
            children: [
              Expanded(child: Text('Quires', style: type.display(36))),
              PopupMenuButton<BookKind?>(
                icon: Icon(Icons.more_horiz, color: type.ink),
                color: type.paper,
                onSelected: (kind) => ref.read(bookFilterProvider.notifier).state = kind,
                itemBuilder: (context) => [
                  _filterItem(context, null, 'All jobs', filter),
                  for (final kind in BookKind.values)
                    _filterItem(context, kind, kind.label, filter),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: books.isEmpty
              ? EmptyStand(
                  title: data == null || data.books.isEmpty
                      ? 'No jobs yet'
                      : 'Nothing in this binding',
                  message: data == null || data.books.isEmpty
                      ? 'Start a case binding, a coptic binding, or a pamphlet.'
                      : 'The other bindings may still be on the shelf.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  children: [
                    for (final book in books)
                      _StagedBook(
                        book: book,
                        count: data!.piecesIn(book.id).length,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => BookDetail(bookId: book.id)),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  PopupMenuItem<BookKind?> _filterItem(
    BuildContext context,
    BookKind? kind,
    String label,
    BookKind? selected,
  ) {
    final type = HallType.of(context);
    final on = kind == selected;
    return PopupMenuItem(
      value: kind,
      child: Text(label, style: type.body(16, color: on ? type.wine : type.ink)),
    );
  }
}

class _StagedBook extends StatelessWidget {
  const _StagedBook({required this.book, required this.count, required this.onTap});

  final PracticeBook book;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final pieces = count == 1 ? '1 signature in the job' : '$count signatures in the job';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: type.display(26)),
            const SizedBox(height: 2),
            Text(book.kind.label, style: type.body(15, color: type.wine)),
            Text(pieces, style: type.body(14, color: type.muted)),
          ],
        ),
      ),
    );
  }
}

class BooksFab extends StatelessWidget {
  const BooksFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: HallPalette.ink,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: const CircleBorder(),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BookEditor()));
      },
      child: const Icon(Icons.add, size: 30),
    );
  }
}
