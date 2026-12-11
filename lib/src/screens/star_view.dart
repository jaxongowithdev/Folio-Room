import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'piece_page.dart';

class StarView extends ConsumerWidget {
  const StarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final starred = data?.starred ?? const <ScorePiece>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
          child: Text('Finish next', style: type.display(36)),
        ),
        Expanded(
          child: starred.isEmpty
              ? const EmptyStand(
                  title: 'Nothing waiting',
                  message: 'Mark a signature to finish before the boards go on.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  children: [
                    Text('These signatures are still open on the bench.', style: type.body(16)),
                    const SizedBox(height: 10),
                    for (final piece in starred)
                      PieceTile(
                        piece: piece,
                        caption: pieceCaption(piece, data?.bookById(piece.bookId)),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
