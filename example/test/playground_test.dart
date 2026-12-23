import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_reflow/responsive_reflow.dart';
import 'package:responsive_reflow_example/playground.dart';
import 'package:responsive_reflow_example/shared/pages.dart';

void main() {
  testWidgets('presets change the layout but keep the selected destination',
      (tester) async {
    await tester.pumpWidget(const ReflowPlayground());
    expect(find.text('Reflow Demo'), findsOneWidget);
    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();
    expect(find.text('Select a conversation'), findsOneWidget);

    await tester.tap(find.text('Tablet'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Select a conversation'), findsNothing);

    await tester.tap(find.text('Phone'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Conversation 1'), findsOneWidget);

    await tester.tap(find.text('Foldable'));
    await tester.pumpAndSettle();
    final shell = tester.element(find.byType(ReflowAdaptiveScaffold));
    final hinge = ReflowDisplayFeatures.verticalFold(shell)!.bounds;
    final list = tester.getSize(find.byType(InboxListPane));
    final detail = tester.getSize(find.byType(MessageDetailPane));
    expect(ReflowScaffoldMetrics.sidebarWidth + list.width, hinge.left);
    expect(MediaQuery.sizeOf(shell).width - detail.width, hinge.right);
    expect(find.text('Select a conversation'), findsOneWidget);
  });

  testWidgets('custom width drives both window and layout on a small screen',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ReflowPlayground());
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final width in [320, 599, 600, 839, 840, 1600]) {
      tester.widget<Slider>(find.byType(Slider)).onChanged!(width.toDouble());
      await tester.pumpAndSettle();
      final shell = find.byType(ReflowAdaptiveScaffold);
      expect(tester.getSize(shell).width, width);
      expect(MediaQuery.sizeOf(tester.element(shell)).width, width);
      expect(tester.takeException(), isNull);
    }
  });
}
