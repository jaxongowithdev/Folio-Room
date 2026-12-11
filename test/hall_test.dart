import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_screen/user_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('welcome opens the yard, the boxes, and the bench', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Linden Yard'), findsOneWidget);
    expect(find.text('Start the walk'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);

    await tester.tap(find.text('Start the walk'));
    await tester.pumpAndSettle();

    expect(find.text('This week’s walk'), findsOneWidget);
    expect(find.text('YARDS'), findsOneWidget);
    expect(find.text('No yards on the bench yet.'), findsOneWidget);
    expect(find.text('log a hive >'), findsOneWidget);
    expect(find.text('UNDER THE LID'), findsOneWidget);
    expect(find.textContaining('Queenright'), findsWidgets);

    await tester.tap(find.text('BOXES'));
    await tester.pumpAndSettle();
    expect(find.text('No yards yet'), findsOneWidget);
    expect(
      find.text('Start a Langstroth yard, a top-bar yard, or a Warre yard.'),
      findsOneWidget,
    );

    await tester.tap(find.text('WATCH'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing on watch'), findsOneWidget);

    await tester.tap(find.text('WALK'));
    await tester.pumpAndSettle();
    expect(find.text('The walk is clear'), findsOneWidget);

    await tester.tap(find.text('BENCH'));
    await tester.pumpAndSettle();
    expect(find.text('Straw paper'), findsOneWidget);
    expect(find.text('Dusk'), findsOneWidget);
    expect(find.text('Match the phone'), findsOneWidget);
    expect(find.text('Export yard'), findsOneWidget);
    expect(find.text('Restore yard'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No account. No tracking. Local only.'),
      120,
    );
    expect(find.text('Version 1.0.0  ·  Offline apiary log'), findsOneWidget);
    expect(find.text('No account. No tracking. Local only.'), findsOneWidget);
  });

  testWidgets('a yard can hold a hive on the walk', (tester) async {
    tester.view.physicalSize = const Size(430, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: UserScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ new yard'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Orchard');
    await tester.tap(find.text('save this yard >'));
    await tester.pumpAndSettle();

    expect(find.text('Orchard'), findsWidgets);

    await tester.tap(find.text('log a hive >'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Orchard 4');
    await tester.tap(find.text('save this hive >'));
    await tester.pumpAndSettle();

    expect(find.text('Orchard 4'), findsOneWidget);
    expect(find.text('No yards on the bench yet.'), findsNothing);
  });
}
