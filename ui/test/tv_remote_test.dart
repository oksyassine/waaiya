// A TV remote has only arrows, select (centre) and back: every step of the main path must work with them alone.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waaiya_ui/waaiya_ui.dart';

/// What has the keyboard focus now (its debug label, or the nearest keyed widget above it).
String focused() {
  final f = FocusManager.instance.primaryFocus;
  if (f == null) return 'none';
  final ctx = f.context;
  String? key;
  ctx?.visitAncestorElements((e) {
    final k = e.widget.key;
    if (k is ValueKey<String>) {
      key = k.value;
      return false;
    }
    return true;
  });
  return '${f.debugLabel ?? f.runtimeType} key=$key';
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('probe: what the arrows reach', (tester) async {
    final backend = MemoryBackend(initial: const AppState(capabilities: Capabilities.android));
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    debugPrint('start: ${focused()}');
    for (var i = 0; i < 4; i++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
      debugPrint('down $i: ${focused()}');
    }
  });
}
