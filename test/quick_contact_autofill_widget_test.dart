import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usra_r3/data/database.dart';
import 'package:usra_r3/main.dart';

void main() {
  testWidgets('shows a realtime completion and accepts it with Tab', (
    tester,
  ) async {
    final started = DateTime.now().toUtc();
    SharedPreferences.setMockInitialValues({
      'network.startedAt': started.toIso8601String(),
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    final database = UsraDatabase.test(NativeDatabase.memory());
    addTearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await tester.runAsync(database.close);
    });
    await database.saveLog(
      callsign: 'PY3AA',
      operatorName: 'Maria',
      location: 'GG30CH',
      operatorGrid: 'GG30DH',
      powerWatts: 25,
      stationType: 'F',
      energy: 'AC',
      traffic: 'S',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          profile: const OperatorProfile(grid: 'GG30DH'),
          database: database,
          onOpenSettings: () {},
          quickInsertMode: true,
          mergePrecision: true,
          lastOnly: false,
          mapMaxAgeHours: 3,
          keyboardOptimized: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final input = find.byKey(const Key('quick-contact-input'));
    final quickField = tester.widget<TextField>(input);
    expect(quickField.autocorrect, isFalse);
    expect(quickField.enableSuggestions, isFalse);
    final controller = tester.widget<TextField>(input).controller!;
    final originalLogs = tester.widget(
      find.byType(StreamBuilder<List<LogEntry>>).first,
    );
    await tester.enterText(input, 'PY3AA ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('MARIA GG30CH 25W FIXA AC ST'), findsOneWidget);
    expect(
      identical(
        tester.widget(find.byType(StreamBuilder<List<LogEntry>>).first),
        originalLogs,
      ),
      isTrue,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(controller.text, 'PY3AA MARIA GG30CH 25W FIXA AC ST');
    expect(
      identical(
        tester.widget(find.byType(StreamBuilder<List<LogEntry>>).first),
        originalLogs,
      ),
      isTrue,
    );
    expect(find.text('MARIA GG30CH 25W FIXA AC ST'), findsNothing);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PY3SMU · RX 439.775 MHz').last);
    await tester.pumpAndSettle();
    await tester.enterText(input, 'PY3AA ');
    await tester.pumpAndSettle();
    expect(find.text('MARIA GG30CH 25W FIXA AC ST'), findsNothing);
    await tester.enterText(input, 'PY3AA MARIA GG30CH 5W FIXA AC ST');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();
    final saved = (await database.allLogs()).last;
    expect(saved.frequency, 'repeater');
    expect(saved.frequencyMhz, 439.775);
    expect(saved.repeaterCallsign, 'PY3SMU');
    expect(saved.repeaterTxMhz, 434.775);
    expect(saved.repeaterGrid, 'GG30CH35GK');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('keeps a manually entered power out of the completion', (
    tester,
  ) async {
    final started = DateTime.now().toUtc();
    SharedPreferences.setMockInitialValues({
      'network.startedAt': started.toIso8601String(),
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    final database = UsraDatabase.test(NativeDatabase.memory());
    addTearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await tester.runAsync(database.close);
    });
    await database.saveLog(
      callsign: 'PY3AA',
      operatorName: 'Maria',
      location: 'GG30CH',
      operatorGrid: 'GG30DH',
      powerWatts: 25,
      stationType: 'F',
      energy: 'AC',
      traffic: 'S',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          profile: const OperatorProfile(grid: 'GG30DH'),
          database: database,
          onOpenSettings: () {},
          quickInsertMode: true,
          mergePrecision: true,
          lastOnly: false,
          mapMaxAgeHours: 3,
          keyboardOptimized: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final input = find.byKey(const Key('quick-contact-input'));
    final controller = tester.widget<TextField>(input).controller!;
    await tester.enterText(input, 'PY3AA 6W ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('MARIA GG30CH FIXA AC ST'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(controller.text, 'PY3AA 6W MARIA GG30CH FIXA AC ST');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('keeps focus after typing in sidebar layout', (tester) async {
    final started = DateTime.now().toUtc();
    SharedPreferences.setMockInitialValues({
      'network.startedAt': started.toIso8601String(),
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    final database = UsraDatabase.test(NativeDatabase.memory());
    addTearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await tester.runAsync(database.close);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          profile: const OperatorProfile(grid: 'GG30DH'),
          database: database,
          onOpenSettings: () {},
          quickInsertMode: true,
          homeLayout: HomeLayout.sidebar,
          mergePrecision: true,
          lastOnly: false,
          mapMaxAgeHours: 3,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final input = find.byKey(const Key('quick-contact-input'));
    await tester.tap(input);
    await tester.enterText(input, 'P');
    await tester.pump();
    expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });
}
