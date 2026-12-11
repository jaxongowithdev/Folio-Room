import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_screen/src/models/hall_data.dart';
import 'package:user_screen/src/state/hall_controller.dart';
import 'package:user_screen/user_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture folio room frames', (tester) async {
    await tester.runAsync(() async {
      final fontDir = '/Users/user/Desktop/cloned_app/assets/fonts';
      final loader = FontLoader('CormorantGaramond');
      const faces = [
        'CormorantGaramond-Regular.ttf',
        'CormorantGaramond-Medium.ttf',
        'CormorantGaramond-MediumItalic.ttf',
        'CormorantGaramond-SemiBold.ttf',
        'CormorantGaramond-Italic.ttf',
      ];
      for (final name in faces) {
        final bytes = File('$fontDir/$name').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
      }
      await loader.load();
      final iconFont = File(
        '/Users/user/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      );
      final icons = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(iconFont.readAsBytesSync().buffer)));
      await icons.load();
    });

    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const RepaintBoundary(
        child: ProviderScope(child: UserScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final frames = Directory('/tmp/folio_frames');
    if (frames.existsSync()) frames.deleteSync(recursive: true);
    frames.createSync(recursive: true);
    final shots = Directory('/Users/user/Desktop/cloned_app/srcs');
    shots.createSync(recursive: true);
    var n = 0;

    Future<void> frame({String? shot}) async {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final bytes = data!.buffer.asUint8List();
        await File('${frames.path}/frame_${n.toString().padLeft(3, '0')}.png').writeAsBytes(bytes);
        if (shot != null) {
          await File('${shots.path}/$shot').writeAsBytes(bytes);
        }
        n++;
      });
    }

    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 3 ? '01-welcome.png' : null);
    }

    await tester.tap(find.text('Open a job'));
    await tester.pumpAndSettle();

    final notes = ProviderScope.containerOf(
      tester.element(find.byType(UserScreen)),
    ).read(hallProvider.notifier);
    notes.addBook(const PracticeBook(
      id: '1',
      title: 'Octavo',
      kind: BookKind.studio,
      note: 'Navy cloth',
    ));
    notes.addBook(const PracticeBook(
      id: '2',
      title: 'Pamphlet',
      kind: BookKind.fakebook,
      note: 'Three holes',
    ));
    notes.addPiece(const ScorePiece(
      id: 'a',
      bookId: '1',
      title: 'Octavo 3',
      composer: 'Mohawk',
      movement: '16 pages',
      onProgramme: true,
      starred: true,
      inCue: true,
      mark: PartMark.torn,
    ));
    notes.addPiece(const ScorePiece(
      id: 'b',
      bookId: '2',
      title: 'Garden notes',
      composer: 'Text wove',
      movement: '12 pages',
      onProgramme: true,
      inCue: true,
      mark: PartMark.restock,
    ));
    notes.addPiece(const ScorePiece(
      id: 'c',
      bookId: '1',
      title: 'Octavo 1',
      composer: 'Mohawk',
      movement: '16 pages',
      starred: true,
    ));
    await tester.pumpAndSettle();

    for (var i = 0; i < 8; i++) {
      await frame(shot: i == 4 ? '02-jobs.png' : null);
    }
    await tester.tap(find.text('QUIRES'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 2 ? '03-quires.png' : null);
    }
    await tester.tap(find.text('SEW'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 2 ? '04-sew.png' : null);
    }
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame();
    }
  });
}
