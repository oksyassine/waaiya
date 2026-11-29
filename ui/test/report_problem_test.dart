// "Report a problem": the website's form in the person's own browser, from Settings and from the diagnostics report,
// on every platform; the Arabic page in Arabic, the English page in every other language.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waaiya_ui/waaiya_ui.dart';

/// Records the pages handed to the browser.
class _Recording extends MemoryBackend {
  _Recording(AppState s) : super(initial: s);
  final opened = <String>[];

  @override
  Future<void> openUrl(String url) async => opened.add(url);

  @override
  Future<String> diagnosticsReport() async => 'Waaiya 0.2.21\nFilter: OFF';
}

Future<_Recording> _settings(WidgetTester tester, {String? language, String platform = 'android'}) async {
  final b = _Recording(AppState(
    language: language ?? 'ar',
    platform: platform,
    capabilities: platform == 'android' ? Capabilities.android : const Capabilities(),
    settings: const WaaiyaSettings(gender: 'man'),
  ));
  await tester.pumpWidget(WaaiyaApp(backend: b));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('nav_settings')));
  await tester.pumpAndSettle();
  return b;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  test('the Arabic page for Arabic, the English page otherwise', () {
    expect(reportProblemUrl('ar'), 'https://waaiya.mssid.org/#report');
    expect(reportProblemUrl('en'), 'https://waaiya.mssid.org/en/#report');
    expect(reportProblemUrl('fr'), 'https://waaiya.mssid.org/en/#report');
  });

  for (final platform in ['android', 'linux', 'windows']) {
    testWidgets('$platform: Settings has "Report a problem", in the app\'s language', (tester) async {
      final b = await _settings(tester, platform: platform); // Arabic: the default
      final ar = await AppLocalizations.delegate.load(const Locale('ar'));
      expect(find.text(ar.reportProblem), findsOneWidget);
      await _tap(tester, find.byKey(const Key('report_problem')));
      expect(b.opened, ['https://waaiya.mssid.org/#report']);
    });
  }

  testWidgets('English and French open the English page', (tester) async {
    var b = await _settings(tester, language: 'en');
    expect(find.text('Report a problem'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('report_problem')));
    expect(b.opened, ['https://waaiya.mssid.org/en/#report']);

    await tester.pumpWidget(const SizedBox());
    b = await _settings(tester, language: 'fr', platform: 'windows');
    expect(find.text('Signaler un problème'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('report_problem')));
    expect(b.opened, ['https://waaiya.mssid.org/en/#report']);
  });

  testWidgets('the diagnostics report has it too, and stays open to copy', (tester) async {
    final b = await _settings(tester, language: 'en', platform: 'linux');
    await _tap(tester, find.byKey(const Key('diagnostics')));
    expect(find.text('Diagnostics report'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('diag_report_problem')));
    expect(b.opened, ['https://waaiya.mssid.org/en/#report']);
    expect(find.text('Diagnostics report'), findsOneWidget);
  });

  testWidgets('a platform that cannot open it says so instead of failing silently', (tester) async {
    final b = MemoryBackend(initial: const AppState(language: 'en', settings: WaaiyaSettings(gender: 'man')));
    await tester.pumpWidget(WaaiyaApp(backend: b));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_settings')));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('report_problem')));
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
