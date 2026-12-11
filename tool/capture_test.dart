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

  testWidgets('capture linden yard frames', (tester) async {
    await tester.runAsync(() async {
      final fontDir = '/Users/user/flutter/bin/cache/artifacts/material_fonts';
      final loader = FontLoader('Roboto');
      for (final name in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']) {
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

    final frames = Directory('/tmp/linden_frames');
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
        final file = File('${frames.path}/frame_${n.toString().padLeft(3, '0')}.png');
        await file.writeAsBytes(bytes);
        if (shot != null) {
          await File('${shots.path}/$shot').writeAsBytes(bytes);
        }
        n++;
      });
    }

    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 3 ? '01-welcome.png' : null);
    }

    await tester.tap(find.text('Start the walk'));
    await tester.pumpAndSettle();

    final notes = ProviderScope.containerOf(
      tester.element(find.byType(UserScreen)),
    ).read(hallProvider.notifier);
    notes.addBook(const PracticeBook(
      id: '1',
      title: 'Orchard',
      kind: BookKind.studio,
      note: 'South fence',
    ));
    notes.addBook(const PracticeBook(
      id: '2',
      title: 'Meadow',
      kind: BookKind.recital,
      note: 'Clover',
    ));
    notes.addPiece(const ScorePiece(
      id: 'a',
      bookId: '1',
      title: 'Orchard 4',
      composer: 'Carniolan',
      movement: '10 frames',
      onProgramme: true,
      starred: true,
      inCue: true,
      mark: PartMark.torn,
    ));
    notes.addPiece(const ScorePiece(
      id: 'b',
      bookId: '2',
      title: 'Meadow 2',
      composer: 'Italian',
      movement: '8 frames',
      onProgramme: true,
      inCue: true,
      mark: PartMark.restock,
    ));
    notes.addPiece(const ScorePiece(
      id: 'c',
      bookId: '1',
      title: 'Orchard 1',
      composer: 'Carniolan',
      movement: '10 frames',
      starred: true,
    ));
    await tester.pumpAndSettle();

    for (var i = 0; i < 8; i++) {
      await frame(shot: i == 4 ? '02-yard.png' : null);
    }
    await tester.tap(find.text('BOXES'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 2 ? '03-yards.png' : null);
    }
    await tester.tap(find.text('WALK'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame(shot: i == 2 ? '04-walk.png' : null);
    }
    await tester.tap(find.text('WATCH'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await frame();
    }
  });
}
