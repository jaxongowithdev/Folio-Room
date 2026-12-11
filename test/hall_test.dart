import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_screen/user_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('welcome opens the jobs, the quires, and the room', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Folio Room'), findsOneWidget);
    expect(find.text('Open a job'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);

    await tester.tap(find.text('Open a job'));
    await tester.pumpAndSettle();

    expect(find.text('ON THE BENCH'), findsOneWidget);
    expect(find.text('THE JOBS'), findsOneWidget);
    expect(find.text('No jobs on the shelf yet.'), findsOneWidget);
    expect(find.text('log a signature >'), findsOneWidget);
    expect(find.text('AT THE FRAME'), findsOneWidget);
    expect(find.textContaining('Sewn'), findsWidgets);

    await tester.tap(find.text('QUIRES'));
    await tester.pumpAndSettle();
    expect(find.text('No jobs yet'), findsOneWidget);
    expect(
      find.text('Start a case binding, a coptic binding, or a pamphlet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing waiting'), findsOneWidget);

    await tester.tap(find.text('SEW'));
    await tester.pumpAndSettle();
    expect(find.text('The frame is clear'), findsOneWidget);

    await tester.tap(find.text('ROOM'));
    await tester.pumpAndSettle();
    expect(find.text('Bone paper'), findsOneWidget);
    expect(find.text('Night ink'), findsOneWidget);
    expect(find.text('Match the phone'), findsOneWidget);
    expect(find.text('Export jobs'), findsOneWidget);
    expect(find.text('Restore jobs'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No account. No tracking. Local only.'),
      120,
    );
    expect(find.text('Version 1.0.0  ·  Offline bindery log'), findsOneWidget);
    expect(find.text('No account. No tracking. Local only.'), findsOneWidget);
  });

  testWidgets('a job can hold a signature on the bench', (tester) async {
    tester.view.physicalSize = const Size(430, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ new job'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Octavo');
    await tester.tap(find.text('save this job >'));
    await tester.pumpAndSettle();

    expect(find.text('Octavo'), findsWidgets);

    await tester.tap(find.text('log a signature >'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Octavo 3');
    await tester.tap(find.text('save this signature >'));
    await tester.pumpAndSettle();

    expect(find.text('Octavo 3'), findsOneWidget);
    expect(find.text('No jobs on the shelf yet.'), findsNothing);
  });
}
