import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'piece_page.dart';

class CueView extends ConsumerWidget {
  const CueView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final cue = data?.cuePieces ?? const <ScorePiece>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
          child: Text('Sewing order', style: type.display(36)),
        ),
        Expanded(
          child: cue.isEmpty
              ? const EmptyStand(
                  title: 'The frame is clear',
                  message: 'Put a signature on the frame so the sewing stays in order.',
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(22, 12, 8, 24),
                  itemCount: cue.length,
                  onReorderItem: (oldIndex, newIndex) {
                    ref.read(hallProvider.notifier).reorderCue(oldIndex, newIndex);
                  },
                  proxyDecorator: (child, index, animation) {
                    return Material(color: type.paper, child: child);
                  },
                  header: Padding(
                    padding: const EdgeInsets.only(bottom: 8, right: 14),
                    child: Text('Drag a signature to change the sewing order.', style: type.body(16)),
                  ),
                  itemBuilder: (context, index) {
                    final piece = cue[index];
                    return PieceTile(
                      key: ValueKey(piece.id),
                      piece: piece,
                      leading: '${index + 1}',
                      caption: pieceCaption(piece, data?.bookById(piece.bookId)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
