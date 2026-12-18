import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niusic/main.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  testWidgets('Niusic shows home and navigation', (tester) async {
    await tester.pumpWidget(NiusicApp(state: AppState()));
    await tester.pump();
    expect(find.text('Niusic'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Niusic uses bottom bar on narrow screens', (tester) async {
    tester.view.physicalSize = Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(NiusicApp(state: AppState()));
    await tester.pump();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('back returns to home before leaving', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState();
    await tester.pumpWidget(NiusicApp(state: state));
    await tester.pump();
    PopScope popScope() =>
        tester.widget<PopScope>(find.byKey(const ValueKey<String>('root-pop')));
    expect(popScope().canPop, isTrue);
    await tester.tap(find.text('Library'));
    await tester.pump();
    expect(popScope().canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(popScope().canPop, isTrue);
  });

  testWidgets('Niusic uses rail on wide screens', (tester) async {
    tester.view.physicalSize = Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(NiusicApp(state: AppState()));
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
  });
}
