import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waaiya_ui/waaiya_ui.dart';

TextDirection directionOf(WidgetTester tester, Finder f) => Directionality.of(tester.element(f));

void main() {
  testWidgets('starts in Arabic, right to left, and switches to English', (tester) async {
    final backend = MemoryBackend();
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();

    // First launch: onboarding in Arabic.
    expect(find.text('أهلًا بك'), findsOneWidget);
    expect(find.text('Welcome'), findsNothing);
    expect(directionOf(tester, find.text('أهلًا بك')), TextDirection.rtl);

    // The language button names the language in use and lists all of them, each in its own name.
    expect(find.text('العربية'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboard_language')));
    await tester.pumpAndSettle();
    for (final name in appLanguages.values) {
      expect(find.text(name), findsWidgets);
    }
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(backend.state.language, 'en');
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('أهلًا بك'), findsNothing);
    expect(directionOf(tester, find.text('Welcome')), TextDirection.ltr);
    expect(find.text('English'), findsOneWidget);

    // And back.
    await tester.tap(find.byKey(const Key('onboard_language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(backend.state.language, 'ar');
    expect(directionOf(tester, find.text('أهلًا بك')), TextDirection.rtl);
  });

  testWidgets('choosing "a man" opens the main screen; the button starts and stops filtering', (tester) async {
    final backend = MemoryBackend(initial: const AppState(capabilities: Capabilities(womenSinging: true)));
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('choose_man')));
    await tester.pumpAndSettle();
    expect(backend.state.settings.gender, 'man');
    expect(find.text('التصفية متوقفة'), findsOneWidget);
    expect(find.text('كتم غناء النساء'), findsOneWidget); // men only

    await tester.tap(find.byKey(const Key('power')));
    await tester.pumpAndSettle();
    expect(backend.state.filter.running, isTrue);
    expect(find.text('التصفية تعمل'), findsOneWidget);
    expect(find.textContaining('40'), findsOneWidget); // delay in words

    // Settings apply live: no "stop and start" note.
    await tester.ensureVisible(find.text('كتم غناء النساء'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كتم غناء النساء'));
    await tester.pumpAndSettle();
    expect(backend.state.settings.muteWomenSinging, isTrue);
    expect(find.text('أوقف التصفية ثم شغّلها لتطبيق التغييرات.'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('power')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('power')));
    await tester.pumpAndSettle();
    expect(backend.state.filter.running, isFalse);
  });

  testWidgets('women do not see the singing option; Android-only cards follow the capabilities', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'woman'),
        capabilities: Capabilities(womenSinging: true),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    expect(find.text('كتم غناء النساء'), findsNothing);
    expect(find.text('تمويه الشاشة'), findsNothing);
    expect(find.text('إعداد لمرة واحدة'), findsNothing);
  });

  testWidgets('Android: setup checklist with the current step and the adb commands', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'man'),
        capabilities: Capabilities.android,
        setup: SetupInfo(
          originalsMuted: false,
          consentSkipped: false,
          shizuku: ShizukuState.notRunning,
          adbCommands: 'adb shell pm grant org.waaiya.app android.permission.DUMP',
        ),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    expect(find.text('بقيت خطوة واحدة'), findsOneWidget); // on the Filter page too
    await goTo(tester, 'setup');
    expect(find.text('بقيت خطوة واحدة'), findsOneWidget);
    expect(find.text('طرق أخرى: Shizuku أو حاسوب'), findsOneWidget); // open here: this phone has no on-phone route
    expect(find.text('كيف أشغّل Shizuku؟'), findsOneWidget); // step 2 is current: the guide
    expect(find.text('تحميل Shizuku'), findsNothing); // step 1 done
    await tester.ensureVisible(find.text('كيف أشغّل Shizuku؟'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كيف أشغّل Shizuku؟'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shizuku_guide')), findsOneWidget);
    expect(find.text('تشغيل Shizuku خطوة بخطوة'), findsOneWidget);
    expect(find.text('خيارات المطور'), findsOneWidget);
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shizuku_guide')), findsNothing);
    await tester.ensureVisible(find.text('استخدم حاسوبًا بدلًا من ذلك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('استخدم حاسوبًا بدلًا من ذلك'));
    await tester.pumpAndSettle();
    expect(find.textContaining('pm grant'), findsOneWidget);
    expect(directionOf(tester, find.textContaining('pm grant')), TextDirection.ltr);
  });

  test('setup steps follow MainActivity.refreshSteps', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    var (steps, current) = setupSteps(l, const SetupInfo(originalsMuted: false, shizuku: ShizukuState.notInstalled));
    expect(current, 0);
    (steps, current) = setupSteps(l, const SetupInfo(originalsMuted: false, shizuku: ShizukuState.tooOld));
    expect(current, 1);
    expect(steps[1].action, l.step2Update);
    (steps, current) =
        setupSteps(l, const SetupInfo(originalsMuted: false, shizuku: ShizukuState.deniedPermanently));
    expect(current, 2);
    expect(steps[2].body, l.step2Denied);
    (steps, current) = setupSteps(l, const SetupInfo(originalsMuted: true, shizuku: ShizukuState.ready));
    expect(current, -1);
  });

  test('blur status follows MainActivity.refreshBlur', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    const off = AppState();
    expect(blurStatus(l, off), isNull);
    final needsOverlay = off.copyWith(settings: const WaaiyaSettings(blurWomen: true));
    expect(blurStatus(l, needsOverlay), (l.blurStatusNeedsOverlay, true));
    final running = needsOverlay.copyWith(
      filter: const FilterInfo(state: FilterState.filtering),
      blur: const BlurInfo(overlayAllowed: true, state: BlurState.failing),
    );
    expect(blurStatus(l, running), (l.blurStatusFailing, true));
    // shell layer (Waaiya's helper, Android 12+): nothing to allow; not applied yet = starting.
    final layer = needsOverlay.copyWith(
      filter: const FilterInfo(state: FilterState.filtering),
      blur: const BlurInfo(shellLayer: true),
    );
    expect(blurStatus(l, layer), (l.blurStatusStarting, false));
    // switched off with the power button: the choices stay, the blur does not run
    final switchedOff = layer.copyWith(settings: const WaaiyaSettings(blurEnabled: false, blurWomen: true));
    expect(blurStatus(l, switchedOff), isNull);
  });

  test('blur runs when switched on, with something to cover, and (Android) while filtering', () {
    const choices = WaaiyaSettings(blurWomen: true);
    const filtering = FilterInfo(state: FilterState.filtering);
    expect(blurActive(const AppState(settings: choices, filter: filtering)), isTrue);
    expect(blurActive(const AppState(settings: choices)), isFalse); // filtering is off
    expect(blurActive(const AppState(settings: WaaiyaSettings(blurEnabled: false, blurWomen: true), filter: filtering)),
        isFalse);
    expect(blurActive(const AppState(filter: filtering)), isFalse); // nothing chosen
    // desktop: the blur runs on its own
    expect(blurActive(const AppState(settings: choices, capabilities: Capabilities(screenBlur: true, blurStandalone: true))),
        isTrue);
  });

  testWidgets('blur card: greyed-out switch shows the note and leads to the setup', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'man', blurWomen: true),
        capabilities: Capabilities.android,
        setup: SetupInfo(shizuku: ShizukuState.notRunning),
        blur: BlurInfo(layerSupported: true, overlayAllowed: true),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    final fix = find.byKey(const Key('blur_fail_fix'));
    await tester.ensureVisible(fix);
    await tester.pumpAndSettle();
    expect(find.textContaining('معطّل مؤقتًا'), findsOneWidget); // blur_fail_unavailable note
    await tester.tap(fix);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blur_fail_fix')), findsNothing); // left the Screen page
    expect(find.byKey(const Key('blur_power')), findsNothing);
  });

  testWidgets('blur power button: on starts filtering with everything chosen, off keeps the choices', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'man'),
        capabilities: Capabilities.android,
        setup: SetupInfo(originalsMuted: true, consentSkipped: true, shizuku: ShizukuState.ready),
        blur: BlurInfo(layerSupported: true, overlayAllowed: true, shellLayer: true, touchPassThrough: true),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    final l = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(find.text(l.blurOffTitle), findsOneWidget);
    expect(find.text(l.blurOffDetail), findsOneWidget);
    await tester.tap(find.byKey(const Key('blur_power')));
    await tester.pumpAndSettle();
    expect(backend.state.settings.blurWomen, isTrue);
    expect(backend.state.settings.blurNudity, isTrue);
    expect(backend.state.filter.running, isTrue); // filtering started with it
    expect(find.text(l.blurOnTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('blur_power')));
    await tester.pumpAndSettle();
    expect(backend.state.settings.blurEnabled, isFalse);
    expect(backend.state.settings.blurWomen, isTrue); // the choice is kept
    expect(backend.state.filter.running, isTrue); // the sound filter goes on
    expect(find.text(l.blurOffTitle), findsOneWidget);
  });

  testWidgets('blur power button without "display over other apps": asks for it first, starts on the next tap',
      (tester) async {
    final backend = _OverlayBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'man'),
        capabilities: Capabilities.android,
        setup: SetupInfo(originalsMuted: true, consentSkipped: true, shizuku: ShizukuState.ready),
        blur: BlurInfo(overlayAllowed: false),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    await tester.tap(find.byKey(const Key('blur_power')));
    await tester.pumpAndSettle();
    expect(backend.overlayAsked, 1); // Android's page for the permission
    expect(backend.state.settings.blurEnabled, isTrue);
    expect(backend.state.filter.running, isFalse); // nothing starts before the permission
    // granted in Android's page; back in Waaiya, the next tap starts it
    backend.allowOverlay();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('blur_power')));
    await tester.pumpAndSettle();
    expect(backend.overlayAsked, 1);
    expect(backend.state.filter.running, isTrue);
  });

  testWidgets('blur card: "who is left uncovered" row and dialog', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'man'),
        capabilities: Capabilities.android,
        blur: BlurInfo(touchPassThrough: true),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    final row = find.byKey(const Key('blur_strict'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(find.text('مدى التأكد قبل إظهار رجل: صارم'), findsOneWidget);
    await tester.tap(find.descendant(of: row, matching: find.text('تغيير')));
    await tester.pumpAndSettle();
    expect(find.text('مدى التأكد قبل إظهار رجل'), findsOneWidget); // dialog title
    await tester.tap(find.text('متوازن: يظهر نحو ضعف عدد الرجال'));
    await tester.pumpAndSettle();
    expect(backend.state.settings.blurStrictness, 1);
    expect(find.text('مدى التأكد قبل إظهار رجل: متوازن'), findsOneWidget);
  });

  testWidgets('blur card: who to blur, whatever the user is; texts follow; strength row', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'woman'),
        capabilities: Capabilities.android,
        blur: BlurInfo(touchPassThrough: true),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    expect(find.text('تمويه صور النساء'), findsOneWidget);
    final row = find.byKey(const Key('blur_target'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(find.text('من يُموَّه: النساء'), findsOneWidget);
    await tester.tap(find.descendant(of: row, matching: find.text('تغيير')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الرجال'));
    await tester.pumpAndSettle();
    expect(backend.state.settings.blurTarget, 'men');
    expect(find.text('تمويه صور الرجال'), findsOneWidget);
    expect(find.text('من يُموَّه: الرجال'), findsOneWidget);
    expect(find.text('مدى التأكد قبل إظهار امرأة: صارم'), findsOneWidget);
    final strength = find.byKey(const Key('blur_strength'));
    await tester.ensureVisible(strength);
    await tester.pumpAndSettle();
    expect(find.text('قوة التمويه: كاملة'), findsOneWidget);
    await tester.tap(find.descendant(of: strength, matching: find.text('تغيير')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خفيفة: تظهر الأشكال قليلًا'));
    await tester.pumpAndSettle();
    expect(backend.state.settings.blurStrength, 3);
  });

  testWidgets('desktop blur card: no strength row (its covers are always fully hidden)', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
          settings: WaaiyaSettings(gender: 'man'), capabilities: Capabilities(screenBlur: true, blurStandalone: true)),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    await goTo(tester, 'screen');
    expect(find.byKey(const Key('blur_target')), findsOneWidget);
    expect(find.byKey(const Key('blur_strength')), findsNothing);
  });

  testWidgets('desktop engine: error text in Arabic, no delay figure, start-at-login switch', (tester) async {
    final backend = MemoryBackend(
      initial: const AppState(
        settings: WaaiyaSettings(gender: 'woman'),
        capabilities: Capabilities(autostart: true),
        filter: FilterInfo(error: BackendMessage('install_failed', 'cp: Text file busy')),
      ),
    );
    await tester.pumpWidget(WaaiyaApp(backend: backend));
    await tester.pumpAndSettle();
    expect(find.textContaining('تعذّر تثبيت التصفية'), findsOneWidget);
    expect(find.textContaining('Text file busy'), findsOneWidget);
    backend.emit(backend.state.copyWith(filter: const FilterInfo(state: FilterState.filtering)));
    await tester.pumpAndSettle();
    expect(find.text('تُصفّى أصوات تطبيقاتك.'), findsOneWidget); // delay unknown: no "0 ms"
    await goTo(tester, 'settings');
    final sw = find.byKey(const Key('autostart'));
    await tester.ensureVisible(sw);
    await tester.pumpAndSettle();
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(backend.state.filter.autostart, isTrue);
  });

  test('every engine error code has its own text', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    final texts = {
      for (final c in ['no_pactl', 'no_sound_server', 'no_systemd', 'no_output', 'install_failed', 'start_failed',
        'service_failed'])
        engineErrorText(l, BackendMessage(c, 'log')),
    };
    expect(texts.length, 7);
    expect(engineErrorText(l, const BackendMessage('service_failed', 'log')), contains('log'));
  });

  test('desktop blur (blurStandalone): runs without filtering; helper states and reasons have their texts', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    (String, bool)? status(BlurState? st, [BackendMessage? e, bool on = true]) => blurStatus(
        l,
        AppState(
          settings: WaaiyaSettings(blurWomen: on),
          capabilities: const Capabilities(screenBlur: true, blurStandalone: true),
          blur: BlurInfo(state: st, error: e, overlayAllowed: true, touchPassThrough: true),
        ));
    expect(status(BlurState.onCoversVisible), (l.blurStatusOnVisibleDesktop, false)); // filter off, blur on
    expect(status(null), (l.blurStatusStarting, false));
    expect(status(BlurState.starting, const BackendMessage('share_dialog')), (l.blurStatusShareDialog, false));
    expect(status(BlurState.noCapture, const BackendMessage('no_capture', 'portal refused'))!.$1,
        contains('portal refused'));
    expect(status(BlurState.noOverlay, const BackendMessage('no_overlay', 'no layer-shell'))!.$1,
        l.blurStatusNoOverlayDesktop('no layer-shell'));
    expect(status(BlurState.failing, const BackendMessage('failing', 'a frame has taken 1600 ms'))!.$1,
        contains('1600 ms'));
    expect(status(null, const BackendMessage('exited', 'exit code 3'))!.$1, l.blurStatusExited('exit code 3'));
    expect(status(BlurState.on, null, false), isNull); // both options off: nothing to say
    final snap = AppState.fromMap({
      'blur': {'state': 'NO_CAPTURE', 'error': {'code': 'no_capture', 'detail': 'x'}},
      'capabilities': {'blurStandalone': true},
    });
    expect(snap.blur.state, BlurState.noCapture);
    expect(snap.blur.error!.detail, 'x');
    expect(snap.capabilities.blurStandalone, isTrue);
    expect(AppState.fromMap(snap.toMap()).blur.error!.code, 'no_capture');
  });

  test('snapshots: missing keys take defaults, names round-trip', () {
    final s = AppState.fromMap({
      'language': 'en',
      'filter': {'state': 'MODEL_FAILED', 'delayMs': 42},
      'setup': {'shizuku': 'DENIED_PERMANENTLY'},
      'blur': {'state': 'ON_COVERS_VISIBLE'},
      'unknown_key': 1,
    });
    expect(s.language, 'en');
    expect(s.filter.state, FilterState.modelFailed);
    expect(s.filter.running, isTrue);
    expect(s.setup.shizuku, ShizukuState.deniedPermanently);
    expect(s.blur.state, BlurState.onCoversVisible);
    expect(s.settings.silenceUnfilterable, isTrue);
    expect(AppState.fromMap(s.toMap()).toMap(), s.toMap());
  });

  test('only the Settings.kt keys are accepted', () async {
    final b = MemoryBackend();
    await b.setSetting(SettingKeys.blurNudity, true);
    expect(b.state.settings.blurNudity, isTrue);
    expect(() => b.setSetting('lang', 'en'), throwsA(isA<BackendException>()));
    expect(() => b.setSetting(SettingKeys.gender, 'other'), throwsA(isA<BackendException>()));
    expect(() => b.setSetting(SettingKeys.blurWomen, 'yes'), throwsA(isA<BackendException>()));
    expect(() => b.setSetting(SettingKeys.blurStrictness, 3), throwsA(isA<BackendException>()));
    await b.setSetting(SettingKeys.blurStrictness, 2);
    expect(b.state.settings.blurStrictness, 2);
    expect(() => b.setSetting(SettingKeys.blurTarget, 'children'), throwsA(isA<BackendException>()));
    expect(() => b.setSetting(SettingKeys.blurStrength, 4), throwsA(isA<BackendException>()));
    await b.setSetting(SettingKeys.blurTarget, 'men');
    await b.setSetting(SettingKeys.blurStrength, 2);
    expect((b.state.settings.blurTarget, b.state.settings.blurStrength), ('men', 2));
  });

  test('ChannelBackend speaks the contract', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];
    const channel = MethodChannel('waaiya/app');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'getState' => {'language': 'en', 'platform': 'android'},
        'startFilter' => 'mic_denied',
        'setSetting' => throw PlatformException(code: 'bad_args'),
        _ => null,
      };
    });
    final b = ChannelBackend();
    expect((await b.getState()).language, 'en');
    expect(await b.startFilter(), StartResult.micDenied);
    await b.runSetupStep(2);
    expect(calls.last.arguments, {'step': 2});
    expect(() => b.setSetting('gender', 'man'), throwsA(isA<BackendException>()));
  });
}


/// Shows a page of the main screen through the bottom bar.
Future<void> goTo(WidgetTester tester, String page) async {
  await tester.tap(find.byKey(Key('nav_$page')));
  await tester.pumpAndSettle();
}

/// A phone where "display over other apps" is asked for and then granted.
class _OverlayBackend extends MemoryBackend {
  _OverlayBackend({required super.initial});
  int overlayAsked = 0;

  @override
  Future<void> openOverlaySettings() async => overlayAsked++;

  void allowOverlay() => emit(state.copyWith(blur: const BlurInfo(overlayAllowed: true)));
}
