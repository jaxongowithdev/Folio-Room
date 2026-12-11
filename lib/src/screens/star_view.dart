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
          child: Text('On watch', style: type.display(32)),
        ),
        Expanded(
          child: starred.isEmpty
              ? const EmptyStand(
                  title: 'Nothing on watch',
                  message: 'Flag a hive that needs a closer look before the next walk.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  children: [
                    Text('Look again before the lid comes off.', style: type.body(16)),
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
