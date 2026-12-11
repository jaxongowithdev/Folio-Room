import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'books_view.dart';
import 'cue_view.dart';
import 'foyer_view.dart';
import 'hall_view.dart';
import 'search_view.dart';
import 'star_view.dart';

class HallShell extends ConsumerWidget {
  const HallShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(hallTabProvider);
    return StaffScaffold(
      floating: index == 1 ? const BooksFab() : null,
      bottom: FolioBar(
        index: index,
        onSelect: (next) => ref.read(hallTabProvider.notifier).state = next,
      ),
      body: Column(
        children: [
          BenchHeader(
            onSearch: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchView()),
              );
            },
            onRoom: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FoyerView()),
              );
            },
          ),
          Expanded(
            child: IndexedStack(
              index: index,
              children: const [
                HallView(),
                BooksView(),
                StarView(),
                CueView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
