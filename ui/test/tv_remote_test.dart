// A TV remote has only arrows, select (centre) and back: the main path must work with them alone, and the focus must
// be visible from a distance.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waaiya_ui/waaiya_ui.dart';

/// The nearest keyed widget above the focused node ('' if none).
String focusedKey() {
  final ctx = FocusManager.instance.primaryFocus?.context;
  String key = '';
  ctx?.visitAncestorElements((e) {
    final k = e.widget.key;
    if (k is ValueKey<String>) {
      key = k.value;
      return false;
    }
    return true;
  });
  return key;
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Arrow down until the focus is on [key] (at most [max] presses).
Future<bool> downTo(WidgetTester tester, String key, {int max = 12}) async {
  for (var i = 0; i < max; i++) {
    if (focusedKey() == key) return true;
    await press(tester, LogicalKeyboardKey.arrowDown);
  }
  return focusedKey() == key;
}

void main() {
  testWidgets('remote only: choose "a man", start filtering, open Settings', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // English: left to right, so "right" goes towards Settings (in Arabic it is "left")
    final backend = MemoryBackend(initial: const AppState(language: 'en', capabilities: Capabilities.android));
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();

    expect(await downTo(tester, 'choose_man'), isTrue, reason: 'arrows reach "a man"');
    // every button style draws a thick ring when focused from keys
    final theme = Theme.of(tester.element(find.byKey(const Key('choose_man'))));
    for (final style in [theme.filledButtonTheme.style, theme.outlinedButtonTheme.style, theme.textButtonTheme.style]) {
      expect(style!.side!.resolve({WidgetState.focused})?.width, 3, reason: 'focus ring on buttons');
    }
    await press(tester, LogicalKeyboardKey.select);
    expect(backend.state.settings.gender, 'man');

    expect(await downTo(tester, 'power'), isTrue, reason: 'arrows reach the power button');
    expect(find.byKey(const Key('power_focus_ring')), findsOneWidget, reason: 'the focus ring shows');
    await press(tester, LogicalKeyboardKey.select);
    expect(backend.state.filter.running, isTrue);

    // down to the bar (the tab straight below), then sideways to Settings
    for (var i = 0; i < 40 && !focusedKey().startsWith('nav_'); i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(focusedKey(), startsWith('nav_'), reason: 'arrows reach the bottom bar');
    for (var i = 0; i < 6 && focusedKey() != 'nav_settings'; i++) {
      await press(tester, LogicalKeyboardKey.arrowRight);
    }
    expect(focusedKey(), 'nav_settings');
    await press(tester, LogicalKeyboardKey.select);
    expect(find.text('App updates').evaluate().isNotEmpty || find.text('Settings').evaluate().isNotEmpty, isTrue);
  });

  testWidgets('a touch does not show the focus ring', (tester) async {
    final backend = MemoryBackend(
        initial: const AppState(settings: WaaiyaSettings(gender: 'man'), capabilities: Capabilities.android));
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('power')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('power_focus_ring')), findsNothing);
    final theme = Theme.of(tester.element(find.byKey(const Key('power'))));
    expect(theme.filledButtonTheme.style!.side!.resolve({WidgetState.focused}), isNull, reason: 'no ring after a touch');
  });

  testWidgets('on a TV the focus starts on the first answer, then on the power button: OK alone works', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    final tv = Capabilities.fromMap({...Capabilities.android.toMap(), 'tv': true});
    final backend = MemoryBackend(initial: AppState(language: 'en', capabilities: tv));
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.highlightMode, FocusHighlightMode.traditional);
    expect(focusedKey(), 'choose_man');
    await press(tester, LogicalKeyboardKey.select);
    expect(backend.state.settings.gender, 'man');
    expect(focusedKey(), 'power');
    expect(find.byKey(const Key('power_focus_ring')), findsOneWidget);
    await press(tester, LogicalKeyboardKey.select);
    expect(backend.state.filter.running, isTrue);
  });
}
