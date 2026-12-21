// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'واعية';

  @override
  String get tagline =>
      'تزيل الآلات الموسيقية من صوت تطبيقاتك، وتُبقي الكلام والتلاوة.';

  @override
  String get onboardTitle => 'أهلًا بك';

  @override
  String get onboardBody =>
      'تزيل واعية الآلات الموسيقية من صوت التطبيقات على هذا الهاتف، وتُبقي الكلام وتلاوة القرآن. وتُزال أصوات الغناء أيضًا.';

  @override
  String get onboardQuestion => 'أنا';

  @override
  String get genderMan => 'رجل';

  @override
  String get genderWoman => 'امرأة';

  @override
  String get onboardWhy =>
      'لا يحدّد هذا إلا الخيارات الإضافية التي تظهر لك. مثلًا: «كتم غناء النساء» يظهر للرجال فقط. ويمكنك تغييره لاحقًا.';

  @override
  String get stateOnTitle => 'التصفية تعمل';

  @override
  String get stateOffTitle => 'التصفية متوقفة';

  @override
  String get stateStarting => 'جارٍ التشغيل…';

  @override
  String stateOnDetail(int delayMs) {
    return 'تُصفّى أصوات تطبيقاتك. يتأخّر الصوت نحو $delayMs ميلي ثانية (الثانية الواحدة 1000 ميلي ثانية).';
  }

  @override
  String get stateOffDetail => 'اضغط الزر للتشغيل.';

  @override
  String get stateModelFailed =>
      'تعذّر تحميل المرشِّح، فكُتم الصوت بدل أن يُسمع دون تصفية.';

  @override
  String get stateCaptureDenied =>
      'يلزم إذن الميكروفون لاستقبال صوت التطبيقات الأخرى.';

  @override
  String get stateStoppedBySystem =>
      'أوقف أندرويد التصفية. اضغط الزر للتشغيل من جديد.';

  @override
  String get stateSilencedTitle => 'توقفت التصفية';

  @override
  String get stateSilenced =>
      'توقفت التصفية: التطبيقات الأخرى مكتومة. اضغط الزر للتشغيل من جديد، أو «إيقاف» لسماعها دون تصفية.';

  @override
  String get releaseSilence => 'إيقاف: سماع التطبيقات دون تصفية';

  @override
  String get powerStartCd => 'تشغيل التصفية';

  @override
  String get powerStopCd => 'إيقاف التصفية';

  @override
  String get captureHint =>
      'سيطلب أندرويد مشاركة الشاشة. لا يُسجَّل شيء ولا يُرسَل.';

  @override
  String get needRecordAudio =>
      'تحتاج واعية إذن الميكروفون لاستقبال صوت التطبيقات الأخرى. ولا تسجّل صوتك أبدًا.';

  @override
  String get setupBannerTitle => 'بقيت خطوة واحدة';

  @override
  String get setupBannerBody =>
      'دون الإعداد لمرة واحدة، ستسمع الموسيقى والصوت المُصفّى معًا.';

  @override
  String get step1Title => 'ثبّت Shizuku';

  @override
  String get step1Body => 'تطبيق مساعد مجاني من متجر Play.';

  @override
  String get step1Action => 'تحميل Shizuku';

  @override
  String get step2Title => 'شغّل Shizuku';

  @override
  String get step2Body =>
      'يعمل Shizuku عبر شبكة Wi‑Fi باستخدام ‏«تصحيح الأخطاء اللاسلكي»‏ في أندرويد. اضغط الزر لترى الخطوات، ثم ارجع إلى هنا.';

  @override
  String get step2Action => 'فتح Shizuku';

  @override
  String get step2Update => 'تحديث Shizuku';

  @override
  String get step2TooOld => 'نسخة Shizuku قديمة. حدّثها من متجر Play.';

  @override
  String get step2Denied =>
      'ضُبط Shizuku على رفض واعية دائمًا. اسمح لها من قائمة التطبيقات في Shizuku.';

  @override
  String get step3Title => 'امنح الإذن';

  @override
  String get step3Body => 'ضغطة واحدة، ثم اختر «سماح».';

  @override
  String get step3Action => 'منح الإذن';

  @override
  String get step3Busy => 'جارٍ الإعداد…';

  @override
  String get setupDoneRestart =>
      'تم. أوقف التصفية ثم شغّلها مرة واحدة لتطبيق ذلك.';

  @override
  String setupFailed(String details) {
    return 'لم يكتمل الإعداد. التفاصيل:\n$details';
  }

  @override
  String get shizukuRefused => 'رُفض إذن Shizuku. اضغط الزر للمحاولة مرة أخرى.';

  @override
  String get setupSlow =>
      'يستغرق Shizuku وقتًا أطول من المعتاد. انتظر قليلًا: في بعض الهواتف يحتاج مساعده إلى دقيقة ليبدأ أول مرة.';

  @override
  String get setupTimeout =>
      'لم يُجب Shizuku خلال دقيقتين. افتح Shizuku وتأكد أنه يعمل، ثم اضغط الزر مرة أخرى. إذا اكتمل الإعداد لاحقًا فستتحدّث هذه الشاشة وحدها.';

  @override
  String get setupRefusedXiaomi =>
      'رفض الهاتف منح الأذونات. في هواتف شاومي وريدمي وبوكو، فعّل ‏«تصحيح أخطاء USB (إعدادات الأمان)»‏ في ‏«خيارات المطور»‏ (يطلب تسجيل الدخول إلى حساب شاومي)، ثم حاول مرة أخرى.';

  @override
  String get setupRefusedColoros =>
      'رفض الهاتف منح الأذونات. في هواتف أوبو وون بلس وريلمي، فعّل في ‏«خيارات المطور»‏ ‏«تعطيل مراقبة الأذونات»‏ (اسمه في أحدث الإصدارات ‏«تعطيل تحسين النظام»‏، وقد لا يظهر إلا إذا كانت لغة الهاتف الإنجليزية: Disable permission monitoring أو Disable system optimization). ثم حاول مرة أخرى.';

  @override
  String get setupNoteXiaomi =>
      'شاومي وريدمي وبوكو: إذا لم يظهر في الإشعار مكان لكتابة الرمز، فاختر نمط الإشعارات ‏«Android»‏ في إعدادات الإشعارات، أو اكتب الرمز في واعية مع تقسيم الشاشة.';

  @override
  String get stepDoneCd => 'تم';

  @override
  String stepTodoCd(int step) {
    return 'الخطوة $step';
  }

  @override
  String get computerToggle => 'استخدم حاسوبًا بدلًا من ذلك';

  @override
  String get computerWeb =>
      'الأسهل: افتح على حاسوب الصفحة waaiya.mssid.org/usb في متصفح Chrome أو Edge، وفعّل تصحيح أخطاء USB، ثم وصّل الهاتف بكابل. لا حاجة إلى تثبيت شيء، وتعمل على أندرويد 10 أيضًا. أو إن كان adb مثبّتًا:';

  @override
  String get computerBody => 'فعّل تصحيح أخطاء USB، ثم وصّل الهاتف ونفّذ:';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'نُسخ';

  @override
  String get computerNote =>
      'السطر الثاني اختياري: يوقف سؤال مشاركة الشاشة عند كل تشغيل.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingSilenceTitle => 'كتم التطبيقات التي تمنع التصفية';

  @override
  String get settingSilenceBody =>
      'مستحسن. بعض التطبيقات لا تسمح بتصفية صوتها، فيُكتم بدل أن تمرّ الموسيقى.';

  @override
  String get settingHoldSilenceTitle =>
      'إبقاء التطبيقات صامتة إذا توقفت التصفية من تلقاء نفسها';

  @override
  String get settingHoldSilenceBody =>
      'مستحسن. إذا أنهى أندرويد التصفية (لا أنت)، تبقى التطبيقات الأخرى صامتة حتى تشغّلها من جديد أو تضغط «إيقاف»، بدل أن تُسمع الموسيقى دون تصفية. يحتاج إلى الإعداد لمرة واحدة.';

  @override
  String get settingStereoTitle => 'صوت ستيريو';

  @override
  String get settingStereoBody =>
      'مُطفأ: صوت أحادي (مونو)، يستهلك نحو نصف البطارية ويتابع على هواتف أكثر. مُشغَّل: يُبقي جهتَي اليمين واليسار منفصلتين. وإن كان الهاتف أبطأ من أن يعالج الستيريو، يعود إلى المونو من تلقاء نفسه.';

  @override
  String get settingSingingTitle => 'كتم غناء النساء';

  @override
  String get settingSingingBody =>
      'مثلًا: تُكتم أغنية تغنّيها امرأة، أما امرأة تُلقي درسًا أو كلمة فيبقى صوتها مسموعًا.';

  @override
  String get settingSingingNoModel =>
      'هذه النسخة بلا كاشف للغناء، لذا تُكتم كل الأصوات ما دام هذا الخيار مفعّلًا.';

  @override
  String get settingRestart => 'أوقف التصفية ثم شغّلها لتطبيق التغييرات.';

  @override
  String get settingGenderTitle => 'أنا';

  @override
  String get change => 'تغيير';

  @override
  String get playerTitle => 'فيديو بصوت وصورة متزامنين';

  @override
  String get playerBody =>
      'شارك فيديو مع واعية (أو استخدم «فتح باستخدام») لمشاهدته مُصفّى، بصوت وصورة متزامنين، دون تأخير التصفية المباشرة.';

  @override
  String get licences => 'تراخيص المصادر المفتوحة';

  @override
  String get licencesIntro =>
      'واعية برنامج حر بموجب رخصة جنو أفيرو العمومية (AGPL) الإصدار 3 أو أحدث. الشيفرة المصدرية: https://github.com/oksyassine/waaiya';

  @override
  String get licencesCc =>
      'رخصة المشاع الإبداعي - النسبة 4.0 (بيانات التدريب): https://creativecommons.org/licenses/by/4.0/';

  @override
  String get licencesFull => 'النصوص الكاملة';

  @override
  String get back => 'رجوع';

  @override
  String get linkEntryTitle => 'فتح رابط';

  @override
  String get linkEntryBody =>
      'الصق رابطًا من YouTube أو TikTok أو Instagram لمشاهدته أو حفظه بلا موسيقى.';

  @override
  String get linkTitle => 'فتح رابط';

  @override
  String get linkHint => 'https://… (YouTube، TikTok، Instagram…)';

  @override
  String get linkFieldLabel => 'رابط الفيديو أو الصوت';

  @override
  String get linkPaste => 'لصق';

  @override
  String get linkOpen => 'فتح';

  @override
  String get linkResolving => 'جارٍ فتح الرابط…';

  @override
  String linkMeta(String first, String second) {
    return '$first · $second';
  }

  @override
  String get linkWatch => 'مشاهدة بلا موسيقى';

  @override
  String get linkSave => 'حفظ بلا موسيقى';

  @override
  String get linkListen => 'استماع بلا موسيقى';

  @override
  String get linkAudioOnly => 'لا يُفتح من هذا المقطع بعد إلا صوته.';

  @override
  String get linkDownloading => 'جارٍ التنزيل…';

  @override
  String get linkFiltering => 'جارٍ إزالة الموسيقى…';

  @override
  String get linkCancel => 'إلغاء';

  @override
  String get linkCancelled => 'أُلغي، ولم يُحفظ شيء.';

  @override
  String get linkTimedOut =>
      'أوقف أندرويد الحفظ: فهو لا يسمح بهذا النوع من العمل إلا بضع ساعات في اليوم. لم يُحفظ شيء؛ افتح واعية وحاول من جديد.';

  @override
  String get linkExportFailed => 'تعذّر الحفظ، ولم يُحفظ شيء.';

  @override
  String get linkSaved => 'حُفظ بلا موسيقى';

  @override
  String get linkSavedVideo => 'في المعرض: الأفلام › Waaiya';

  @override
  String get linkSavedAudio => 'في الموسيقى: Music › Waaiya';

  @override
  String get linkPlay => 'تشغيل';

  @override
  String get linkShare => 'مشاركة';

  @override
  String get linkShareNote => 'لا تشارك إلا المقاطع التي يحق لك مشاركتها.';

  @override
  String get linkLive => 'لا يمكن حفظ البث المباشر.';

  @override
  String get linkBusy => 'يجري حفظ مقطع آخر. انتظر حتى ينتهي.';

  @override
  String get linkInvalid => 'الصق رابط ويب (يبدأ بـ https://).';

  @override
  String get linkLogin =>
      'لم يعرض الموقع هذا المقطع دون حساب. المنشورات العامة تُفتح عادةً: حاول مرة أخرى بعد بضع دقائق. أما المنشورات الخاصة فلا يمكن فتحها.';

  @override
  String get linkUnsupported => 'هذا الموقع غير مدعوم.';

  @override
  String get linkPlaylist => 'هذه قائمة تشغيل. افتح مقطعًا واحدًا.';

  @override
  String get linkNoFormat => 'هذا المقطع بصيغة لا تستطيع واعية تصفيتها بعد.';

  @override
  String get linkFailed =>
      'تعذّر فتح هذا الرابط. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get linkPlayFailed =>
      'تعذّر تشغيل هذا المقطع، ولم يُشغَّل أي صوت دون تصفية.';

  @override
  String get linkLimited =>
      'الموقع يحدّ من الطلبات الآن. حاول مرة أخرى بعد بضع دقائق.';

  @override
  String get blurTitle => 'تمويه الشاشة';

  @override
  String get blurBody =>
      'يغطّي الأشخاص والصور على الشاشة ما دامت التصفية تعمل. يعمل على الهاتف، ولا يُرسَل شيء إلى أي مكان.';

  @override
  String get blurOnTitle => 'التمويه يعمل';

  @override
  String get blurOffTitle => 'التمويه متوقف';

  @override
  String get blurStartCd => 'تشغيل التمويه';

  @override
  String get blurStopCd => 'إيقاف التمويه';

  @override
  String get blurOffDetail => 'اضغط الزر للتشغيل. تبدأ التصفية معه.';

  @override
  String get blurWhatTitle => 'ما الذي يُموَّه';

  @override
  String get blurWomenTitle => 'تمويه صور النساء';

  @override
  String get blurWomenBody =>
      'يغطّي الجسم كله. وإن لم يتأكّد التطبيق أن الشخص رجل، غطّاه أيضًا.';

  @override
  String get blurNudityTitle => 'تمويه الصور غير المحتشمة';

  @override
  String get blurNudityBody =>
      'العُري أو اللباس الكاشف، على أيّ أحد: تُغطّى الشاشة كلها.';

  @override
  String get blurFailTitle => 'تغطية الشاشة إذا عجز التمويه عن المتابعة';

  @override
  String get blurFailBody =>
      'مفعّل: تُغطّى الشاشة كلها إذا كان الهاتف بطيئًا أو تعطّل التمويه. غير مفعّل: تبقى الشاشة ظاهرة مع تنبيه.';

  @override
  String get blurSetupManual => 'السماح من إعدادات أندرويد';

  @override
  String get blurStatusNeedsSetup =>
      'ليعمل التمويه، يجب أن تظهر واعية فوق التطبيقات الأخرى. الأفضل: «الذهاب إلى الإعداد»، فتبقى لمساتك تصل إلى التطبيق تحت التمويه. أو «السماح من إعدادات أندرويد»، لكن اللمسة على منطقة مموّهة لن تفعل شيئًا حينها.';

  @override
  String get blurStatusNeedsOverlay =>
      'ليعمل التمويه، يجب أن تظهر واعية فوق التطبيقات الأخرى. الأفضل: أكمل الإعداد لمرة واحدة، فتبقى لمساتك تصل إلى التطبيق تحت التمويه. أو اسمح بـ«الظهور فوق التطبيقات الأخرى» من إعدادات أندرويد، لكن اللمسة على منطقة مموّهة لن تفعل شيئًا حينها.';

  @override
  String get blurFailUnavailable =>
      'معطّل مؤقتًا: تغطية الشاشة كلها ستمنع كل لمس وقد تعلق. شغّل مساعد واعية (أندرويد 12 أو أحدث) فيتفعّل هذا الخيار: تُرسم الأغطية حينها بحيث يمرّ اللمس من خلالها. وحتى ذلك الحين، إذا عجز التمويه عن المتابعة تبقى الشاشة ظاهرة مع تنبيه.';

  @override
  String get blurFailNeedsA11y =>
      'معطّل مؤقتًا: تغطية الشاشة كلها ستمنع كل لمس وقد تعلق. شغّل مساعد واعية (أندرويد 12 أو أحدث) أو فعّل خدمة الإتاحة «تمويه واعية» من إعدادات أندرويد فيتفعّل هذا الخيار. وحتى ذلك الحين تبقى الشاشة ظاهرة مع تنبيه.';

  @override
  String get languageTitle => 'اللغة';

  @override
  String settingLanguageTitle(String language) {
    return 'اللغة: $language';
  }

  @override
  String get languageAr => 'العربية';

  @override
  String get languageEn => 'English';

  @override
  String get blurStatusRestart =>
      'أوقف التصفية ثم شغّلها لتطبيق إعدادات التمويه.';

  @override
  String get blurStatusStarting => 'جارٍ تشغيل التمويه…';

  @override
  String get blurStatusOn => 'التمويه يعمل.';

  @override
  String get blurStatusOnVisible =>
      'التمويه يعمل بوضع الحذر: هذا الهاتف يُظهر التمويه في التقاط الشاشة نفسه، فتبقى المنطقة المموّهة مموّهة حتى يتغيّر المشهد.';

  @override
  String get blurStatusModels =>
      'هذه النسخة تفتقد نموذج التمويه للخيار المختار.';

  @override
  String get blurStatusFailing => 'التمويه عاجز عن المتابعة الآن.';

  @override
  String get blurStatusNoOverlay =>
      'لا يستطيع التمويه الظهور فوق التطبيقات الأخرى: اسمح بذلك أعلاه.';

  @override
  String blurStatusNoCapture(String details) {
    return 'لا يستطيع التمويه رؤية الشاشة. التفاصيل:\n$details';
  }

  @override
  String get step2Guide => 'كيف أشغّل Shizuku؟';

  @override
  String get blurFailOldAndroid =>
      'معطّل: في هذه النسخة من أندرويد ستمنع تغطية الشاشة كلها كل لمس وقد تعلق (الأغطية التي يمرّ منها اللمس تحتاج أندرويد 12 أو أحدث). إذا عجز التمويه عن المتابعة تبقى الشاشة ظاهرة مع تنبيه.';

  @override
  String get guideTitle => 'تشغيل Shizuku خطوة بخطوة';

  @override
  String get guideOpenDev => 'خيارات المطور';

  @override
  String get guideOpenShizuku => 'فتح Shizuku';

  @override
  String get guideClose => 'إغلاق';

  @override
  String get guideBody =>
      'تحتاج إلى شبكة Wi‑Fi وأندرويد 11 أو أحدث. الإقران يكون مرة واحدة فقط، وبعد إعادة تشغيل الهاتف تكرّر الخطوة 7 وحدها.\n\n1. اتصل بشبكة Wi‑Fi.\n\n2. فعّل ‏«خيارات المطور»‏: الإعدادات › حول الهاتف › معلومات البرنامج › اضغط على ‏«رقم الإصدار»‏ 7 مرات. (في الهواتف الأخرى: الإعدادات › حول الهاتف › رقم الإصدار.)\n\n3. افتح Shizuku. إذا طلب إظهار الإشعارات فاسمح له، لأن رمز الإقران يُكتب داخل إشعار Shizuku.\n\n4. في Shizuku، تحت ‏«Start via Wireless debugging»‏ (التشغيل عبر تصحيح الأخطاء اللاسلكي)، اضغط ‏«Pairing»‏ (إقران). في الصفحة التي تفتح اضغط ‏«Developer options»‏ (خيارات المطور)، وفعّل ‏«تصحيح الأخطاء اللاسلكي»‏، ووافق بـ‏«سماح»‏.\n\n5. اضغط على عبارة ‏«تصحيح الأخطاء اللاسلكي»‏ نفسها (لا على المفتاح)، ثم ‏«إقران الجهاز باستخدام رمز الإقران»‏. سيظهر رمز من 6 أرقام.\n\n6. اترك تلك الشاشة مفتوحة واسحب الإشعارات إلى الأسفل. عندما يظهر في إشعار Shizuku ‏«Pairing service found»‏ (عُثر على خدمة الإقران) اضغط ‏«Enter pairing code»‏ (إدخال رمز الإقران)، واكتب الرمز. سيُخبرك Shizuku بنجاح الإقران.\n\n7. ارجع إلى Shizuku واضغط ‏«Start»‏ (بدء) تحت ‏«Start via Wireless debugging»‏، وانتظر حتى تظهر عبارة ‏«Shizuku is running»‏ (Shizuku يعمل).\n\n8. ارجع إلى واعية واضغط ‏«منح الإذن»‏ ثم ‏«السماح»‏.\n\nبعد إعادة تشغيل الهاتف يتوقف Shizuku: اتصل بشبكة Wi‑Fi، وأعد تفعيل ‏«تصحيح الأخطاء اللاسلكي»‏ إن كان مطفأً، ثم افتح Shizuku واضغط ‏«Start»‏. لا حاجة إلى إقران جديد.';

  @override
  String get wsetupRouteTitle => 'الإعداد على هذا الهاتف';

  @override
  String get wsetupRouteBody =>
      'أربع خطوات قصيرة، مرة واحدة فقط. دون تطبيق إضافي ودون حاسوب. تضع واعية علامة على كل خطوة عند إتمامها.';

  @override
  String get wizDevTitle => 'فعّل ‏«خيارات المطور»‏';

  @override
  String get wizDevBody =>
      'في صفحة ‏«حول الهاتف»‏، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا. إن لم تجده، فابحث عن ‏«رقم الإصدار»‏ في الإعدادات.';

  @override
  String get wizDevBodySamsung =>
      'في ‏«حول الهاتف»‏ › ‏«معلومات البرنامج»‏، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا.';

  @override
  String get wizDevBodyXiaomi =>
      'في ‏«حول الهاتف»‏، اضغط على ‏«إصدار النظام»‏ 7 مرات (في الهواتف الأقدم ‏«إصدار MIUI»‏، وفي بعضها داخل ‏«المعلومات والمواصفات التفصيلية»‏)، ثم ارجع إلى هنا.';

  @override
  String get wizDevBodyColoros =>
      'في ‏«حول الجهاز»‏ (أو ‏«حول الهاتف»‏) › ‏«الإصدار»‏، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا.';

  @override
  String get wizDevBodyVivo =>
      'في ‏«حول الهاتف»‏، اضغط على ‏«إصدار البرنامج»‏ 7 مرات (في بعض الهواتف: ‏«معلومات البرنامج»‏ › ‏«رقم الإصدار»‏)، ثم ارجع إلى هنا.';

  @override
  String get wizDevBodyHuawei =>
      'في ‏«حول الهاتف»‏، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا.';

  @override
  String get wizDevBodyTranssion =>
      'في ‏«هاتفي»‏ (أو ‏«حول الهاتف»‏)، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا.';

  @override
  String get setupNoteHuawei =>
      'هواوي: كثير من هواتف هواوي ليس فيها ‏«تصحيح الأخطاء اللاسلكي»‏. إن لم تجده في ‏«خيارات المطور»‏، فاستعمل حاسوبًا (‏«طرق أخرى»‏ في الأسفل).';

  @override
  String get wsetupFilterOn =>
      'التصفية تعمل: في هذا الإصدار من أندرويد لا يمكن كتابة الرمز في الإشعار أثناء عملها. أوقف التصفية أولًا، أو استعمل تقسيم الشاشة و‏«اكتب الرمز هنا»‏.';

  @override
  String get wizDevSearch =>
      'قد تختلف الأسماء بحسب لغة الهاتف: إن لم تجده، فاستعمل البحث في أعلى الإعدادات.';

  @override
  String get wizDevAction => 'افتح ‏«حول الهاتف»‏';

  @override
  String get wizWifiTitle => 'اتصل بشبكة Wi-Fi';

  @override
  String get wizWifiBody => 'أي شبكة Wi-Fi تكفي؛ لا يلزم الإنترنت.';

  @override
  String get wizWifiAction => 'افتح إعدادات Wi-Fi';

  @override
  String get wizWdTitle => 'فعّل ‏«تصحيح الأخطاء اللاسلكي»‏';

  @override
  String get wizWdBody =>
      'تفتح واعية ‏«خيارات المطور»‏ عند ‏«تصحيح الأخطاء اللاسلكي»‏. فعّله واضغط ‏«سماح»‏.';

  @override
  String get wizWdAction => 'افتح خيارات المطور';

  @override
  String get wizPairTitle => 'اكتب رمز الإقران';

  @override
  String get wizPairBody =>
      'اضغط على عبارة ‏«تصحيح الأخطاء اللاسلكي»‏ نفسها، ثم على ‏«إقران الجهاز باستخدام رمز الإقران»‏. اكتب الأرقام الستة في إشعار واعية، وتكمل واعية الباقي.';

  @override
  String get wizPairBodyPaired =>
      'سبق إقران واعية بهذا الهاتف: لا حاجة إلى أي رمز. اضغط الزر وتكمل واعية وحدها.';

  @override
  String get wizPairAction => 'متابعة';

  @override
  String get wizAgain => 'أعد تنفيذ الإعداد';

  @override
  String get setupShizukuReadyTitle => 'عبر Shizuku، وهو يعمل الآن';

  @override
  String get setupOtherWaysPlain => 'طرق أخرى لإتمام الإعداد';

  @override
  String get wizSkip => 'انتقل مباشرة إلى ‏«تصحيح الأخطاء اللاسلكي»‏';

  @override
  String get setupOtherWays => 'طرق أخرى: Shizuku أو حاسوب';

  @override
  String get wsetupEnterHere => 'اكتب الرمز هنا';

  @override
  String get wsetupCancel => 'إلغاء';

  @override
  String get wsetupAndroid10 =>
      'أندرويد 10 لا يستطيع إتمام الإعداد وحده: يحتاج إلى حاسوب، إما مباشرة (في الأسفل) أو لتشغيل Shizuku مرة واحدة.';

  @override
  String get wsetupShizukuHeading => 'أو باستخدام تطبيق Shizuku';

  @override
  String get wsetupShizukuNote =>
      'يسمح Shizuku أيضًا بمرور اللمس عبر أغطية الشاشة.';

  @override
  String get wsetupChannel => 'الإعداد لمرة واحدة';

  @override
  String get wsetupNotifTitle => 'إعداد واعية: في انتظار رمز الإقران';

  @override
  String get wsetupFoundTitle => 'وُجدت شاشة الإقران';

  @override
  String get wsetupBusyTitle => 'إعداد واعية';

  @override
  String get wsetupDoneTitle => 'اكتمل الإعداد';

  @override
  String get wsetupDoneBody =>
      'تستطيع واعية الآن كتم الصوت الأصلي. يمكنك إيقاف ‏«تصحيح الأخطاء اللاسلكي»‏.';

  @override
  String get wsetupDoneHelperBody =>
      'تم. هذا الهاتف لا يسمح للتطبيقات بالاحتفاظ بهذه الأذونات، لذلك يتولى مساعد واعية كتم الصوت الأصلي. يتوقف المساعد عند إعادة تشغيل الهاتف وعند تحديث واعية. عند فتح واعية بعد ذلك، تشغّله من جديد تلقائيًا إن كان ‏«تصحيح الأخطاء اللاسلكي»‏ مفعّلًا؛ وإلا فتعرض زرًّا لذلك.';

  @override
  String get helperMissingTitle => 'مساعد واعية متوقف';

  @override
  String get helperMissingBody =>
      'هذا الهاتف لا يحتفظ بأذونات واعية، لذلك تستعمل واعية مساعدها. يتوقف المساعد عند إعادة تشغيل الهاتف وعند تحديث واعية. اتصل بشبكة Wi-Fi، وفعّل ‏«تصحيح الأخطاء اللاسلكي»‏ في ‏«خيارات المطور»‏، ثم اضغط ‏«تشغيل مساعد واعية»‏.';

  @override
  String get helperChannel => 'مساعد واعية';

  @override
  String get helperStarting => 'جارٍ تشغيل المساعد…';

  @override
  String get helperModeNote =>
      'هذا الهاتف لا يسمح للتطبيقات بالاحتفاظ بهذه الأذونات، لذلك يتولى مساعد واعية العمل. يتوقف عند إعادة تشغيل الهاتف وعند تحديث واعية. عند فتح واعية بعد ذلك، تشغّله من جديد تلقائيًا إن كان ‏«تصحيح الأخطاء اللاسلكي»‏ مفعّلًا؛ وإلا فتعرض زرًّا لذلك.';

  @override
  String get helperTipXiaomi =>
      'اختياري، للاحتفاظ بالأذونات نهائيًا (دون مساعد بعد إعادة التشغيل): فعّل في ‏«خيارات المطور»‏ ‏«تصحيح أخطاء USB (إعدادات الأمان)»‏ (يطلب تسجيل الدخول إلى حساب شاومي)، ثم أعد الإعداد.';

  @override
  String get helperTipColoros =>
      'اختياري، للاحتفاظ بالأذونات نهائيًا (دون مساعد بعد إعادة التشغيل): فعّل في ‏«خيارات المطور»‏ ‏«تعطيل مراقبة الأذونات»‏ (في أحدث الإصدارات ‏«تعطيل تحسين النظام»‏؛ وقد لا يظهر إلا إذا كانت لغة الهاتف الإنجليزية: Disable permission monitoring أو Disable system optimization)، ثم أعد الإعداد.';

  @override
  String get stateOnHelperMissing =>
      'الصوت الأصلي لم يُكتم، ولذلك تسمع الموسيقى مع الصوت المُصفّى: مساعد واعية متوقف. اتصل بشبكة Wi-Fi، وفعّل ‏«تصحيح الأخطاء اللاسلكي»‏، ثم اضغط ‏«تشغيل مساعد واعية»‏.';

  @override
  String get setupRefusedTryWireless =>
      'أو استعمل ‏«الإعداد على هذا الهاتف»‏ في هذه الصفحة: يعمل مساعد واعية حينها دون ذلك الخيار.';

  @override
  String get helperStartAnywayTitle => 'مساعد واعية متوقف';

  @override
  String get helperStartAnywayBody =>
      'من دونه ستسمع الموسيقى مع الصوت المُصفّى. شغّل المساعد أولًا (يجب أن يكون ‏«تصحيح الأخطاء اللاسلكي»‏ مفعّلًا)، أو ابدأ التصفية على أي حال.';

  @override
  String get wsetupFailedTitle => 'لم يكتمل الإعداد';

  @override
  String get wsetupPairing => 'جارٍ الإقران…';

  @override
  String get wsetupConnecting => 'جارٍ الاتصال ومنح الأذونات…';

  @override
  String get wsetupNeedWifi =>
      'اتصل بشبكة Wi‑Fi أولًا (لا يلزم الإنترنت): ‏«تصحيح الأخطاء اللاسلكي»‏ لا يعمل إلا عبر Wi‑Fi.';

  @override
  String get wsetupNeedWirelessDebugging =>
      'في ‏«خيارات المطور»‏، فعّل ‏«تصحيح الأخطاء اللاسلكي»‏، ثم اضغط على اسمه ثم على ‏«إقران الجهاز باستخدام رمز الإقران»‏.';

  @override
  String get wsetupOpenDialog =>
      'في ‏«تصحيح الأخطاء اللاسلكي»‏، اضغط ‏«إقران الجهاز باستخدام رمز الإقران»‏. اترك الرمز ظاهرًا على الشاشة واضغط ‏«أدخل الرمز»‏ هنا.';

  @override
  String get wsetupEnterCodeBody =>
      'اضغط ‏«أدخل الرمز»‏ واكتب الرمز المكوّن من 6 أرقام الظاهر في الإعدادات.';

  @override
  String get wsetupCodeWaiting =>
      'وصل الرمز. في انتظار شاشة ‏«إقران الجهاز باستخدام رمز الإقران»‏: اتركها مفتوحة.';

  @override
  String get wsetupWrongCode =>
      'لم يُقبل هذا الرمز. تحقّق من الأرقام الستة الظاهرة على الشاشة وأدخلها مرة أخرى. إذا أُغلقت شاشة الإقران فافتحها من جديد، فالرمز يتغيّر.';

  @override
  String get wsetupPairingFailed =>
      'لم ينجح الإقران. أغلق شاشة الإقران، وافتح ‏«إقران الجهاز باستخدام رمز الإقران»‏ مرة أخرى وأدخل الرمز الجديد.';

  @override
  String get wsetupWaitingConnect =>
      'اكتمل الإقران. أبقِ ‏«تصحيح الأخطاء اللاسلكي»‏ مفعّلًا: واعية تتصل الآن.';

  @override
  String get wsetupNotPaired =>
      'لم يعد هذا الهاتف يعرف واعية (أُزيل الإقران أو انتهت مدته). افتح ‏«إقران الجهاز باستخدام رمز الإقران»‏ وأدخل الرمز.';

  @override
  String get wsetupConnectFailed =>
      'تعذّر الاتصال بـ ‏«تصحيح الأخطاء اللاسلكي»‏. أوقفه ثم فعّله مرة أخرى، وستعيد واعية المحاولة وحدها.';

  @override
  String get wsetupGrantFailed =>
      'اتصلت واعية، لكن الأذونات ما زالت ناقصة. استخدم Shizuku أو حاسوبًا (في الأسفل).';

  @override
  String get wsetupTimeout =>
      'توقّف الإعداد بعد 10 دقائق دون أن يكتمل. يمكنك المحاولة مرة أخرى.';

  @override
  String get wsetupCodeUnreadable => 'اكتب الأرقام الستة لرمز الإقران.';

  @override
  String get wsetupCodeHint => 'رمز من 6 أرقام';

  @override
  String get wsetupEnterCode => 'أدخل الرمز';

  @override
  String wsetupDetail(String details) {
    return 'التفاصيل: $details';
  }

  @override
  String get wsetupErrTimeout => 'لم يأتِ رد في الوقت المحدد';

  @override
  String get wsetupErrRefused => 'رُفض الاتصال';

  @override
  String get wsetupDevOff =>
      '‏«خيارات المطور»‏ غير مفعّلة. في صفحة ‏«حول الهاتف»‏، اضغط على ‏«رقم الإصدار»‏ 7 مرات، ثم ارجع إلى هنا.';

  @override
  String get wsetupOpenAbout => 'حول الهاتف';

  @override
  String get wsetupNotifOff =>
      'إشعارات واعية متوقفة، فلا يمكن كتابة الرمز في إشعار. استخدم تقسيم الشاشة (الإعدادات في نصف وواعية في النصف الآخر) واضغط ‏«اكتب الرمز هنا»‏.';

  @override
  String get wsetupCodeDialogTitle => 'رمز الإقران';

  @override
  String get wsetupCodeDialogBody =>
      'مع تقسيم الشاشة فقط (الإعدادات في نصف وواعية في النصف الآخر): الخروج من الإعدادات يُغلق شاشة الإقران فيتوقف رمزها عن العمل. اكتب الرمز المكوّن من 6 أرقام الظاهر تحت ‏«إقران الجهاز باستخدام رمز الإقران»‏.';

  @override
  String get wsetupCodeOk => 'إقران';

  @override
  String get blurStrictTitle => 'مدى التأكد قبل إظهار رجل';

  @override
  String blurStrictValue(String level) {
    return 'مدى التأكد قبل إظهار رجل: $level';
  }

  @override
  String get blurStrict0 => 'صارم: فقط من يكاد التطبيق يجزم أنه رجل';

  @override
  String get blurStrict1 => 'متوازن: يظهر نحو ضعف عدد الرجال';

  @override
  String get blurStrict2 => 'متساهل: رجال أكثر قليلًا من المتوازن';

  @override
  String get blurStrict0Short => 'صارم';

  @override
  String get blurStrict1Short => 'متوازن';

  @override
  String get blurStrict2Short => 'متساهل';

  @override
  String get blurStrictHelp =>
      'لا يظهر الشخص إلا إذا تأكد التطبيق أنه رجل، ويُموَّه كل من سواه. في الوضع الصارم يظهر نحو 7 رجال من كل 100، وفي المتوازن نحو 14، وفي المتساهل نحو 16. ومع ذلك تفوت بعض النساء، وكل درجة أقل صرامة تُفوّت نحو امرأة إضافية من كل 100.';

  @override
  String get blurMenTitle => 'تمويه صور الرجال';

  @override
  String get blurMenBody =>
      'يغطّي الجسم كله. وإن لم يتأكّد التطبيق أن الشخص امرأة، غطّاه أيضًا.';

  @override
  String get blurTargetTitle => 'من يُموَّه';

  @override
  String blurTargetValue(String who) {
    return 'من يُموَّه: $who';
  }

  @override
  String get blurTargetWomen => 'النساء';

  @override
  String get blurTargetMen => 'الرجال';

  @override
  String get blurTargetHelp =>
      'اختيارك أنت، أيًّا كان جوابك عن نفسك في البداية.';

  @override
  String get blurStrictTitleMen => 'مدى التأكد قبل إظهار امرأة';

  @override
  String blurStrictValueMen(String level) {
    return 'مدى التأكد قبل إظهار امرأة: $level';
  }

  @override
  String get blurStrict0Men => 'صارم: فقط من يكاد التطبيق يجزم أنها امرأة';

  @override
  String get blurStrict1Men => 'متوازن: تظهر نساء أكثر دون تغطية';

  @override
  String get blurStrict2Men => 'متساهل: نساء أكثر بقليل من المتوازن';

  @override
  String get blurStrictHelpMen =>
      'لا يظهر الشخص إلا إذا تأكد التطبيق أنها امرأة، ويُموَّه كل من سواها. ومع ذلك يفوت بعض الرجال، ويزدادون قليلًا مع كل درجة أقل صرامة.';

  @override
  String get blurStrengthTitle => 'قوة التمويه';

  @override
  String blurStrengthValue(String level) {
    return 'قوة التمويه: $level';
  }

  @override
  String get blurStrength0 => 'كاملة: لا يظهر شيء';

  @override
  String get blurStrength1 => 'قوية';

  @override
  String get blurStrength2 => 'متوسطة';

  @override
  String get blurStrength3 => 'خفيفة: تظهر الأشكال قليلًا';

  @override
  String get blurStrength0Short => 'كاملة';

  @override
  String get blurStrength1Short => 'قوية';

  @override
  String get blurStrength2Short => 'متوسطة';

  @override
  String get blurStrength3Short => 'خفيفة';

  @override
  String get blurStrengthHelp =>
      'للأشخاص فقط: الصور غير المحتشمة والمناطق التي تغطيها بنفسك تبقى مخفية تمامًا دائمًا. وفي بعض الهواتف يبقى الغطاء مخفيًا تمامًا مهما اخترت.';

  @override
  String get stateOnNotMuted =>
      'الصوت الأصلي لم يُكتم بعد، ولذلك تسمع الموسيقى مع الصوت المُصفّى. أكمل الإعداد لمرة واحدة في صفحة «الإعداد».';

  @override
  String get stateOnMuteFailing =>
      'لا تستطيع واعية كتم الصوت الأصلي للتطبيق الذي يعمل الآن، ولذلك قد تُسمع الموسيقى. أوقف التصفية ثم شغّلها. وإن استمر ذلك فأرسل تقرير التشخيص (الإعدادات).';

  @override
  String get stateTooSlow =>
      'هذا الهاتف أبطأ من أن يصفّي الصوت مباشرة، ولذلك يتقطّع الصوت. خيار «فتح رابط» في صفحة «الروابط» يعمل: فهو يصفّي الفيديو قبل تشغيله.';

  @override
  String get stateMonoNote =>
      'الصوت أحادي (مونو) ليتمكن هذا الهاتف من المتابعة.';

  @override
  String stateBlockedSilenced(String apps) {
    return 'كُتم لعدم السماح بالتصفية: $apps.';
  }

  @override
  String stateBlockedUnfiltered(String apps) {
    return 'يُسمع دون تصفية لعدم السماح بها: $apps.';
  }

  @override
  String get stateCaptureFailed =>
      'لم يُعطِ أندرويد واعية صوت التطبيقات الأخرى. اضغط الزر للتشغيل من جديد.';

  @override
  String get stateCaptureCancelled =>
      'أُلغي التشغيل عند سؤال أندرويد عن مشاركة الشاشة. لتستقبل واعية الصوت، اختر «بدء» هناك. لا يُسجَّل شيء ولا يُرسَل.';

  @override
  String get startNoSetupTitle => 'ستبقى الموسيقى مسموعة';

  @override
  String get startNoSetupBody =>
      'الإعداد لمرة واحدة لم يكتمل بعد. بدونه لا تستطيع واعية كتم الصوت الأصلي، فتسمع الموسيقى والصوت المُصفّى معًا.\n\nخيار «فتح رابط» يعمل دون أي إعداد.';

  @override
  String get startNoSetupSetup => 'أكمل الإعداد';

  @override
  String get startNoSetupAnyway => 'شغّل على أي حال';

  @override
  String get diagButton => 'مشكلة؟ تقرير التشخيص';

  @override
  String get diagTitle => 'تقرير التشخيص';

  @override
  String get diagNote =>
      'ما تراه واعية على هذا الهاتف. انسخه أو شاركه مع من يساعدك. لا ترسله واعية من تلقاء نفسها: أنت تختار من يستلمه.';

  @override
  String get notifStoppedTitle => 'توقفت واعية';

  @override
  String get notifStoppedText => 'الصوت لم يعد يُصفّى. اضغط للتشغيل من جديد.';

  @override
  String get wsetupGuide => 'الخطوات بالصور';

  @override
  String get navFilter => 'التصفية';

  @override
  String get navScreen => 'الشاشة';

  @override
  String get navLinks => 'الروابط';

  @override
  String get navSetup => 'الإعداد';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get setupDoneTitle => 'اكتمل الإعداد';

  @override
  String get setupDoneBody =>
      'تستطيع واعية كتم الصوت الأصلي للتطبيقات الأخرى. لا تُعِده إلا إذا تغيّر شيء (أُلغي الإعداد، أو قالت واعية إنه ناقص).';

  @override
  String get setupRedo => 'إظهار الإعداد من جديد';

  @override
  String get setupGo => 'الذهاب إلى الإعداد';

  @override
  String get helperTitle => 'اللمس عبر المناطق المموّهة';

  @override
  String get helperBodyOff =>
      'دون مساعدة، يمنع الغطاء اللمس تحته. يرسم مساعد واعية الأغطية بحيث يمرّ اللمس من خلالها. فعّل ‏«تصحيح الأخطاء اللاسلكي»‏ (يلزم Wi‑Fi) واضغط الزر؛ في المرة الأولى تُقرن الهاتف مرة واحدة كما في الإعداد. بعد إعادة تشغيل الهاتف اضغطه من جديد.';

  @override
  String get helperStart => 'تشغيل مساعد واعية';

  @override
  String get helperOn =>
      'مساعد واعية يرسم التمويه: تمرّ اللمسات من خلاله. يتوقف عند إعادة تشغيل الهاتف أو عند إيقاف «تصحيح أخطاء USB» (وهو مفتاح منفصل في خيارات المطور)؛ اضغط الزر من جديد حينها.';

  @override
  String get helperShizukuOn => 'Shizuku يرسم الأغطية: يمرّ اللمس من خلالها.';

  @override
  String get helperOrShizuku => 'أو باستخدام Shizuku:';

  @override
  String get filterOptionsTitle => 'خيارات التصفية';

  @override
  String get settingsGeneralTitle => 'عام';

  @override
  String get simpleTitle => 'الوضع البسيط (تجريبي): دون خيارات المطور';

  @override
  String get simpleBody =>
      'للهواتف التي يصعب فيها الإعداد أدناه. أثناء التصفية تكتم واعية صوت الوسائط في الهاتف، وتُشغّل الصوت المُصفّى على قناة صوت أخرى. أزرار الصوت تضبط صوت واعية. يسأل أندرويد عن مشاركة الشاشة عند كل تشغيل. ويعود صوت الوسائط عند إيقاف التصفية.';

  @override
  String get simpleSwitch => 'استخدام الوضع البسيط';

  @override
  String simpleChannelTitle(String channel) {
    return 'قناة الصوت: $channel';
  }

  @override
  String get simpleChannelAlarm => 'المنبّه';

  @override
  String get simpleChannelNotification => 'الإشعارات';

  @override
  String get simpleChannelHelp =>
      'إن لم تسمع شيئًا، أو خرج الصوت من سمّاعة الهاتف والسمّاعات موصولة، فجرّب القناة الأخرى. قناة الإشعارات صامتة ما دام الهاتف على الاهتزاز أو «عدم الإزعاج».';

  @override
  String get simpleTestNote =>
      'هذا وضع تجريبي. بعد تجربته (السمّاعة، سمّاعات الأذن، البلوتوث)، أرسل من فضلك تقرير التشخيص من «الإعدادات».';

  @override
  String get simpleOnDetail =>
      'الوضع البسيط (تجريبي): صوت الوسائط مكتوم أثناء التصفية.';

  @override
  String get worshipPrayerFajr => 'الفجر';

  @override
  String get worshipPrayerSunrise => 'الشروق';

  @override
  String get worshipPrayerDhuhr => 'الظهر';

  @override
  String get worshipPrayerAsr => 'العصر';

  @override
  String get worshipPrayerMaghrib => 'المغرب';

  @override
  String get worshipPrayerIsha => 'العشاء';

  @override
  String get worshipEndSilent => 'إنهاء الصمت الآن';

  @override
  String get worshipUnmute => 'إلغاء الكتم الآن';

  @override
  String get worshipSmsDefault =>
      'حان وقت الصلاة، فلا أستطيع الرد الآن. سأعاود الاتصال بك.';

  @override
  String get updateTitle => 'تحديثات التطبيق';

  @override
  String get updateAuto => 'ابحث عن إصدار جديد مرة في اليوم';

  @override
  String get updateAutoBody =>
      'تسأل واعية موقع waaiya.mssid.org هل يوجد إصدار أحدث، ولا ترسل شيئًا غير ذلك. ولا يُنزَّل شيء حتى تضغط «حدِّث الآن».';

  @override
  String get updateCheck => 'ابحث الآن';

  @override
  String get updateChecking => 'جارٍ البحث…';

  @override
  String updateNone(String version) {
    return 'لديك أحدث إصدار ($version).';
  }

  @override
  String updateAvailable(String latest, String current) {
    return 'الإصدار $latest من واعية متاح. لديك $current.';
  }

  @override
  String updateSizePatch(String size, String full) {
    return 'التنزيل: $size، التغييرات فقط (التطبيق كاملًا $full).';
  }

  @override
  String updateSizeFull(String size) {
    return 'التنزيل: $size.';
  }

  @override
  String get updateNow => 'حدِّث الآن';

  @override
  String updateDownloading(String progress) {
    return 'جارٍ التنزيل: $progress';
  }

  @override
  String get updatePreparing => 'جارٍ تجهيز التحديث…';

  @override
  String get updateInstalling => 'أكِّد التثبيت في الشاشة التي يعرضها أندرويد.';

  @override
  String get updateStopsFilter =>
      'التثبيت يوقف التصفية. شغّلها مجددًا بعد التحديث.';

  @override
  String get updatePermission =>
      'اسمح لواعية بتثبيت تحديثاتها، ثم اضغط «حدِّث الآن» مرة أخرى.';

  @override
  String get updateFailed =>
      'تعذّر إكمال التحديث. حاول لاحقًا، أو نزّله من الموقع.';

  @override
  String get updateOpenPage => 'افتح صفحة التنزيل';

  @override
  String get updateCheckFailed => 'تعذّر البحث الآن. حاول لاحقًا.';

  @override
  String get moveOldTitle => 'انتقلت واعية';

  @override
  String get moveOldBody =>
      'صارت واعية تأتي في تطبيق جديد على أندرويد (واعية نفسها باسم جديد)، ولن تصل تحديثات أخرى لهذا التطبيق. ثبّت الجديد: تنتقل إليه إعداداتك. ثم أتمّ إعداده لمرة واحدة واحذف هذا.';

  @override
  String get moveOldInstalled =>
      'ثُبّتت واعية الجديدة. افتحها: تأخذ إعداداتك. أتمّ إعدادها لمرة واحدة، ثم احذف هذه القديمة كي لا يعمل التطبيقان معًا.';

  @override
  String get moveInstall => 'ثبّت واعية الجديدة';

  @override
  String get moveOpenNew => 'افتح واعية الجديدة';

  @override
  String get moveRemoveThis => 'احذف واعية القديمة هذه';

  @override
  String get moveNewTitle => 'ما زالت واعية القديمة مثبّتة';

  @override
  String get moveNewBody =>
      'ما زالت واعية القديمة (من قبل الإصدار 0.2.15) على هذا الهاتف. احذفها كي لا يعمل التطبيقان معًا.';

  @override
  String get moveNewImported => 'نُقلت إعداداتك منها.';

  @override
  String get moveRemoveOld => 'احذف واعية القديمة';

  @override
  String get captionsCardTitle => 'كتابة الكلام مباشرة';

  @override
  String get captionsCardBody =>
      'يكتب على الشاشة ما يُقال بالعربية في الخطبة أو الدرس، للصمّ وضعاف السمع. يعمل على الهاتف دون إنترنت.';

  @override
  String get captionsCardOpen => 'افتح الكتابة المباشرة';

  @override
  String get desktopPreview =>
      'معاينة: محرك التصفية غير موصول بهذا الحاسوب بعد. الزر يعرض فقط كيف سيعمل التطبيق.';

  @override
  String actionFailed(String details) {
    return 'تعذّر ذلك: $details';
  }

  @override
  String get stateOnDetailNoDelay => 'تُصفّى أصوات تطبيقاتك.';

  @override
  String get engineErrorNoPactl =>
      'لم يُعثر على أدوات الصوت (pactl). تحتاج واعية إلى PulseAudio، أو PipeWire مع pipewire-pulse.';

  @override
  String get engineErrorNoSoundServer =>
      'خادم الصوت لا يعمل (PulseAudio أو PipeWire).';

  @override
  String get engineErrorNoSystemd =>
      'لا توجد في هذا النظام جلسة systemd للمستخدم، وهي التي تشغّل التصفية في الخلفية.';

  @override
  String get engineErrorNoOutput => 'لم يُعثر على مكبّرات صوت أو سماعات.';

  @override
  String engineErrorInstallFailed(String details) {
    return 'تعذّر تثبيت التصفية. التفاصيل:\n$details';
  }

  @override
  String engineErrorStartFailed(String details) {
    return 'لم تبدأ التصفية. التفاصيل:\n$details';
  }

  @override
  String engineErrorServiceFailed(String details) {
    return 'توقّفت التصفية بسبب خطأ. التفاصيل:\n$details';
  }

  @override
  String get autostartTitle => 'التشغيل عند تسجيل الدخول';

  @override
  String get autostartBody => 'تصفية الصوت فور تسجيل الدخول.';

  @override
  String get blurBodyDesktop =>
      'يغطّي الأشخاص والصور على الشاشة، فوق كل النوافذ، ما دامت واعية مفتوحة (سواء كانت تصفية الصوت تعمل أم لا). يعمل على هذا الحاسوب، ولا يُرسَل شيء إلى أي مكان. إغلاق نافذة واعية يوقف التمويه.';

  @override
  String get blurFailBodyDesktop =>
      'مفعّل: تُغطّى الشاشة كلها إذا كان الحاسوب أبطأ من اللازم أو تعطّل التمويه، وتبقى النقرات تصل إلى النوافذ تحته. معطّل: تبقى الشاشة ظاهرة مع شريط أحمر في أعلاها.';

  @override
  String get blurStatusOnVisibleDesktop =>
      'التمويه يعمل. يظهر التمويه في التقاط الشاشة على هذا الحاسوب، لذا تبقى المنطقة المموّهة مموّهة حتى يتغيّر المشهد.';

  @override
  String blurStatusNoOverlayDesktop(String details) {
    return 'لا يستطيع التمويه الظهور فوق النوافذ الأخرى في سطح المكتب هذا. التفاصيل:\n$details';
  }

  @override
  String get blurStatusShareDialog =>
      'اختر شاشتك في نافذة مشاركة الشاشة واسمح بها. تسأل واعية مرة واحدة فقط، وتبقى الصورة على هذا الحاسوب.';

  @override
  String blurStatusExited(String details) {
    return 'توقّف التمويه على نحو غير متوقّع. أطفئ أحد خيارات التمويه ثم شغّله لتجرّب من جديد. التفاصيل:\n$details';
  }

  @override
  String get engineDetectorFailed =>
      'لم يُحمَّل كاشف غناء النساء، لذا تُكتم الأصوات ما دام هذا الخيار مفعّلًا.';

  @override
  String get blurStatusUncovered =>
      'إحدى الشاشات لا يغطّيها التمويه: لم تُشارَك معه، أو وُصلت لاحقًا. أطفئ أحد خيارات التمويه ثم شغّله، واختر كل الشاشات في نافذة مشاركة الشاشة.';

  @override
  String get blurStatusModelsMissingDesktop =>
      'نماذج التمويه غير موجودة في هذا التثبيت، لذا لا يستطيع تغطية شيء، ويبقى شريط أحمر في أعلى الشاشة. أعد تثبيت واعية.';

  @override
  String get diagNoteDesktop =>
      'ما تراه واعية على هذا الحاسوب. انسخه وأعطه لمن يساعدك. لا ترسله واعية من تلقاء نفسها: أنت تختار من يستلمه.';

  @override
  String get settingHoldSilenceBodyDesktop =>
      'مستحسن. إذا توقفت التصفية من تلقاء نفسها (بسبب خطأ، لا بفعلك)، تبقى التطبيقات الأخرى صامتة حتى تشغّلها من جديد أو تضغط «إيقاف»، بدل أن تُسمع الموسيقى دون تصفية.';

  @override
  String get settingStereoBodyDesktop =>
      'مُطفأ: صوت أحادي (مونو)، يُثقل الحاسوب أقل. مُشغَّل: يُبقي جهتَي اليمين واليسار منفصلتين. وإن كان الحاسوب أبطأ من أن يعالج الستيريو، يعود إلى المونو من تلقاء نفسه.';

  @override
  String get linkEntryBodyDesktop =>
      'الصق رابطًا من يوتيوب أو تيك توك أو إنستغرام لتشاهده والتصفية تعمل، أو لتحفظه بلا موسيقى.';

  @override
  String get linkEntryBodyWatch =>
      'الصق رابطًا من يوتيوب أو تيك توك أو إنستغرام لتشاهده في متصفحك والتصفية تعمل.';

  @override
  String get linkWatchNoteDesktop =>
      'يُفتح في متصفحك. تبدأ واعية التصفية أولًا، فتُزال الموسيقى هناك أيضًا.';

  @override
  String get linkFilterFailed =>
      'لم تبدأ التصفية، فلم يُفتح الرابط. شغّلها من صفحة التصفية ثم حاول مرة أخرى.';

  @override
  String get linkSavedVideoDesktop => 'في مجلد الفيديو: Waaiya';

  @override
  String get linkSavedAudioDesktop => 'في مجلد الموسيقى: Waaiya';

  @override
  String get linkShowInFolder => 'إظهار في المجلد';

  @override
  String get linkSingingNote => 'يُكتم غناء النساء أيضًا، كما في إعداداتك.';

  @override
  String get singingKeepTitle => 'إبقاء أصوات الغناء (تجريبي)';

  @override
  String get singingKeepBody =>
      'تُزال الآلات الموسيقية وتبقى أصوات الغناء، فالمحاضرة التي تحتها نشيد يبقى معها صوت النشيد أيضًا؛ وقبول ذلك من عدمه راجع إليك.';

  @override
  String get singingKeepNoModel =>
      'هذه النسخة بلا نموذج الغناء، لذا يبقى الصوت صامتًا ما دام هذا الخيار مفعّلًا. أطفئه.';

  @override
  String get fixFilterAppsTitle => 'تطبيقات تُسمع بلا تصفية';

  @override
  String get fixFilterAppsBody =>
      'التطبيقات التي تختارها هنا تُسمع كما هي: بلا تصفية وبلا إسكات. مثلًا: تطبيق مكالمات الفيديو، حتى لا يتأخّر الصوت في المكالمات.';

  @override
  String get fixAddApp => 'إضافة تطبيق';

  @override
  String fixRemoveApp(Object app) {
    return 'إزالة $app';
  }

  @override
  String get fixNoApps => 'لم يُختر أي تطبيق.';

  @override
  String get fixPickTitle => 'اختر تطبيقًا';

  @override
  String get fixPickEmpty => 'لم يُعثر على تطبيق آخر.';

  @override
  String get fixPickPlayingDesktop =>
      'التطبيقات التي تُشغّل صوتًا الآن، والتي اختيرت من قبل.';

  @override
  String get fixCancel => 'إلغاء';

  @override
  String get fixBlurAppsTitle => 'تطبيقات بلا تمويه';

  @override
  String get fixBlurAppsBody =>
      'لا تغطية ما دام أحد هذه التطبيقات يملأ الشاشة، مثل تطبيق الخرائط أو تطبيق البنك. وتعود التغطية فور مغادرته، أو كلما لم تتيقّن واعية من التطبيق الظاهر.';

  @override
  String get fixBlurAppsNeedsSetup =>
      'يحتاج الإعداد لمرة واحدة: من دونه لا تعرف واعية أي تطبيق على الشاشة، فيبقى التمويه في كل مكان.';

  @override
  String get fixBlurAppsHelperMode =>
      'مساعد واعية لا يعمل، فلا يمكن معرفة التطبيق الظاهر على الشاشة. يبقى التمويه في كل مكان حتى يُشغَّل المساعد من جديد من صفحة الإعداد.';

  @override
  String get fixHandTitle => 'تغطية جزء باليد';

  @override
  String get fixHandBody =>
      'أثناء عمل التمويه يمكنك تغطية جزء من الشاشة بنفسك، مثل صورة فاتت التمويه: اضغط «تغطية جزء» واسحب إصبعك فوقها. تبقى مغطّاة حتى تزيلها أو يتوقف التمويه.';

  @override
  String get fixHandNotRunning =>
      'متاح أثناء عمل التمويه: التصفية تعمل وأحد خيارات التمويه مفعّل.';

  @override
  String get fixCoverArea => 'تغطية جزء';

  @override
  String fixRemoveCovers(Object count) {
    return 'إزالة التغطية اليدوية ($count)';
  }

  @override
  String get fixNoteTitle => 'تسجيل خطأ';

  @override
  String get fixNoteBody =>
      'حين تخطئ واعية، اضغط على ما حدث، مثل «مرّت موسيقى». تحفظ الملاحظة الوقت والتطبيق والإعدادات، لتساعد على معرفة السبب. وتبقى على هذا الجهاز ولا تُرسَل أبدًا.';

  @override
  String get fixMissedSound => 'مرّت موسيقى';

  @override
  String get fixWrongSound => 'حُذف صوت خطأً';

  @override
  String get fixMissedScreen => 'بقي شيء دون تغطية';

  @override
  String get fixWrongScreen => 'غُطّي خطأً';

  @override
  String fixNoted(Object count) {
    return 'سُجّلت الملاحظة (عدد الملاحظات على هذا الجهاز: $count).';
  }

  @override
  String fixNotesCount(Object count) {
    return 'الملاحظات على هذا الجهاز: $count';
  }

  @override
  String get fixNotesShow => 'عرض الملاحظات';

  @override
  String get fixNotesDelete => 'حذف الملاحظات';

  @override
  String get fixNotesDeleteAsk => 'حذف كل الملاحظات؟ لا يمكن التراجع عن ذلك.';

  @override
  String get fixNotesTitle => 'ملاحظات الأخطاء';

  @override
  String get worshipTitle => 'أوقات الصلاة';

  @override
  String get worshipBody =>
      'اختياري. تُحسب على هذا الهاتف من المكان الذي تختاره، ولا يُرسَل شيء.';

  @override
  String worshipPlace(Object place) {
    return 'المكان: $place';
  }

  @override
  String get worshipPlaceNone => 'المكان: لم يُختر بعد';

  @override
  String get worshipChoose => 'اختيار';

  @override
  String get worshipPlaceSearch => 'ابحث عن مدينة';

  @override
  String get worshipPlaceNoMatch =>
      'لم يُعثر على مدينة بهذا الاسم. يمكنك إدخال الإحداثيات بدلًا من ذلك.';

  @override
  String get worshipPlaceCustom => 'إدخال الإحداثيات';

  @override
  String get worshipLat => 'خط العرض (شمال +، جنوب −)';

  @override
  String get worshipLon => 'خط الطول (شرق +، غرب −)';

  @override
  String get worshipZone => 'المنطقة الزمنية، مثل Africa/Cairo';

  @override
  String get worshipCustomInvalid => 'تحقّق من الأرقام ومن المنطقة الزمنية.';

  @override
  String get worshipPlaceInvalid =>
      'لا يمكن استخدام هذا المكان. اختره من جديد.';

  @override
  String worshipMethod(Object method) {
    return 'طريقة الحساب: $method';
  }

  @override
  String get worshipMethodTitle => 'طريقة الحساب';

  @override
  String get worshipMethodNote =>
      'اختيرت حسب بلد المدينة. اختر ما يتبعه مسجدك.';

  @override
  String worshipAsr(Object rule) {
    return 'العصر: $rule';
  }

  @override
  String get worshipAsrTitle => 'وقت العصر';

  @override
  String get worshipAsrStandard => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get worshipAsrHanafi => 'الحنفي';

  @override
  String get worshipMethodMwl => 'رابطة العالم الإسلامي';

  @override
  String get worshipMethodIsna => 'الجمعية الإسلامية لأمريكا الشمالية (ISNA)';

  @override
  String get worshipMethodEgypt => 'الهيئة المصرية العامة للمساحة';

  @override
  String get worshipMethodUmmAlQura => 'أم القرى، مكة المكرمة';

  @override
  String get worshipMethodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get worshipMethodTehran => 'معهد الجيوفيزياء، جامعة طهران';

  @override
  String get worshipMethodGulf => 'منطقة الخليج';

  @override
  String get worshipMethodKuwait => 'الكويت';

  @override
  String get worshipMethodQatar => 'قطر';

  @override
  String get worshipMethodSingapore => 'سنغافورة (المجلس الإسلامي MUIS)';

  @override
  String get worshipMethodTurkey => 'تركيا (رئاسة الشؤون الدينية)';

  @override
  String get worshipMethodFrance => 'فرنسا (اتحاد المنظمات الإسلامية، 12°)';

  @override
  String get worshipMethodMorocco => 'المغرب (وزارة الأوقاف)';

  @override
  String get worshipMethodIndonesia => 'إندونيسيا (وزارة الشؤون الدينية)';

  @override
  String get worshipMethodMalaysia => 'ماليزيا (JAKIM)';

  @override
  String get worshipMethodDubai => 'دبي';

  @override
  String get worshipToday => 'اليوم';

  @override
  String get worshipNoTimes =>
      'لا أوقات صلاة هنا اليوم: الشمس لا تشرق أو لا تغرب.';

  @override
  String get worshipSilentTitle => 'صامت في أوقات الصلاة';

  @override
  String get worshipSilentBody =>
      'عند كل وقت صلاة يصبح الهاتف صامتًا («عدم الإزعاج») للدقائق المحدّدة أدناه، ثم يعود كما كان. مثلًا: من الظهر الساعة 12:00 حتى 12:20.';

  @override
  String worshipSilentMinutes(Object minutes) {
    return 'مدة الصمت بالدقائق: $minutes';
  }

  @override
  String get worshipMuteTitle => 'كتم الوسائط عند الأذان';

  @override
  String get worshipMuteBody =>
      'عند وقت كل صلاة، يُكتم صوت الوسائط (الفيديو والصوتيات والألعاب) للمدة أدناه. ويمكن إلغاء الكتم فورًا من الإشعار.';

  @override
  String worshipMuteMinutes(Object minutes) {
    return 'مدة الكتم بالدقائق: $minutes';
  }

  @override
  String get worshipMinutesTitle => 'المدة';

  @override
  String worshipMinutesOption(Object minutes) {
    return '$minutes د';
  }

  @override
  String get worshipNeedPlace => 'اختر المكان أولًا.';

  @override
  String worshipNext(Object prayer, Object time) {
    return 'التالي: $prayer الساعة $time';
  }

  @override
  String worshipSilentNow(Object time) {
    return 'صامت حتى $time.';
  }

  @override
  String worshipMutedNow(Object time) {
    return 'الوسائط مكتومة حتى $time.';
  }

  @override
  String get worshipDndNeeded =>
      'اسمح لواعية بتغيير «عدم الإزعاج»، وإلا فلن يصير الهاتف صامتًا.';

  @override
  String get worshipAllow => 'السماح';

  @override
  String get worshipExactNeeded =>
      '«المنبّهات والتذكيرات» غير مسموحة لواعية، لذا قد يتأخر كل تغيير حتى 10 دقائق، أو أكثر أثناء سكون الهاتف.';

  @override
  String get worshipNotificationsNeeded =>
      'الإشعارات متوقفة: لن ترى متى يصير الهاتف صامتًا أو متى يعود.';

  @override
  String get worshipTonesTitle => 'نغمة رنين وصوت إشعارات بسيطان';

  @override
  String get worshipTonesBody =>
      'لا تستطيع واعية تصفية نغمة الرنين وأصوات الإشعارات، بل استبدالها فقط. اختر نغمة بسيطة بلا موسيقى:';

  @override
  String worshipToneRing(Object number) {
    return 'نغمة رنين بسيطة $number';
  }

  @override
  String worshipToneNotification(Object number) {
    return 'صوت إشعار بسيط $number';
  }

  @override
  String get worshipTonePlay => 'تشغيل';

  @override
  String get worshipToneSet => 'استخدام';

  @override
  String get worshipToneInUse => 'مستخدَمة';

  @override
  String get worshipToneDone => 'تم.';

  @override
  String get worshipTonePermission =>
      'اسمح لواعية بتعديل إعدادات النظام، ثم ارجع واضغط مرة أخرى.';

  @override
  String get worshipToneFailed =>
      'لم يسمح هذا الهاتف لواعية بتغييرها. في إعدادات الصوت، اختر نغمة اسمها «Waaiya plain».';

  @override
  String get worshipOpenSound => 'فتح إعدادات الصوت';

  @override
  String get worshipSmsTitle => 'الرد على المكالمات برسالة أثناء الصلاة';

  @override
  String get worshipSmsBody =>
      'في دقائق الصمت بعد وقت كل صلاة، يتلقى المتصل رسالة واحدة إذا تُركت مكالمته ترنّ. مرة لكل رقم في كل صلاة، ولا تُرسل أبدًا إلى الأرقام المخفية أو القصيرة.';

  @override
  String worshipSmsDelay(Object seconds) {
    return 'بعد الرنين بالثواني: $seconds';
  }

  @override
  String get worshipSmsDelayTitle => 'ثوانٍ من الرنين قبل الرسالة';

  @override
  String worshipSmsSecondsOption(Object seconds) {
    return '$seconds ث';
  }

  @override
  String worshipSmsText(Object text) {
    return 'الرسالة: $text';
  }

  @override
  String get worshipSmsTextTitle => 'رسالتك';

  @override
  String get worshipSmsTextDefault => 'استخدام الرسالة الافتراضية';

  @override
  String get worshipSmsCost =>
      'كل رد رسالة عادية من شريحتك بسعر باقتك. ولا يُرسل شيء أثناء التجوال.';

  @override
  String get worshipSmsRoaming => 'أنت في التجوال الآن: لن تُرسل رسائل.';

  @override
  String get worshipSmsLogTitle => 'الردود المرسلة (محفوظة على هذا الهاتف فقط)';

  @override
  String get worshipContinue => 'متابعة';

  @override
  String get worshipWhyDnd =>
      'لجعل الهاتف صامتًا في أوقات الصلاة، اسمح لواعية بالوصول إلى «عدم الإزعاج» في الصفحة التالية.';

  @override
  String get worshipWhyExact =>
      'للعمل في الوقت المحدد تمامًا، اسمح لواعية بضبط «المنبّهات والتذكيرات» في الصفحة التالية. وبدونه قد تتأخر التغييرات حتى 10 دقائق.';

  @override
  String get worshipWhyNotifications =>
      'اسمح بالإشعارات لترى كل تغيير وتستطيع التراجع عنه.';

  @override
  String get worshipWhyWrite =>
      'لتغيير نغمة الرنين أو صوت الإشعارات، اسمح لواعية بتعديل إعدادات النظام في الصفحة التالية.';

  @override
  String get worshipWhyPhone =>
      'لمعرفة أن مكالمة ترنّ ومعرفة رقمها، تحتاج واعية إذنَي «الهاتف» و«سجلّ المكالمات». لا يخرج شيء من الهاتف إلا ردّك.';

  @override
  String get worshipWhySms =>
      'لإرسال ردّك، تحتاج واعية إذن إرسال الرسائل. ولا ترسل إلا هذا الرد، مرة واحدة على الأكثر لكل رقم في كل صلاة.';

  @override
  String get worshipMissingDnd =>
      'لم يُسمح بالوصول إلى «عدم الإزعاج»، لذا يبقى الصمت متوقفًا.';

  @override
  String get worshipMissingPhone =>
      'لم يُسمح بإذنَي «الهاتف» و«سجلّ المكالمات»، لذا يبقى الرد بالرسائل متوقفًا.';

  @override
  String get worshipMissingSms =>
      'لم يُسمح بإرسال الرسائل، لذا يبقى الرد بالرسائل متوقفًا.';

  @override
  String get worshipTryAgain => 'حاول مرة أخرى';

  @override
  String get protectTitle => 'حماية في لحظات الضعف';

  @override
  String get protectBody =>
      'للحظة ضعف قد تريد فيها إيقاف التصفية. اختر الآن، وأنت هادئ، مدةً للانتظار: عندها لا يُوقف زرّ الإيقاف التصفيةَ فورًا، وتقرّر من جديد حين تنتهي المدة. ويمكن للوالدين أيضًا وضع رمز.';

  @override
  String protectDelay(Object value) {
    return 'الانتظار قبل الإيقاف: $value';
  }

  @override
  String get protectDelayTitle => 'الانتظار قبل الإيقاف';

  @override
  String get protectDelayBody =>
      'مثلًا مع 30 دقيقة: تضغط زرّ الإيقاف، لكن التصفية تبقى تعمل. بعد 30 دقيقة تسألك هذه الصفحة: أما زلت تريد الإيقاف؟ اضغط «أكِّد» خلال 15 دقيقة فتتوقف، وإلا فلن يتغيّر شيء. وكذلك إطفاء التغطية أو أي حماية أخرى. أما التشغيل فيسري فورًا دائمًا.';

  @override
  String get protectDelayOff => 'بلا انتظار';

  @override
  String get protectDelay1m => 'دقيقة واحدة';

  @override
  String get protectDelay5m => '5 دقائق';

  @override
  String get protectDelay15m => '15 دقيقة';

  @override
  String get protectDelay30m => '30 دقيقة';

  @override
  String get protectDelay1h => 'ساعة واحدة';

  @override
  String get protectDelay4h => '4 ساعات';

  @override
  String get protectDelay24h => '24 ساعة';

  @override
  String protectDelayOther(Object minutes) {
    return '$minutes د';
  }

  @override
  String get protectPinNone => 'الرقم السري: غير مضبوط';

  @override
  String get protectPinIsSet => 'الرقم السري: مضبوط';

  @override
  String get protectPinSet => 'ضع رمزًا';

  @override
  String get protectPinRemove => 'احذف';

  @override
  String get protectPinBody =>
      'مع الرقم السري، يُطلب أولًا قبل إيقاف التصفية أو إطفاء أي حماية. مثلًا: يضع أحد الوالدين رقمًا سريًا حتى لا يستطيع الطفل إيقاف التصفية من واعية (وما لا تستطيع منعه مذكور أدناه). ويُطلب أيضًا لتغيير مدة الانتظار أو الرقم السري نفسه.';

  @override
  String get protectPinForgot =>
      'اكتب الرقم السري في مكان آمن: إن نُسي فلا سبيل لاسترجاعه. ولا يبقى إلا مسح بيانات واعية أو إعادة تثبيتها، وهذا يمسح كل إعداداتها أيضًا.';

  @override
  String get protectPinTitle => 'أدخل الرقم السري';

  @override
  String get protectPinNewTitle => 'اختر رمزًا';

  @override
  String get protectPinChangeTitle => 'غيِّر الرقم السري';

  @override
  String get protectPinCurrent => 'الرقم السري الحالي';

  @override
  String get protectPinNew => 'الرقم السري الجديد (من 4 إلى 8 أرقام)';

  @override
  String get protectPinAgain => 'الرقم السري الجديد مرة أخرى';

  @override
  String get protectPinBad => 'استعمل من 4 إلى 8 أرقام.';

  @override
  String get protectPinDiffer => 'الرقمان السريان الجديدان غير متطابقين.';

  @override
  String protectPinWrong(Object count) {
    return 'رقم سري خاطئ. المحاولات الباقية قبل التوقّف: $count.';
  }

  @override
  String protectLocked(Object time) {
    return 'محاولات خاطئة كثيرة. حاول مرة أخرى عند $time.';
  }

  @override
  String get protectOk => 'حسنًا';

  @override
  String get protectCancel => 'إلغاء';

  @override
  String get protectCancelChange => 'ألغِ التغيير';

  @override
  String get protectConfirm => 'أكِّد';

  @override
  String protectPending(Object time, Object what) {
    return '$what: ينتظر حتى $time، ثم أكِّده في «الإعدادات».';
  }

  @override
  String protectReady(Object time, Object what) {
    return '$what: انتهى الانتظار. أما زلت تريده؟ اضغط «أكِّد» قبل $time، وإلا فلن يتغيّر شيء.';
  }

  @override
  String get protectWaitTitle => 'هذا التغيير ينتظر';

  @override
  String protectWaitBody(Object time, Object what) {
    return '$what: لن يحدث هذا الآن. عند $time، إن بقيتَ تريده، أكِّده في «الإعدادات» خلال 15 دقيقة. وإن لم تفعل شيئًا فلن يتغيّر شيء.';
  }

  @override
  String get protectWaitStart => 'ابدأ الانتظار';

  @override
  String protectAlreadyWaiting(Object time) {
    return 'ينتظر بالفعل حتى $time.';
  }

  @override
  String protectStarted(Object time) {
    return 'ينتظر حتى $time، ثم أكِّده في «الإعدادات».';
  }

  @override
  String protectTomorrow(Object time) {
    return 'غدًا عند $time';
  }

  @override
  String get protectHeldBack =>
      'ليس الآن: إعدادات الحماية تجعل هذا التغيير ينتظر، أو تطلب الرقم السري.';

  @override
  String get protectLimits =>
      'ما لا تستطيع منعه: إعادة تشغيل الهاتف (لا تعود التصفية من تلقاء نفسها)، والإيقاف الإجباري، وإلغاء التثبيت، ومسح بيانات واعية، وإعدادات أندرويد نفسها. منعُ ذلك يحتاج صلاحيات خاصة في أندرويد لا تستعملها واعية. هذه حماية من لحظة ضعف، لا من شخص مُصِرّ.';

  @override
  String get protectLimitsDesktop =>
      'ما لا تستطيع منعه: أمر waaiya في الطرفية، وإزالة واعية، وحذف مجلد إعداداتها. هذه حماية من لحظة ضعف، لا من شخص مُصِرّ.';

  @override
  String get protectLimitsWindows =>
      'ما لا تستطيع منعه: أمر waaiya-filter.exe في الطرفية، وإزالة واعية، وحذف مجلد إعداداتها. هذه حماية من لحظة ضعف، لا من شخص مُصِرّ.';

  @override
  String get protectWhatStop => 'إيقاف التصفية';

  @override
  String protectWhatOff(Object name) {
    return 'إطفاء: $name';
  }

  @override
  String protectWhatOn(Object name) {
    return 'تشغيل: $name';
  }

  @override
  String protectWhatApps(Object name) {
    return 'إضافة تطبيق إلى: $name';
  }

  @override
  String get protectWhatStrictness => 'جعل التغطية أقل صرامة';

  @override
  String get protectWhatGender => 'تغيير من يستعمل واعية';

  @override
  String get protectWhatTarget => 'تغيير من يُموَّه';

  @override
  String get protectWhatStrength => 'جعل التمويه أخف';

  @override
  String protectWhatDelay(Object value) {
    return 'تغيير الانتظار قبل الإيقاف إلى: $value';
  }

  @override
  String get protectWhatPinChange => 'تغيير الرقم السري';

  @override
  String get protectWhatPinClear => 'حذف الرقم السري';

  @override
  String get protectWhatSetting => 'تغيير إعداد';

  @override
  String get onboardBodyDesktop =>
      'تزيل واعية الآلات الموسيقية من صوت التطبيقات على هذا الحاسوب، وتُبقي الكلام وتلاوة القرآن. وتُزال أصوات الغناء أيضًا.';

  @override
  String get worshipUseLocation => 'استخدم موقعي';

  @override
  String get worshipWhyLocation =>
      'لمعرفة أوقات الصلاة حيث أنت، تقرأ واعية الموقع التقريبي لهذا الهاتف مرة واحدة، الآن. ويُحفظ على الهاتف بوصفه مكانك ولا يُرسل إلى أي جهة.';

  @override
  String get worshipLocating => 'جارٍ تحديد مكانك…';

  @override
  String get worshipLocationDenied =>
      'لم يُسمح بالموقع. يمكنك البحث عن مدينتك بدلًا من ذلك.';

  @override
  String get worshipLocationOff =>
      'الموقع مُطفأ في هذا الهاتف. شغّله ثم أعد المحاولة، أو ابحث عن مدينتك.';

  @override
  String get worshipLocationSettings => 'إعدادات الموقع';

  @override
  String get worshipLocationFailed =>
      'تعذّر تحديد موقعك. أعد المحاولة بعد قليل، أو ابحث عن مدينتك.';

  @override
  String worshipPlaceNear(Object city) {
    return 'قرب $city';
  }

  @override
  String worshipHabousNote(Object city) {
    return 'أوقات محسوبة لتطابق جداول وزارة الأوقاف والشؤون الإسلامية لمدينة $city.';
  }

  @override
  String get trayOpen => 'افتح واعية';

  @override
  String get trayQuit => 'خروج';

  @override
  String get engineErrorAutostartBlocked =>
      'ويندوز لا يسمح لواعية بالبدء عند تسجيل الدخول. فعّل واعية في الإعدادات › التطبيقات › بدء التشغيل، ثم فعّل هذا الخيار من جديد.';

  @override
  String get engineErrorAutostartPolicy =>
      'إعدادات هذا الحاسوب، التي اختارها مسؤوله، لا تسمح لواعية بالبدء عند تسجيل الدخول.';

  @override
  String get notifTextTitle => 'إظهار نص الإشعارات أثناء التصفية';

  @override
  String get notifTextBody =>
      'يُخفي أندرويد محتوى الإشعارات ما دام أي تطبيق يسجّل الشاشة كلها، والتصفية تُعدّ من ذلك. عند التفعيل: ترفع واعية هذه الحماية أثناء التصفية فقط، فتقرأ إشعاراتك. وما دامت مرفوعة، قد تُظهر مشاركة شاشة أخرى في الوقت نفسه إشعاراتك ورموزك للآخرين أيضًا.';

  @override
  String get notifTextNextStart =>
      'أوقف التصفية ثم شغّلها من جديد ليسري هذا التغيير.';

  @override
  String get notifTextRefused =>
      'رفض هذا الهاتف التغيير. فعّل بنفسك «إيقاف ميزات الحماية أثناء مشاركة الشاشة» في خيارات المطور.';

  @override
  String get notifTextByHand =>
      'النص ظاهر: حماية أندرويد متوقفة في خيارات المطور («إيقاف ميزات الحماية أثناء مشاركة الشاشة»). وتبقى متوقفة لكل مشاركة شاشة حتى تعيد تفعيلها هناك.';

  @override
  String get notifTextHowTo =>
      'يُخفي أندرويد محتوى الإشعارات أثناء تصفية واعية. بعد الإعداد لمرة واحدة تُظهرها واعية: ترفع هذه الحماية أثناء التصفية فقط.';

  @override
  String get notifTextOpenDev => 'فتح خيارات المطور';

  @override
  String get notifTextLockNote =>
      'على هذا الهاتف يوقف أندرويد التصفية أيضًا عند قفل الشاشة، فتبقى التطبيقات الأخرى صامتة حتى تضغط «استئناف». والإعداد يمنع ذلك أيضًا.';

  @override
  String get notifTextHandOptional =>
      'اختياري، دون إعداد: فعّل «إيقاف ميزات الحماية أثناء مشاركة الشاشة» في خيارات المطور. ستبقى الحماية متوقفة حينها لكل مشاركة شاشة، وبعض الهواتف ليس فيها هذا المفتاح.';

  @override
  String get notifTextForced =>
      'مفعّل: على هذا الهاتف يسأل أندرويد قبل كل تشغيل، ثم يوقف التصفية عند كل قفل للشاشة. لذلك ترفع واعية هذه الحماية أثناء التصفية، فيظهر نص الإشعارات أيضًا. وما دامت مرفوعة، قد تُظهر مشاركة شاشة أخرى في الوقت نفسه إشعاراتك ورموزك للآخرين أيضًا.';

  @override
  String get oneAppTitle => 'عند التشغيل: «مشاركة تطبيق واحد» ثم واعية';

  @override
  String get oneAppBody =>
      'عندما يسألك أندرويد عمّا تشاركه، اختر «مشاركة تطبيق واحد» ثم واعية. تبقى التطبيقات الأخرى مُصفّاة، ويبقى نص الإشعارات مقروءًا، وتستمر التصفية عند قفل الشاشة. أما مع الشاشة كلها فيُخفي أندرويد نص الإشعارات ويوقف التصفية عند كل قفل للشاشة.';

  @override
  String get oneAppPair =>
      'لتعمل واعية كاملةً، اقرنها مرة واحدة عبر «تصحيح الأخطاء اللاسلكي» في صفحة الإعداد: عندها تُكتم الموسيقى الأصلية أيضًا، ويكفّ أندرويد عن السؤال عند كل تشغيل.';

  @override
  String get notifTextOneApp =>
      'يظهر النص عندما تختار «مشاركة تطبيق واحد» ثم واعية عند التشغيل. أما مع الشاشة كلها فيُخفيه أندرويد، وبعد الإعداد لمرة واحدة ترفع واعية ذلك أثناء التصفية.';

  @override
  String get blurNeedsRestart =>
      'أوقف التصفية ثم شغّلها من جديد لاستعمال التمويه: فهو يحتاج إلى الشاشة كلها، وقد بدأت هذه التصفية مع عرض «مشاركة تطبيق واحد».';

  @override
  String get micOpenSettings => 'افتح إعدادات واعية واسمح بالميكروفون';

  @override
  String get keepRunningTitle => 'أبقِ واعية تعمل';

  @override
  String get keepRunningBattery =>
      'قد يغلق هذا الهاتف واعية بعد مدة لتوفير البطارية، فتتوقف التصفية. في إعدادات واعية، تحت «البطارية»، اختر «غير مقيَّد». وفي شاومي وريدمي وبوكو: «بلا قيود»، وفعّل «التشغيل التلقائي» أيضًا.';

  @override
  String get keepRunningNotifications =>
      'إشعارات واعية متوقفة، فلا تستطيع إخبارك حين تتوقف التصفية. فعّلها في إعدادات واعية.';

  @override
  String get keepRunningOpen => 'افتح إعدادات واعية';

  @override
  String get lockAskTitle => 'هل تستمر التصفية عند قفل الشاشة؟';

  @override
  String get lockTitle => 'استمرار التصفية عند قفل الشاشة';

  @override
  String get lockBody =>
      'في هذا الهاتف يسأل أندرويد قبل كل تشغيل، ثم يوقف التصفية عند كل قفل للشاشة. تستطيع واعية منع ذلك برفع «حماية مشاركة الشاشة» في أندرويد أثناء التصفية، وتعيدها حين تتوقف. وما دامت مرفوعة، فقد تُظهر مشاركة شاشة أخرى في الوقت نفسه (مكالمة فيديو مثلًا) إشعاراتك أيضًا. يسري التغيير عند التشغيل التالي.';

  @override
  String get lockYes => 'استمر في التصفية';

  @override
  String get lockNo => 'أوقفه عند كل قفل';

  @override
  String get sendToSupport => 'أرسل إلى واعية';

  @override
  String get stateTooSlowNoLinks =>
      'هذا الهاتف أبطأ من أن يصفّي الصوت مباشرة، ولذلك يتقطّع الصوت.';

  @override
  String get startNoSetupBodyNoLinks =>
      'الإعداد لمرة واحدة لم يكتمل بعد. بدونه لا تستطيع واعية كتم الصوت الأصلي، فتسمع الموسيقى والصوت المُصفّى معًا.';

  @override
  String protectDelayLongAsk(String value) {
    return 'هل تختار انتظارًا مدته $value؟ من الآن، يحتاج إيقاف التصفية أو أي حماية إلى انتظار $value، وكذلك تقصير هذا الانتظار.';
  }

  @override
  String get keepRunningKilled =>
      'أغلق أندرويد واعية أثناء التصفية، فلم يعد الصوت مُصفّى.';

  @override
  String get reportProblem => 'أبلغ عن مشكلة';

  @override
  String get onboardBodyTv =>
      'تزيل واعية الآلات الموسيقية من صوت التطبيقات على هذا التلفاز، وتُبقي الكلام وتلاوة القرآن. وتُزال أصوات الغناء أيضًا.';

  @override
  String get stateTooSlowTv =>
      'هذا التلفاز أبطأ من أن يصفّي الصوت مباشرة، ولذلك يتقطّع الصوت.';

  @override
  String get computerTv =>
      'على التلفاز: فعّل تصحيح أخطاء USB في «خيارات المطوّرين» على التلفاز. ثم على حاسوب متصل بالشبكة نفسها وعليه adb، نفّذ «adb connect» متبوعًا بعنوان IP للتلفاز (الإعدادات ← الشبكة)، واقبل السؤال على التلفاز، ثم نفّذ:';
}
