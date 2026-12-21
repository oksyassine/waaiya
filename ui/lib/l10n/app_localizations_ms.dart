// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appName => 'Waaiya';

  @override
  String get tagline =>
      'Membuang alat muzik daripada bunyi apl anda dan mengekalkan percakapan serta bacaan.';

  @override
  String get onboardTitle => 'Selamat datang';

  @override
  String get onboardBody =>
      'Waaiya membuang alat muzik daripada bunyi apl pada telefon ini. Percakapan dan bacaan al-Quran dikekalkan. Suara nyanyian turut dibuang.';

  @override
  String get onboardQuestion => 'Saya seorang';

  @override
  String get genderMan => 'Lelaki';

  @override
  String get genderWoman => 'Wanita';

  @override
  String get onboardWhy =>
      'Ini hanya menentukan tetapan pilihan yang anda lihat. Contohnya, “Senyapkan nyanyian wanita” hanya ditawarkan kepada lelaki. Anda boleh mengubahnya kemudian.';

  @override
  String get stateOnTitle => 'Penapisan dihidupkan';

  @override
  String get stateOffTitle => 'Penapisan dimatikan';

  @override
  String get stateStarting => 'Memulakan…';

  @override
  String stateOnDetail(int delayMs) {
    return 'Menapis bunyi apl anda. Bunyi sampai lewat kira-kira $delayMs ms (1000 ms ialah satu saat).';
  }

  @override
  String get stateOffDetail => 'Tekan butang untuk bermula.';

  @override
  String get stateModelFailed =>
      'Penapis tidak dapat dimuatkan, jadi bunyi disenyapkan dan bukannya dimainkan tanpa penapisan.';

  @override
  String get stateCaptureDenied =>
      'Kebenaran mikrofon diperlukan untuk menerima bunyi apl lain.';

  @override
  String get stateStoppedBySystem =>
      'Android menghentikan penapisan. Tekan butang untuk bermula semula.';

  @override
  String get stateSilencedTitle => 'Penapisan berhenti';

  @override
  String get stateSilenced =>
      'Penapisan berhenti: apl lain disenyapkan. Tekan butang untuk bermula semula, atau Henti untuk mendengarnya tanpa penapisan.';

  @override
  String get releaseSilence => 'Henti: dengar apl tanpa penapisan';

  @override
  String get powerStartCd => 'Mulakan penapisan';

  @override
  String get powerStopCd => 'Hentikan penapisan';

  @override
  String get captureHint =>
      'Android akan meminta untuk berkongsi skrin anda. Tiada apa-apa dirakam atau dihantar.';

  @override
  String get needRecordAudio =>
      'Waaiya memerlukan kebenaran mikrofon untuk menerima bunyi apl lain. Ia tidak sekali-kali merakam anda.';

  @override
  String get setupBannerTitle => 'Satu langkah lagi';

  @override
  String get setupBannerBody =>
      'Tanpa persediaan sekali sahaja, anda akan mendengar muzik dan bunyi yang ditapis serentak.';

  @override
  String get step1Title => 'Pasang Shizuku';

  @override
  String get step1Body => 'Apl pembantu percuma daripada Play Store.';

  @override
  String get step1Action => 'Dapatkan Shizuku';

  @override
  String get step2Title => 'Mulakan Shizuku';

  @override
  String get step2Body =>
      'Shizuku dimulakan melalui Wi-Fi dengan penyahpepijatan wayarles Android. Ketik butang untuk melihat langkah-langkahnya, kemudian kembali ke sini.';

  @override
  String get step2Action => 'Buka Shizuku';

  @override
  String get step2Update => 'Kemas kini Shizuku';

  @override
  String get step2TooOld =>
      'Versi Shizuku anda terlalu lama. Kemas kininya daripada Play Store.';

  @override
  String get step2Denied =>
      'Shizuku ditetapkan untuk sentiasa menolak Waaiya. Dalam Shizuku, benarkannya dalam senarai apl.';

  @override
  String get step3Title => 'Beri kebenaran';

  @override
  String get step3Body => 'Satu ketikan, kemudian pilih “Benarkan”.';

  @override
  String get step3Action => 'Beri kebenaran';

  @override
  String get step3Busy => 'Menyediakan…';

  @override
  String get setupDoneRestart =>
      'Selesai. Hentikan dan mulakan penapisan sekali untuk menggunakannya.';

  @override
  String setupFailed(String details) {
    return 'Persediaan tidak selesai. Butiran:\n$details';
  }

  @override
  String get shizukuRefused =>
      'Kebenaran Shizuku ditolak. Ketik butang untuk mencuba lagi.';

  @override
  String get setupSlow =>
      'Shizuku mengambil masa lebih lama daripada biasa. Teruskan menunggu: pada sesetengah telefon, pembantunya mengambil masa sehingga seminit untuk bermula kali pertama.';

  @override
  String get setupTimeout =>
      'Shizuku tidak menjawab dalam masa 2 minit. Buka Shizuku, pastikan ia menyatakan bahawa ia sedang berjalan, kemudian ketik butang sekali lagi. Jika persediaan selesai kemudian, skrin ini dikemas kini dengan sendirinya.';

  @override
  String get setupRefusedXiaomi =>
      'Telefon ini menolak kebenaran. Pada Xiaomi, Redmi dan POCO, hidupkan “USB debugging (Security settings)” (Penyahpepijatan USB (Tetapan keselamatan)) dalam Pilihan pembangun (ia meminta anda log masuk ke akaun Xiaomi), kemudian cuba lagi.';

  @override
  String get setupRefusedColoros =>
      'Telefon ini menolak kebenaran. Pada OPPO, OnePlus dan realme, dalam Pilihan pembangun, hidupkan “Disable permission monitoring” (Lumpuhkan pemantauan kebenaran) (pada versi terbaharu ia dipanggil “Disable system optimization” (Lumpuhkan pengoptimuman sistem), dan mungkin hanya muncul apabila bahasa telefon ditetapkan kepada Bahasa Inggeris). Untuk mencarinya, cari “permission” (atau “kebenaran”) dalam Tetapan. Kemudian cuba lagi.';

  @override
  String get setupNoteXiaomi =>
      'Xiaomi, Redmi dan POCO: jika pemberitahuan tiada ruang untuk menaip kod, tetapkan gaya pemberitahuan kepada “Android” dalam tetapan pemberitahuan, atau taip kod dalam Waaiya menggunakan skrin pisah.';

  @override
  String get stepDoneCd => 'Selesai';

  @override
  String stepTodoCd(int step) {
    return 'Langkah $step';
  }

  @override
  String get computerToggle => 'Gunakan komputer sebaliknya';

  @override
  String get computerWeb =>
      'Paling mudah: pada komputer, buka waaiya.mssid.org/usb dalam Chrome atau Edge, hidupkan Penyahpepijatan USB dan sambungkan telefon dengan kabel. Tiada apa-apa perlu dipasang, dan ia berfungsi pada Android 10 juga. Atau, jika adb dipasang:';

  @override
  String get computerBody =>
      'Hidupkan Penyahpepijatan USB, sambungkan telefon dan jalankan:';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin';

  @override
  String get computerNote =>
      'Baris kedua adalah pilihan: ia menghentikan soalan perkongsian skrin pada setiap kali bermula.';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get settingSilenceTitle => 'Senyapkan apl yang menyekat penapisan';

  @override
  String get settingSilenceBody =>
      'Disyorkan. Sesetengah apl tidak membenarkan bunyinya ditapis; ini menyenyapkannya dan bukannya membiarkan muzik kedengaran.';

  @override
  String get settingHoldSilenceTitle =>
      'Kekalkan apl senyap jika penapisan berhenti sendiri';

  @override
  String get settingHoldSilenceBody =>
      'Disyorkan. Jika Android menamatkan penapisan (bukan anda), apl lain kekal senyap sehingga anda bermula semula atau ketik Henti, dan bukannya memainkan muzik tanpa penapisan. Memerlukan persediaan sekali sahaja.';

  @override
  String get settingStereoTitle => 'Bunyi stereo';

  @override
  String get settingStereoBody =>
      'Mati: mono, yang menggunakan kira-kira separuh bateri dan lancar pada lebih banyak telefon. Hidup: mengekalkan sisi kiri dan kanan berasingan. Jika telefon terlalu perlahan untuk stereo, ia tetap beralih kepada mono dengan sendirinya.';

  @override
  String get settingSingingTitle => 'Senyapkan nyanyian wanita';

  @override
  String get settingSingingBody =>
      'Contohnya, lagu yang dinyanyikan oleh wanita disenyapkan, tetapi wanita yang memberi ceramah masih didengar.';

  @override
  String get settingSingingNoModel =>
      'Versi ini tiada pengesan nyanyian, jadi semua suara disenyapkan selagi ini dihidupkan.';

  @override
  String get settingRestart =>
      'Hentikan dan mulakan penapisan untuk menggunakan perubahan.';

  @override
  String get settingGenderTitle => 'Saya seorang';

  @override
  String get change => 'Tukar';

  @override
  String get playerTitle => 'Video dengan bunyi dan gambar yang segerak';

  @override
  String get playerBody =>
      'Kongsi video kepada Waaiya (atau gunakan “Buka dengan”) untuk menontonnya dengan penapisan, dengan bunyi dan gambar yang segerak, tanpa kelewatan penapis langsung.';

  @override
  String get licences => 'Lesen sumber terbuka';

  @override
  String get licencesIntro =>
      'Waaiya ialah perisian bebas di bawah GNU Affero General Public License v3 atau lebih baharu. Kod sumber: https://github.com/oksyassine/waaiya';

  @override
  String get licencesCc =>
      'Creative Commons Attribution 4.0 (data latihan): https://creativecommons.org/licenses/by/4.0/';

  @override
  String get licencesFull => 'Teks penuh';

  @override
  String get back => 'Kembali';

  @override
  String get linkEntryTitle => 'Buka pautan';

  @override
  String get linkEntryBody =>
      'Tampal pautan YouTube, TikTok atau Instagram untuk menontonnya atau menyimpannya tanpa muzik.';

  @override
  String get linkTitle => 'Buka pautan';

  @override
  String get linkHint => 'https://… (YouTube, TikTok, Instagram…)';

  @override
  String get linkFieldLabel => 'Pautan video atau audio';

  @override
  String get linkPaste => 'Tampal';

  @override
  String get linkOpen => 'Buka';

  @override
  String get linkResolving => 'Membuka pautan…';

  @override
  String linkMeta(String first, String second) {
    return '$first · $second';
  }

  @override
  String get linkWatch => 'Tonton tanpa muzik';

  @override
  String get linkSave => 'Simpan tanpa muzik';

  @override
  String get linkListen => 'Dengar tanpa muzik';

  @override
  String get linkAudioOnly =>
      'Video pautan ini belum boleh dibuka: hanya bunyinya.';

  @override
  String get linkDownloading => 'Memuat turun…';

  @override
  String get linkFiltering => 'Membuang muzik…';

  @override
  String get linkCancel => 'Batal';

  @override
  String get linkCancelled => 'Dibatalkan. Tiada apa-apa disimpan.';

  @override
  String get linkTimedOut =>
      'Android menghentikan penyimpanan: ia hanya membenarkan kerja jenis ini beberapa jam sehari. Tiada apa-apa disimpan; buka Waaiya dan cuba lagi.';

  @override
  String get linkExportFailed =>
      'Tidak dapat menyimpan yang ini. Tiada apa-apa disimpan.';

  @override
  String get linkSaved => 'Disimpan tanpa muzik';

  @override
  String get linkSavedVideo => 'Dalam galeri anda: Movies › Waaiya';

  @override
  String get linkSavedAudio => 'Dalam muzik anda: Music › Waaiya';

  @override
  String get linkPlay => 'Main';

  @override
  String get linkShare => 'Kongsi';

  @override
  String get linkShareNote =>
      'Kongsi hanya video yang anda dibenarkan untuk dikongsi.';

  @override
  String get linkLive => 'Strim langsung tidak boleh disimpan.';

  @override
  String get linkBusy =>
      'Video lain sedang disimpan. Sila tunggu sehingga ia selesai.';

  @override
  String get linkInvalid => 'Sila tampal pautan web (bermula dengan https://).';

  @override
  String get linkLogin =>
      'Laman ini tidak akan menunjukkan video ini tanpa akaun. Siaran awam biasanya boleh dibuka: cuba lagi dalam beberapa minit. Siaran peribadi tidak boleh dibuka.';

  @override
  String get linkUnsupported => 'Laman ini tidak disokong.';

  @override
  String get linkPlaylist => 'Ini ialah senarai main. Sila buka satu video.';

  @override
  String get linkNoFormat =>
      'Video ini belum dalam format yang boleh ditapis oleh Waaiya.';

  @override
  String get linkFailed =>
      'Tidak dapat membuka pautan ini. Semak sambungan anda dan cuba lagi.';

  @override
  String get linkPlayFailed =>
      'Tidak dapat memainkan ini. Tiada apa-apa yang tidak ditapis dimainkan.';

  @override
  String get linkLimited =>
      'Laman ini sedang mengehadkan permintaan. Cuba lagi dalam beberapa minit.';

  @override
  String get blurTitle => 'Pengaburan skrin';

  @override
  String get blurBody =>
      'Menutup orang dan imej pada skrin semasa penapisan dihidupkan. Ia berjalan pada telefon; tiada apa-apa dihantar ke mana-mana.';

  @override
  String get blurOnTitle => 'Pengaburan dihidupkan';

  @override
  String get blurOffTitle => 'Pengaburan dimatikan';

  @override
  String get blurStartCd => 'Mulakan pengaburan';

  @override
  String get blurStopCd => 'Hentikan pengaburan';

  @override
  String get blurOffDetail =>
      'Tekan butang untuk bermula. Penapisan bermula bersamanya.';

  @override
  String get blurWhatTitle => 'Apa yang dikaburkan';

  @override
  String get blurWomenTitle => 'Kaburkan imej wanita';

  @override
  String get blurWomenBody =>
      'Menutup seluruh badan. Jika apl tidak pasti seseorang itu lelaki, orang itu juga ditutup.';

  @override
  String get blurNudityTitle => 'Kaburkan imej tidak sopan';

  @override
  String get blurNudityBody =>
      'Kebogelan atau pakaian yang mendedahkan aurat, pada sesiapa pun: seluruh skrin ditutup.';

  @override
  String get blurFailTitle => 'Tutup skrin jika pengaburan tidak sempat';

  @override
  String get blurFailBody =>
      'Hidup: seluruh skrin ditutup apabila telefon terlalu perlahan atau pengaburan gagal. Mati: skrin kekal kelihatan dengan amaran.';

  @override
  String get blurSetupManual => 'Benarkan dalam tetapan Android';

  @override
  String get blurStatusNeedsSetup =>
      'Untuk mengaburkan, Waaiya perlu dipaparkan di atas apl lain. Terbaik: “Pergi ke persediaan”, supaya sentuhan anda masih sampai ke apl di bawah kawasan kabur. Atau “Benarkan dalam tetapan Android”, tetapi sentuhan pada kawasan yang dikaburkan tidak akan berbuat apa-apa.';

  @override
  String get blurStatusNeedsOverlay =>
      'Untuk mengaburkan, Waaiya perlu dipaparkan di atas apl lain. Terbaik: lakukan persediaan sekali sahaja, supaya sentuhan anda masih sampai ke apl di bawah kawasan kabur. Atau benarkan “Paparkan di atas apl lain” dalam tetapan Android, tetapi sentuhan pada kawasan yang dikaburkan tidak akan berbuat apa-apa.';

  @override
  String get blurFailUnavailable =>
      'Dikelabukan buat masa ini: penutup skrin penuh akan menyekat setiap ketikan dan anda mungkin tersekat. Mulakan pembantu Waaiya (Android 12 atau lebih baharu) dan ia akan dihidupkan: penutup kemudian dilukis supaya ketikan dapat melaluinya. Sehingga itu, apabila pengaburan tidak sempat, skrin kekal kelihatan dengan amaran.';

  @override
  String get blurFailNeedsA11y =>
      'Dikelabukan buat masa ini: penutup skrin penuh akan menyekat setiap ketikan dan anda mungkin tersekat. Mulakan pembantu Waaiya (Android 12 atau lebih baharu) atau hidupkan perkhidmatan kebolehaksesan Pengaburan Waaiya dalam tetapan Android dan ia akan dihidupkan. Sehingga itu, skrin kekal kelihatan dengan amaran.';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String settingLanguageTitle(String language) {
    return 'Bahasa: $language';
  }

  @override
  String get languageAr => 'العربية';

  @override
  String get languageEn => 'English';

  @override
  String get blurStatusRestart =>
      'Hentikan dan mulakan penapisan untuk menggunakan tetapan pengaburan.';

  @override
  String get blurStatusStarting => 'Pengaburan bermula…';

  @override
  String get blurStatusOn => 'Pengaburan dihidupkan.';

  @override
  String get blurStatusOnVisible =>
      'Pengaburan dihidupkan, dalam mod berhati-hati: telefon ini menunjukkan pengaburan dalam tangkapan skrinnya sendiri, jadi kawasan yang dikaburkan kekal kabur sehingga adegan berubah.';

  @override
  String get blurStatusModels =>
      'Versi ini tiada model pengaburan untuk pilihan yang dipilih.';

  @override
  String get blurStatusFailing => 'Pengaburan tidak sempat buat masa ini.';

  @override
  String get blurStatusNoOverlay =>
      'Pengaburan tidak dapat dipaparkan di atas apl lain: benarkannya di atas.';

  @override
  String blurStatusNoCapture(String details) {
    return 'Pengaburan tidak dapat melihat skrin. Butiran:\n$details';
  }

  @override
  String get step2Guide => 'Cara memulakan Shizuku';

  @override
  String get blurFailOldAndroid =>
      'Dikelabukan: pada versi Android ini, penutup skrin penuh akan menyekat setiap ketikan dan anda mungkin tersekat (penutup yang boleh dilalui ketikan memerlukan Android 12 atau lebih baharu). Apabila pengaburan tidak sempat, skrin kekal kelihatan dengan amaran.';

  @override
  String get guideTitle => 'Mulakan Shizuku, langkah demi langkah';

  @override
  String get guideOpenDev => 'Pilihan pembangun';

  @override
  String get guideOpenShizuku => 'Buka Shizuku';

  @override
  String get guideClose => 'Tutup';

  @override
  String get guideBody =>
      'Anda memerlukan Wi-Fi dan Android 11 atau lebih baharu. Gandingan dibuat sekali sahaja; selepas telefon dimulakan semula, anda hanya mengulangi langkah 7.\n\n1. Sambungkan telefon ke Wi-Fi.\n\n2. Hidupkan Pilihan pembangun: Tetapan › Perihal telefon › “Software information” (Maklumat perisian) › ketik “Nombor binaan” 7 kali. (Pada telefon lain: Tetapan › Perihal telefon › Nombor binaan.)\n\n3. Buka Shizuku. Jika ia meminta untuk menunjukkan pemberitahuan, benarkannya: kod gandingan ditaip dalam pemberitahuan Shizuku.\n\n4. Dalam Shizuku, di bawah “Start via Wireless debugging” (Mula melalui Penyahpepijatan wayarles), ketik “Pairing” (Gandingan). Pada halaman yang dibuka, ketik “Pilihan pembangun”, hidupkan “Penyahpepijatan wayarles” dan sahkan “Benarkan”.\n\n5. Ketik perkataan “Penyahpepijatan wayarles” (bukan suisnya), kemudian “Gandingkan peranti dengan kod gandingan”. Kod 6 digit dipaparkan.\n\n6. Biarkan skrin itu terbuka dan tarik turun pemberitahuan. Apabila pemberitahuan Shizuku menyatakan “Pairing service found” (Perkhidmatan gandingan ditemui), ketik “Enter pairing code” (Masukkan kod gandingan) dan taip kod itu. Shizuku menyatakan gandingan berjaya.\n\n7. Kembali ke Shizuku dan ketik “Start” (Mula) di bawah “Start via Wireless debugging”. Tunggu sehingga ia menyatakan “Shizuku is running” (Shizuku sedang berjalan).\n\n8. Kembali ke Waaiya dan ketik “Beri kebenaran”, kemudian “Benarkan”.\n\nSelepas telefon dimulakan semula, Shizuku berhenti: sambung ke Wi-Fi, hidupkan semula “Penyahpepijatan wayarles” jika ia dimatikan, buka Shizuku dan ketik “Start”. Tiada gandingan baharu.';

  @override
  String get wsetupRouteTitle => 'Sediakan pada telefon ini';

  @override
  String get wsetupRouteBody =>
      'Empat langkah ringkas, dibuat sekali sahaja. Tiada apl tambahan dan tiada komputer. Waaiya menandakan setiap langkah apabila ia selesai.';

  @override
  String get wizDevTitle => 'Hidupkan Pilihan pembangun';

  @override
  String get wizDevBody =>
      'Dalam Perihal telefon, ketik “Nombor binaan” 7 kali, kemudian kembali ke sini. Jika anda tidak dapat menemuinya, cari “Nombor binaan” dalam Tetapan.';

  @override
  String get wizDevBodySamsung =>
      'Dalam Perihal telefon › “Software information” (Maklumat perisian), ketik “Nombor binaan” 7 kali, kemudian kembali ke sini.';

  @override
  String get wizDevBodyXiaomi =>
      'Dalam Perihal telefon, ketik “OS version” (Versi OS) 7 kali (pada telefon lama, “MIUI version” (Versi MIUI); pada sesetengahnya ia berada di bawah “Detailed info and specs” (Maklumat terperinci dan spesifikasi)), kemudian kembali ke sini.';

  @override
  String get wizDevBodyColoros =>
      'Dalam “About device” (Perihal peranti) (atau Perihal telefon) › “Version” (Versi), ketik “Nombor binaan” 7 kali, kemudian kembali ke sini.';

  @override
  String get wizDevBodyVivo =>
      'Dalam Perihal telefon, ketik “Software version” (Versi perisian) 7 kali (pada sesetengah telefon: “Software information” (Maklumat perisian) › “Nombor binaan”), kemudian kembali ke sini.';

  @override
  String get wizDevBodyHuawei =>
      'Dalam Perihal telefon, ketik “Nombor binaan” 7 kali, kemudian kembali ke sini.';

  @override
  String get wizDevBodyTranssion =>
      'Dalam “My phone” (Telefon saya) (atau Perihal telefon), ketik “Nombor binaan” 7 kali, kemudian kembali ke sini.';

  @override
  String get setupNoteHuawei =>
      'Huawei: banyak telefon Huawei tiada “Penyahpepijatan wayarles”. Jika anda tidak dapat menemuinya dalam Pilihan pembangun, gunakan komputer (“Cara lain” di bawah).';

  @override
  String get wsetupFilterOn =>
      'Penapisan dihidupkan: pada versi Android ini, kod tidak boleh ditaip dalam pemberitahuan semasa ia berjalan. Hentikan penapisan dahulu, atau gunakan skrin pisah dan “Taip kod di sini”.';

  @override
  String get wizDevSearch =>
      'Nama boleh berbeza mengikut bahasa telefon: jika anda tidak dapat menemuinya, gunakan carian di bahagian atas Tetapan.';

  @override
  String get wizDevAction => 'Buka Perihal telefon';

  @override
  String get wizWifiTitle => 'Sambung ke Wi-Fi';

  @override
  String get wizWifiBody =>
      'Mana-mana rangkaian Wi-Fi boleh digunakan; internet tidak diperlukan.';

  @override
  String get wizWifiAction => 'Buka tetapan Wi-Fi';

  @override
  String get wizWdTitle => 'Hidupkan Penyahpepijatan wayarles';

  @override
  String get wizWdBody =>
      'Waaiya membuka Pilihan pembangun pada “Penyahpepijatan wayarles”. Hidupkannya dan ketik “Benarkan”.';

  @override
  String get wizWdAction => 'Buka Pilihan pembangun';

  @override
  String get wizPairTitle => 'Taip kod gandingan';

  @override
  String get wizPairBody =>
      'Ketik perkataan “Penyahpepijatan wayarles”, kemudian “Gandingkan peranti dengan kod gandingan”. Taip 6 digit itu dalam pemberitahuan Waaiya. Waaiya melakukan selebihnya.';

  @override
  String get wizPairBodyPaired =>
      'Waaiya sudah digandingkan dengan telefon ini: kod tidak diperlukan. Ketik butang dan Waaiya menyelesaikannya dengan sendiri.';

  @override
  String get wizPairAction => 'Teruskan';

  @override
  String get wizAgain => 'Jalankan persediaan sekali lagi';

  @override
  String get setupShizukuReadyTitle => 'Dengan Shizuku, yang sudah berjalan';

  @override
  String get setupOtherWaysPlain => 'Cara lain untuk membuat persediaan';

  @override
  String get wizSkip => 'Langkau ke Penyahpepijatan wayarles';

  @override
  String get setupOtherWays => 'Cara lain: Shizuku atau komputer';

  @override
  String get wsetupEnterHere => 'Taip kod di sini';

  @override
  String get wsetupCancel => 'Batal';

  @override
  String get wsetupAndroid10 =>
      'Android 10 tidak dapat membuat persediaan sendiri: ia memerlukan komputer, secara terus (di bawah) atau untuk memulakan Shizuku sekali.';

  @override
  String get wsetupShizukuHeading => 'Atau dengan apl Shizuku';

  @override
  String get wsetupShizukuNote =>
      'Shizuku juga membenarkan sentuhan melalui penutup skrin.';

  @override
  String get wsetupChannel => 'Persediaan sekali sahaja';

  @override
  String get wsetupNotifTitle => 'Persediaan Waaiya: menunggu kod gandingan';

  @override
  String get wsetupFoundTitle => 'Skrin gandingan ditemui';

  @override
  String get wsetupBusyTitle => 'Persediaan Waaiya';

  @override
  String get wsetupDoneTitle => 'Persediaan selesai';

  @override
  String get wsetupDoneBody =>
      'Waaiya kini boleh menyenyapkan bunyi asal. Anda boleh mematikan Penyahpepijatan wayarles.';

  @override
  String get wsetupDoneHelperBody =>
      'Selesai. Telefon ini tidak membenarkan apl mengekalkan kebenaran ini, jadi pembantu Waaiya menyenyapkan bunyi asal sebagai gantinya. Pembantu berhenti apabila telefon dimulakan semula dan apabila Waaiya dikemas kini. Apabila anda membuka Waaiya selepas itu, ia memulakan semula pembantu dengan sendirinya jika Penyahpepijatan wayarles dihidupkan; jika tidak, ia menunjukkan butang untuknya.';

  @override
  String get helperMissingTitle => 'Pembantu Waaiya dihentikan';

  @override
  String get helperMissingBody =>
      'Telefon ini tidak mengekalkan kebenaran Waaiya, jadi Waaiya menggunakan pembantunya. Pembantu berhenti apabila telefon dimulakan semula dan apabila Waaiya dikemas kini. Sambung ke Wi-Fi, hidupkan “Penyahpepijatan wayarles” dalam Pilihan pembangun, kemudian ketik “Mulakan pembantu Waaiya”.';

  @override
  String get helperChannel => 'Pembantu Waaiya';

  @override
  String get helperStarting => 'Memulakan pembantu…';

  @override
  String get helperModeNote =>
      'Telefon ini tidak membenarkan apl mengekalkan kebenaran ini: pembantu Waaiya melakukan kerja itu. Ia berhenti apabila telefon dimulakan semula dan apabila Waaiya dikemas kini. Apabila anda membuka Waaiya selepas itu, ia memulakan semula pembantu dengan sendirinya jika Penyahpepijatan wayarles dihidupkan; jika tidak, ia menunjukkan butang untuknya.';

  @override
  String get helperTipXiaomi =>
      'Pilihan, untuk mengekalkan kebenaran secara kekal (tiada pembantu selepas dimulakan semula): dalam Pilihan pembangun, hidupkan “USB debugging (Security settings)” (Penyahpepijatan USB (Tetapan keselamatan)) (ia meminta anda log masuk ke akaun Xiaomi), kemudian buat persediaan sekali lagi.';

  @override
  String get helperTipColoros =>
      'Pilihan, untuk mengekalkan kebenaran secara kekal (tiada pembantu selepas dimulakan semula): dalam Pilihan pembangun, hidupkan “Disable permission monitoring” (Lumpuhkan pemantauan kebenaran) (pada versi terbaharu, “Disable system optimization” (Lumpuhkan pengoptimuman sistem); ia mungkin hanya muncul apabila bahasa telefon ditetapkan kepada Bahasa Inggeris), kemudian buat persediaan sekali lagi.';

  @override
  String get stateOnHelperMissing =>
      'Bunyi asal tidak disenyapkan, jadi anda mendengar muzik bersama bunyi yang ditapis: pembantu Waaiya dihentikan. Sambung ke Wi-Fi, hidupkan Penyahpepijatan wayarles, kemudian ketik “Mulakan pembantu Waaiya”.';

  @override
  String get setupRefusedTryWireless =>
      'Atau gunakan “Sediakan pada telefon ini” pada halaman ini: pembantu Waaiya kemudian berfungsi tanpa suis itu.';

  @override
  String get helperStartAnywayTitle => 'Pembantu Waaiya dihentikan';

  @override
  String get helperStartAnywayBody =>
      'Tanpanya anda akan mendengar muzik bersama bunyi yang ditapis. Mulakan pembantu dahulu (Penyahpepijatan wayarles mesti dihidupkan), atau tetap mulakan penapisan.';

  @override
  String get wsetupFailedTitle => 'Persediaan tidak selesai';

  @override
  String get wsetupPairing => 'Menggandingkan…';

  @override
  String get wsetupConnecting => 'Menyambung dan memberikan kebenaran…';

  @override
  String get wsetupNeedWifi =>
      'Sambung ke rangkaian Wi-Fi dahulu (internet tidak diperlukan): Penyahpepijatan wayarles hanya berfungsi pada Wi-Fi.';

  @override
  String get wsetupNeedWirelessDebugging =>
      'Dalam Pilihan pembangun, hidupkan “Penyahpepijatan wayarles”, kemudian ketik namanya dan “Gandingkan peranti dengan kod gandingan”.';

  @override
  String get wsetupOpenDialog =>
      'Dalam Penyahpepijatan wayarles, ketik “Gandingkan peranti dengan kod gandingan”. Biarkan kod pada skrin dan ketik “Masukkan kod” di sini.';

  @override
  String get wsetupEnterCodeBody =>
      'Ketik “Masukkan kod” dan taip kod 6 digit yang ditunjukkan dalam Tetapan.';

  @override
  String get wsetupCodeWaiting =>
      'Kod diterima. Menunggu skrin “Gandingkan peranti dengan kod gandingan”: biarkan ia terbuka.';

  @override
  String get wsetupWrongCode =>
      'Kod itu tidak diterima. Semak 6 digit pada skrin dan masukkannya sekali lagi. Jika skrin gandingan tertutup, bukanya semula: kodnya berubah.';

  @override
  String get wsetupPairingFailed =>
      'Gandingan tidak berjaya. Tutup skrin gandingan, buka “Gandingkan peranti dengan kod gandingan” sekali lagi dan masukkan kod baharu.';

  @override
  String get wsetupWaitingConnect =>
      'Digandingkan. Biarkan “Penyahpepijatan wayarles” dihidupkan: Waaiya sedang menyambung.';

  @override
  String get wsetupNotPaired =>
      'Telefon ini tidak lagi mengenali Waaiya (gandingan telah dialih keluar atau tamat tempoh). Buka “Gandingkan peranti dengan kod gandingan” dan masukkan kod.';

  @override
  String get wsetupConnectFailed =>
      'Tidak dapat menyambung ke Penyahpepijatan wayarles. Matikan dan hidupkannya semula: Waaiya mencuba lagi dengan sendirinya.';

  @override
  String get wsetupGrantFailed =>
      'Disambungkan, tetapi kebenaran masih tiada. Gunakan Shizuku atau komputer di bawah.';

  @override
  String get wsetupTimeout =>
      'Dihentikan selepas 10 minit tanpa selesai. Anda boleh mencuba lagi.';

  @override
  String get wsetupCodeUnreadable => 'Taip 6 digit kod gandingan.';

  @override
  String get wsetupCodeHint => 'Kod 6 digit';

  @override
  String get wsetupEnterCode => 'Masukkan kod';

  @override
  String wsetupDetail(String details) {
    return 'Butiran: $details';
  }

  @override
  String get wsetupErrTimeout => 'tiada jawapan dalam masa';

  @override
  String get wsetupErrRefused => 'sambungan ditolak';

  @override
  String get wsetupDevOff =>
      'Pilihan pembangun dimatikan. Dalam Perihal telefon, ketik “Nombor binaan” 7 kali, kemudian kembali.';

  @override
  String get wsetupOpenAbout => 'Perihal telefon';

  @override
  String get wsetupNotifOff =>
      'Pemberitahuan dimatikan untuk Waaiya, jadi kod tidak boleh ditaip dalam pemberitahuan. Gunakan skrin pisah (Tetapan di satu bahagian, Waaiya di bahagian lain) dan ketik “Taip kod di sini”.';

  @override
  String get wsetupCodeDialogTitle => 'Kod gandingan';

  @override
  String get wsetupCodeDialogBody =>
      'Hanya dengan skrin pisah (Tetapan di satu bahagian, Waaiya di bahagian lain): meninggalkan Tetapan akan menutup skrin gandingan dan kodnya tidak lagi berfungsi. Taip kod 6 digit yang ditunjukkan di bawah “Gandingkan peranti dengan kod gandingan”.';

  @override
  String get wsetupCodeOk => 'Gandingkan';

  @override
  String get blurStrictTitle => 'Sejauh mana pasti sebelum lelaki ditunjukkan';

  @override
  String blurStrictValue(String level) {
    return 'Sejauh mana pasti sebelum lelaki ditunjukkan: $level';
  }

  @override
  String get blurStrict0 => 'Ketat: hanya orang yang apl hampir pasti lelaki';

  @override
  String get blurStrict1 =>
      'Seimbang: kira-kira dua kali ganda lelaki ditunjukkan';

  @override
  String get blurStrict2 =>
      'Longgar: sedikit lebih ramai lelaki berbanding seimbang';

  @override
  String get blurStrict0Short => 'ketat';

  @override
  String get blurStrict1Short => 'seimbang';

  @override
  String get blurStrict2Short => 'longgar';

  @override
  String get blurStrictHelp =>
      'Seseorang hanya ditunjukkan apabila apl pasti dia lelaki; orang lain semuanya dikaburkan. Ketat menunjukkan kira-kira 7 daripada 100 lelaki, seimbang kira-kira 14, longgar kira-kira 16. Sesetengah wanita masih terlepas; setiap langkah yang kurang ketat melepaskan kira-kira 1 lagi daripada 100.';

  @override
  String get blurMenTitle => 'Kaburkan imej lelaki';

  @override
  String get blurMenBody =>
      'Menutup seluruh badan. Jika apl tidak pasti seseorang itu wanita, orang itu juga ditutup.';

  @override
  String get blurTargetTitle => 'Siapa yang dikaburkan';

  @override
  String blurTargetValue(String who) {
    return 'Siapa yang dikaburkan: $who';
  }

  @override
  String get blurTargetWomen => 'Wanita';

  @override
  String get blurTargetMen => 'Lelaki';

  @override
  String get blurTargetHelp =>
      'Pilihan anda sendiri, apa pun jawapan anda tentang diri anda pada mulanya.';

  @override
  String get blurStrictTitleMen =>
      'Sejauh mana pasti sebelum wanita ditunjukkan';

  @override
  String blurStrictValueMen(String level) {
    return 'Sejauh mana pasti sebelum wanita ditunjukkan: $level';
  }

  @override
  String get blurStrict0Men =>
      'Ketat: hanya orang yang apl hampir pasti wanita';

  @override
  String get blurStrict1Men => 'Seimbang: lebih ramai wanita dibiarkan terbuka';

  @override
  String get blurStrict2Men =>
      'Longgar: sedikit lebih ramai wanita berbanding seimbang';

  @override
  String get blurStrictHelpMen =>
      'Seseorang hanya ditunjukkan apabila apl pasti dia wanita; orang lain dikaburkan. Sesetengah lelaki masih terlepas, sedikit lagi pada setiap langkah yang kurang ketat.';

  @override
  String get blurStrengthTitle => 'Kekuatan kabur';

  @override
  String blurStrengthValue(String level) {
    return 'Kekuatan kabur: $level';
  }

  @override
  String get blurStrength0 => 'Penuh: tiada apa yang kelihatan';

  @override
  String get blurStrength1 => 'Kuat';

  @override
  String get blurStrength2 => 'Sederhana';

  @override
  String get blurStrength3 => 'Ringan: bentuk kelihatan sedikit';

  @override
  String get blurStrength0Short => 'penuh';

  @override
  String get blurStrength1Short => 'kuat';

  @override
  String get blurStrength2Short => 'sederhana';

  @override
  String get blurStrength3Short => 'ringan';

  @override
  String get blurStrengthHelp =>
      'Untuk orang sahaja: imej tidak sopan dan kawasan yang anda tutup sendiri sentiasa tertutup sepenuhnya. Pada sesetengah telefon penutup kekal tertutup sepenuhnya walau apa pun pilihan anda.';

  @override
  String get stateOnNotMuted =>
      'Bunyi asal belum disenyapkan, jadi anda mendengar muzik bersama bunyi yang ditapis. Selesaikan persediaan sekali sahaja di halaman “Persediaan”.';

  @override
  String get stateOnMuteFailing =>
      'Waaiya tidak dapat menyenyapkan bunyi asal apl yang sedang dimainkan, jadi muzik mungkin masih kedengaran. Hentikan dan mulakan penapisan. Jika masih berlaku, hantar laporan diagnostik (Tetapan).';

  @override
  String get stateTooSlow =>
      'Telefon ini terlalu perlahan untuk menapis bunyi secara langsung, jadi bunyi terputus-putus. “Buka pautan” di halaman “Pautan” masih berfungsi: ia menapis video sebelum memainkannya.';

  @override
  String get stateMonoNote =>
      'Bunyi dalam mono supaya telefon ini tidak ketinggalan.';

  @override
  String stateBlockedSilenced(String apps) {
    return 'Disenyapkan kerana penapisan tidak dibenarkan oleh: $apps.';
  }

  @override
  String stateBlockedUnfiltered(String apps) {
    return 'Dimainkan tanpa penapisan kerana penapisan tidak dibenarkan oleh: $apps.';
  }

  @override
  String get stateCaptureFailed =>
      'Android tidak memberikan bunyi apl lain kepada Waaiya. Ketik butang untuk bermula semula.';

  @override
  String get stateCaptureCancelled =>
      'Permulaan dibatalkan pada soalan perkongsian skrin Android. Waaiya memerlukan “Mula” di situ untuk menerima bunyi. Tiada apa-apa dirakam atau dihantar.';

  @override
  String get startNoSetupTitle => 'Muzik masih akan kedengaran';

  @override
  String get startNoSetupBody =>
      'Persediaan sekali sahaja belum dibuat. Tanpanya Waaiya tidak dapat menyenyapkan bunyi asal: anda akan mendengar muzik dan bunyi yang ditapis serentak.\n\n“Buka pautan” berfungsi tanpa sebarang persediaan.';

  @override
  String get startNoSetupSetup => 'Buat persediaan';

  @override
  String get startNoSetupAnyway => 'Tetap mulakan';

  @override
  String get diagButton => 'Ada masalah? Laporan diagnostik';

  @override
  String get diagTitle => 'Laporan diagnostik';

  @override
  String get diagNote =>
      'Apa yang Waaiya lihat pada telefon ini. Salin atau kongsikannya dengan sesiapa yang membantu anda. Waaiya tidak menghantarnya dengan sendiri: anda yang memilih siapa yang menerimanya.';

  @override
  String get notifStoppedTitle => 'Waaiya berhenti';

  @override
  String get notifStoppedText =>
      'Bunyi tidak ditapis lagi. Ketik untuk bermula semula.';

  @override
  String get wsetupGuide => 'Langkah dengan gambar';

  @override
  String get navFilter => 'Penapis';

  @override
  String get navScreen => 'Skrin';

  @override
  String get navLinks => 'Pautan';

  @override
  String get navSetup => 'Persediaan';

  @override
  String get navSettings => 'Tetapan';

  @override
  String get setupDoneTitle => 'Persediaan selesai';

  @override
  String get setupDoneBody =>
      'Waaiya boleh menyenyapkan bunyi asal apl lain. Buat semula hanya jika sesuatu berubah (persediaan telah dibatalkan, atau Waaiya menyatakan ia tiada).';

  @override
  String get setupRedo => 'Tunjukkan persediaan sekali lagi';

  @override
  String get setupGo => 'Pergi ke persediaan';

  @override
  String get helperTitle => 'Ketik melalui kawasan kabur';

  @override
  String get helperBodyOff =>
      'Tanpa bantuan, penutup menyekat sentuhan di bawahnya. Pembantu Waaiya melukis penutup supaya sentuhan dapat melaluinya. Hidupkan Penyahpepijatan wayarles (Wi-Fi diperlukan) dan ketik butang; kali pertama, gandingkan sekali seperti dalam persediaan. Selepas telefon dimulakan semula, ketiknya sekali lagi.';

  @override
  String get helperStart => 'Mulakan pembantu Waaiya';

  @override
  String get helperOn =>
      'Pembantu Waaiya melukis kawasan kabur: ketikan dapat melaluinya. Ia berhenti apabila telefon dimulakan semula atau apabila “Penyahpepijatan USB” (suis berasingan dalam Pilihan pembangun) dimatikan; ketik butang sekali lagi pada masa itu.';

  @override
  String get helperShizukuOn =>
      'Shizuku melukis penutup: sentuhan dapat melaluinya.';

  @override
  String get helperOrShizuku => 'Atau dengan Shizuku:';

  @override
  String get filterOptionsTitle => 'Pilihan penapis';

  @override
  String get settingsGeneralTitle => 'Umum';

  @override
  String get simpleTitle => 'Mod mudah (percubaan): tanpa Pilihan pembangun';

  @override
  String get simpleBody =>
      'Untuk telefon yang persediaan di bawah terlalu sukar dibuat. Semasa Waaiya menapis, ia menyenyapkan bunyi media telefon dan memainkan bunyi yang ditapis pada saluran bunyi lain. Butang kelantangan anda menetapkan kelantangan Waaiya. Android meminta untuk berkongsi skrin pada setiap permulaan. Bunyi media kembali apabila penapisan berhenti.';

  @override
  String get simpleSwitch => 'Gunakan mod mudah';

  @override
  String simpleChannelTitle(String channel) {
    return 'Saluran bunyi: $channel';
  }

  @override
  String get simpleChannelAlarm => 'Penggera';

  @override
  String get simpleChannelNotification => 'Pemberitahuan';

  @override
  String get simpleChannelHelp =>
      'Jika anda tidak mendengar apa-apa, atau bunyi keluar dari pembesar suara telefon semasa fon telinga dipakai, cuba saluran yang satu lagi. Pemberitahuan senyap semasa telefon dalam mod getar atau Jangan Ganggu.';

  @override
  String get simpleTestNote =>
      'Ini ialah percubaan. Selepas mencubanya (pembesar suara, fon telinga, Bluetooth), sila hantar laporan diagnostik dari Tetapan.';

  @override
  String get simpleOnDetail =>
      'Mod mudah (percubaan): bunyi media disenyapkan semasa Waaiya menapis.';

  @override
  String get worshipPrayerFajr => 'Subuh';

  @override
  String get worshipPrayerSunrise => 'Syuruk';

  @override
  String get worshipPrayerDhuhr => 'Zohor';

  @override
  String get worshipPrayerAsr => 'Asar';

  @override
  String get worshipPrayerMaghrib => 'Maghrib';

  @override
  String get worshipPrayerIsha => 'Isyak';

  @override
  String get worshipEndSilent => 'Tamatkan senyap sekarang';

  @override
  String get worshipUnmute => 'Nyahsenyap sekarang';

  @override
  String get worshipSmsDefault =>
      'Sekarang waktu solat, saya tidak dapat menjawab. Saya akan telefon semula.';

  @override
  String get updateTitle => 'Kemas kini aplikasi';

  @override
  String get updateAuto => 'Semak versi baharu sekali sehari';

  @override
  String get updateAutoBody =>
      'Waaiya bertanya kepada waaiya.mssid.org sama ada versi yang lebih baharu wujud, dan tidak menghantar apa-apa lagi. Tiada apa-apa dimuat turun sehingga anda mengetik Kemas kini sekarang.';

  @override
  String get updateCheck => 'Semak sekarang';

  @override
  String get updateChecking => 'Sedang menyemak…';

  @override
  String updateNone(String version) {
    return 'Anda menggunakan versi terkini ($version).';
  }

  @override
  String updateAvailable(String latest, String current) {
    return 'Waaiya $latest tersedia. Anda menggunakan $current.';
  }

  @override
  String updateSizePatch(String size, String full) {
    return 'Muat turun: $size, hanya perubahan (aplikasi penuh $full).';
  }

  @override
  String updateSizeFull(String size) {
    return 'Muat turun: $size.';
  }

  @override
  String get updateNow => 'Kemas kini sekarang';

  @override
  String updateDownloading(String progress) {
    return 'Sedang memuat turun: $progress';
  }

  @override
  String get updatePreparing => 'Menyediakan kemas kini…';

  @override
  String get updateInstalling =>
      'Sahkan pemasangan pada skrin yang ditunjukkan oleh Android.';

  @override
  String get updateStopsFilter =>
      'Pemasangan menghentikan penapisan. Mulakan semula selepas kemas kini.';

  @override
  String get updatePermission =>
      'Benarkan Waaiya memasang kemas kininya, kemudian ketik Kemas kini sekarang sekali lagi.';

  @override
  String get updateFailed =>
      'Kemas kini tidak dapat diselesaikan. Cuba lagi kemudian, atau muat turun dari laman web.';

  @override
  String get updateOpenPage => 'Buka halaman muat turun';

  @override
  String get updateCheckFailed =>
      'Tidak dapat menyemak sekarang. Cuba lagi kemudian.';

  @override
  String get moveOldTitle => 'Waaiya telah berpindah';

  @override
  String get moveOldBody =>
      'Waaiya kini hadir sebagai aplikasi baharu di Android (Waaiya yang sama dengan nama baharu), dan aplikasi ini tidak akan menerima kemas kini lagi. Pasang yang baharu: tetapan anda ikut berpindah. Kemudian buat persediaan sekali sahaja di sana dan buang yang ini.';

  @override
  String get moveOldInstalled =>
      'Waaiya baharu telah dipasang. Bukanya: ia mengambil tetapan anda. Buat persediaan sekali sahajanya, kemudian buang yang lama ini supaya kedua-duanya tidak menapis serentak.';

  @override
  String get moveInstall => 'Pasang Waaiya baharu';

  @override
  String get moveOpenNew => 'Buka Waaiya baharu';

  @override
  String get moveRemoveThis => 'Buang Waaiya lama ini';

  @override
  String get moveNewTitle => 'Waaiya lama masih dipasang';

  @override
  String get moveNewBody =>
      'Waaiya lama (sebelum versi 0.2.15) masih ada pada telefon ini. Buangnya supaya kedua-duanya tidak menapis serentak.';

  @override
  String get moveNewImported => 'Tetapan anda telah dibawa daripadanya.';

  @override
  String get moveRemoveOld => 'Buang Waaiya lama';

  @override
  String get captionsCardTitle => 'Sari kata langsung';

  @override
  String get captionsCardBody =>
      'Menulis di skrin apa yang diucapkan dalam bahasa Arab semasa khutbah atau kuliah: untuk orang pekak dan kurang pendengaran. Berfungsi pada telefon, tanpa internet.';

  @override
  String get captionsCardOpen => 'Buka sari kata';

  @override
  String get desktopPreview =>
      'Pratonton: enjin penapis belum disambungkan pada komputer ini. Butang ini hanya menunjukkan cara apl akan berfungsi.';

  @override
  String actionFailed(String details) {
    return 'Itu tidak berjaya: $details';
  }

  @override
  String get stateOnDetailNoDelay => 'Menapis bunyi apl anda.';

  @override
  String get engineErrorNoPactl =>
      'Alat bunyi tidak ditemui (pactl). Waaiya memerlukan PulseAudio, atau PipeWire dengan pipewire-pulse.';

  @override
  String get engineErrorNoSoundServer =>
      'Pelayan bunyi tidak berjalan (PulseAudio atau PipeWire).';

  @override
  String get engineErrorNoSystemd =>
      'Sistem ini tiada sesi pengguna systemd, yang menjalankan penapis di latar belakang.';

  @override
  String get engineErrorNoOutput =>
      'Tiada pembesar suara atau fon kepala ditemui.';

  @override
  String engineErrorInstallFailed(String details) {
    return 'Tidak dapat memasang penapis. Butiran:\n$details';
  }

  @override
  String engineErrorStartFailed(String details) {
    return 'Penapis tidak bermula. Butiran:\n$details';
  }

  @override
  String engineErrorServiceFailed(String details) {
    return 'Penapis berhenti dengan ralat. Butiran:\n$details';
  }

  @override
  String get autostartTitle => 'Mula semasa log masuk';

  @override
  String get autostartBody => 'Tapis bunyi sebaik sahaja anda log masuk.';

  @override
  String get blurBodyDesktop =>
      'Menutup orang dan imej pada skrin, di atas setiap tetingkap, selagi Waaiya dibuka (ia berfungsi sama ada penapis bunyi dihidupkan atau dimatikan). Ia berjalan pada komputer ini; tiada apa-apa dihantar ke mana-mana. Menutup tetingkap Waaiya akan menghentikan pengaburan.';

  @override
  String get blurFailBodyDesktop =>
      'Hidup: seluruh skrin ditutup apabila komputer terlalu perlahan atau pengaburan gagal; klik masih sampai ke tetingkap di bawahnya. Mati: skrin kekal kelihatan dengan bar merah di bahagian atas.';

  @override
  String get blurStatusOnVisibleDesktop =>
      'Pengaburan dihidupkan. Desktop ini menunjukkan pengaburan dalam tangkapan skrinnya sendiri, jadi kawasan yang dikaburkan kekal kabur sehingga adegan berubah.';

  @override
  String blurStatusNoOverlayDesktop(String details) {
    return 'Pengaburan tidak dapat dipaparkan di atas tetingkap lain pada desktop ini. Butiran:\n$details';
  }

  @override
  String get blurStatusShareDialog =>
      'Pilih skrin anda dalam tetingkap perkongsian skrin dan benarkannya. Waaiya hanya meminta sekali; gambar kekal pada komputer ini.';

  @override
  String blurStatusExited(String details) {
    return 'Pengaburan berhenti secara tiba-tiba. Matikan dan hidupkan semula satu pilihan pengaburan untuk mencuba lagi. Butiran:\n$details';
  }

  @override
  String get engineDetectorFailed =>
      'Pengesan nyanyian wanita tidak dimuatkan, jadi suara disenyapkan selagi pilihan itu dihidupkan.';

  @override
  String get blurStatusUncovered =>
      'Satu monitor tidak ditutup oleh pengaburan: ia tidak dikongsi dengannya, atau ia dipasang kemudian. Matikan dan hidupkan semula satu pilihan pengaburan, dan pilih setiap skrin dalam tetingkap perkongsian skrin.';

  @override
  String get blurStatusModelsMissingDesktop =>
      'Model pengaburan tiada dalam pemasangan ini, jadi ia tidak dapat menutup apa-apa; bar merah kekal di bahagian atas skrin. Pasang semula Waaiya.';

  @override
  String get diagNoteDesktop =>
      'Apa yang Waaiya lihat pada komputer ini. Salin dan berikannya kepada sesiapa yang membantu anda. Waaiya tidak menghantarnya dengan sendiri: anda yang memilih siapa yang menerimanya.';

  @override
  String get settingHoldSilenceBodyDesktop =>
      'Disyorkan. Jika penapisan berhenti dengan sendirinya (kerana ralat, bukan oleh anda), apl lain kekal senyap sehingga anda memulakan semula atau menekan Berhenti, daripada memainkan muzik tanpa tapisan.';

  @override
  String get settingStereoBodyDesktop =>
      'Mati: mono, yang kurang membebankan komputer. Hidup: memisahkan bahagian kiri dan kanan. Jika komputer terlalu perlahan untuk stereo, ia bertukar kepada mono dengan sendirinya.';

  @override
  String get linkEntryBodyDesktop =>
      'Tampal pautan YouTube, TikTok atau Instagram untuk menontonnya dengan penapis aktif, atau untuk menyimpannya tanpa muzik.';

  @override
  String get linkEntryBodyWatch =>
      'Tampal pautan YouTube, TikTok atau Instagram untuk menontonnya dalam pelayar anda dengan penapis aktif.';

  @override
  String get linkWatchNoteDesktop =>
      'Dibuka dalam pelayar anda. Waaiya memulakan penapis dahulu, jadi muzik juga dibuang di sana.';

  @override
  String get linkFilterFailed =>
      'Penapis tidak bermula, jadi pautan tidak dibuka. Mulakannya di halaman Penapis dan cuba lagi.';

  @override
  String get linkSavedVideoDesktop => 'Dalam folder Video anda: Waaiya';

  @override
  String get linkSavedAudioDesktop => 'Dalam folder Muzik anda: Waaiya';

  @override
  String get linkShowInFolder => 'Tunjuk dalam folder';

  @override
  String get linkSingingNote =>
      'Nyanyian wanita juga disenyapkan, seperti dalam tetapan anda.';

  @override
  String get singingKeepTitle => 'Kekalkan nyanyian (percubaan)';

  @override
  String get singingKeepBody =>
      'Alat muzik dibuang tetapi suara nyanyian kekal, jadi ceramah dengan nasyid di belakangnya juga mengekalkan suara nasyid; sama ada itu boleh diterima ialah pilihan anda.';

  @override
  String get singingKeepNoModel =>
      'Versi ini tiada model nyanyian, jadi bunyi kekal senyap selagi pilihan ini dihidupkan. Matikannya.';

  @override
  String get fixFilterAppsTitle => 'Aplikasi yang didengar tanpa penapis';

  @override
  String get fixFilterAppsBody =>
      'Aplikasi yang anda pilih di sini dimainkan seperti asal: tanpa penapis dan tanpa senyap. Contohnya, aplikasi panggilan video, supaya panggilan tidak lewat.';

  @override
  String get fixAddApp => 'Tambah aplikasi';

  @override
  String fixRemoveApp(Object app) {
    return 'Buang $app';
  }

  @override
  String get fixNoApps => 'Tiada aplikasi dipilih.';

  @override
  String get fixPickTitle => 'Pilih aplikasi';

  @override
  String get fixPickEmpty => 'Tiada aplikasi lain ditemui.';

  @override
  String get fixPickPlayingDesktop =>
      'Aplikasi yang sedang memainkan bunyi, dan yang telah dipilih.';

  @override
  String get fixCancel => 'Batal';

  @override
  String get fixBlurAppsTitle => 'Aplikasi tanpa kabur';

  @override
  String get fixBlurAppsBody =>
      'Tiada penutup selagi salah satu aplikasi ini memenuhi skrin, contohnya aplikasi peta atau aplikasi bank anda. Penutup kembali sebaik sahaja anda meninggalkannya, atau bila-bila masa Waaiya tidak pasti aplikasi mana yang dipaparkan.';

  @override
  String get fixBlurAppsNeedsSetup =>
      'Perlu persediaan sekali: tanpanya Waaiya tidak tahu aplikasi mana di skrin, jadi kabur kekal di mana-mana.';

  @override
  String get fixBlurAppsHelperMode =>
      'Pembantu Waaiya tidak berjalan, jadi aplikasi pada skrin tidak dapat dibaca. Kabur kekal di mana-mana sehingga pembantu dimulakan semula dari halaman Persediaan.';

  @override
  String get fixHandTitle => 'Tutup kawasan dengan tangan';

  @override
  String get fixHandBody =>
      'Semasa kabur berjalan, anda boleh menutup sebahagian skrin sendiri, contohnya gambar yang terlepas daripada kabur: tekan “Tutup kawasan” dan seret jari anda di atasnya. Ia kekal tertutup sehingga anda membuangnya atau kabur berhenti.';

  @override
  String get fixHandNotRunning =>
      'Tersedia semasa kabur berjalan: penapisan hidup dan satu pilihan kabur hidup.';

  @override
  String get fixCoverArea => 'Tutup kawasan';

  @override
  String fixRemoveCovers(Object count) {
    return 'Buang penutup tangan ($count)';
  }

  @override
  String get fixNoteTitle => 'Catat kesilapan';

  @override
  String get fixNoteBody =>
      'Apabila Waaiya tersilap, tekan apa yang berlaku, contohnya “Muzik terlepas”. Catatan menyimpan masa, aplikasi dan tetapan, untuk membantu mencari puncanya. Ia kekal pada peranti ini dan tidak pernah dihantar.';

  @override
  String get fixMissedSound => 'Muzik terlepas';

  @override
  String get fixWrongSound => 'Suara terbuang secara silap';

  @override
  String get fixMissedScreen => 'Ada yang tidak ditutup';

  @override
  String get fixWrongScreen => 'Ditutup secara silap';

  @override
  String fixNoted(Object count) {
    return 'Dicatat. Catatan pada peranti ini: $count.';
  }

  @override
  String fixNotesCount(Object count) {
    return 'Catatan pada peranti ini: $count';
  }

  @override
  String get fixNotesShow => 'Tunjukkan catatan';

  @override
  String get fixNotesDelete => 'Padam catatan';

  @override
  String get fixNotesDeleteAsk =>
      'Padam semua catatan? Ini tidak boleh dibatalkan.';

  @override
  String get fixNotesTitle => 'Catatan kesilapan';

  @override
  String get worshipTitle => 'Waktu solat';

  @override
  String get worshipBody =>
      'Pilihan. Dikira pada telefon ini daripada tempat yang anda pilih. Tiada apa-apa dihantar.';

  @override
  String worshipPlace(Object place) {
    return 'Tempat: $place';
  }

  @override
  String get worshipPlaceNone => 'Tempat: belum dipilih';

  @override
  String get worshipChoose => 'Pilih';

  @override
  String get worshipPlaceSearch => 'Cari bandar';

  @override
  String get worshipPlaceNoMatch =>
      'Bandar tidak dijumpai. Anda boleh memasukkan koordinat sebagai ganti.';

  @override
  String get worshipPlaceCustom => 'Masukkan koordinat';

  @override
  String get worshipLat => 'Latitud (utara +, selatan −)';

  @override
  String get worshipLon => 'Longitud (timur +, barat −)';

  @override
  String get worshipZone => 'Zon waktu, contohnya Asia/Kuala_Lumpur';

  @override
  String get worshipCustomInvalid => 'Semak nombor dan zon waktu.';

  @override
  String get worshipPlaceInvalid =>
      'Tempat ini tidak boleh digunakan. Pilih semula.';

  @override
  String worshipMethod(Object method) {
    return 'Kiraan: $method';
  }

  @override
  String get worshipMethodTitle => 'Kaedah kiraan';

  @override
  String get worshipMethodNote =>
      'Dipilih mengikut negara bandar itu. Pilih yang diikuti masjid anda.';

  @override
  String worshipAsr(Object rule) {
    return 'Asar: $rule';
  }

  @override
  String get worshipAsrTitle => 'Waktu Asar';

  @override
  String get worshipAsrStandard => 'Jumhur (Syafie, Maliki, Hanbali)';

  @override
  String get worshipAsrHanafi => 'Hanafi';

  @override
  String get worshipMethodMwl => 'Liga Dunia Islam';

  @override
  String get worshipMethodIsna => 'Islamic Society of North America (ISNA)';

  @override
  String get worshipMethodEgypt => 'Pihak Berkuasa Ukur Am Mesir';

  @override
  String get worshipMethodUmmAlQura => 'Umm al-Qura, Makkah';

  @override
  String get worshipMethodKarachi => 'Universiti Sains Islam, Karachi';

  @override
  String get worshipMethodTehran => 'Institut Geofizik, Universiti Tehran';

  @override
  String get worshipMethodGulf => 'Rantau Teluk';

  @override
  String get worshipMethodKuwait => 'Kuwait';

  @override
  String get worshipMethodQatar => 'Qatar';

  @override
  String get worshipMethodSingapore => 'Singapura (MUIS)';

  @override
  String get worshipMethodTurkey => 'Turki (Diyanet)';

  @override
  String get worshipMethodFrance => 'Perancis (UOIF, 12°)';

  @override
  String get worshipMethodMorocco => 'Maghribi (Kementerian Habous)';

  @override
  String get worshipMethodIndonesia => 'Indonesia (Kemenag)';

  @override
  String get worshipMethodMalaysia => 'Malaysia (JAKIM)';

  @override
  String get worshipMethodDubai => 'Dubai';

  @override
  String get worshipToday => 'Hari ini';

  @override
  String get worshipNoTimes =>
      'Tiada waktu solat di sini hari ini: matahari tidak terbit atau tidak terbenam.';

  @override
  String get worshipSilentTitle => 'Senyap pada waktu solat';

  @override
  String get worshipSilentBody =>
      'Pada setiap waktu solat, telefon menjadi senyap (Jangan Ganggu) untuk minit di bawah, kemudian kembali seperti asal. Contohnya, dari Zohor pada 12:00 hingga 12:20.';

  @override
  String worshipSilentMinutes(Object minutes) {
    return 'Senyap selama: $minutes minit';
  }

  @override
  String get worshipMuteTitle => 'Senyapkan media ketika azan';

  @override
  String get worshipMuteBody =>
      'Pada setiap waktu solat, bunyi media (video, audio, permainan) disenyapkan untuk minit di bawah. Pemberitahuan boleh menyahsenyapkannya serta-merta.';

  @override
  String worshipMuteMinutes(Object minutes) {
    return 'Disenyapkan selama: $minutes minit';
  }

  @override
  String get worshipMinutesTitle => 'Tempoh';

  @override
  String worshipMinutesOption(Object minutes) {
    return '$minutes minit';
  }

  @override
  String get worshipNeedPlace => 'Pilih tempat dahulu.';

  @override
  String worshipNext(Object prayer, Object time) {
    return 'Seterusnya: $prayer pukul $time';
  }

  @override
  String worshipSilentNow(Object time) {
    return 'Senyap hingga $time.';
  }

  @override
  String worshipMutedNow(Object time) {
    return 'Media disenyapkan hingga $time.';
  }

  @override
  String get worshipDndNeeded =>
      'Benarkan Waaiya mengubah Jangan Ganggu, jika tidak telefon tidak boleh senyap.';

  @override
  String get worshipAllow => 'Benarkan';

  @override
  String get worshipExactNeeded =>
      'Penggera & peringatan tidak dibenarkan untuk Waaiya, jadi setiap perubahan mungkin lewat sehingga 10 minit, atau lebih semasa telefon tidur.';

  @override
  String get worshipNotificationsNeeded =>
      'Pemberitahuan dimatikan: anda tidak akan nampak bila telefon senyap atau kembali.';

  @override
  String get worshipTonesTitle => 'Nada dering dan bunyi pemberitahuan ringkas';

  @override
  String get worshipTonesBody =>
      'Waaiya tidak dapat menapis nada dering atau bunyi pemberitahuan, hanya menggantikannya. Pilih nada ringkas tanpa muzik:';

  @override
  String worshipToneRing(Object number) {
    return 'Nada dering ringkas $number';
  }

  @override
  String worshipToneNotification(Object number) {
    return 'Bunyi pemberitahuan ringkas $number';
  }

  @override
  String get worshipTonePlay => 'Main';

  @override
  String get worshipToneSet => 'Guna';

  @override
  String get worshipToneInUse => 'Digunakan';

  @override
  String get worshipToneDone => 'Selesai.';

  @override
  String get worshipTonePermission =>
      'Benarkan Waaiya mengubah suai tetapan sistem, kembali, dan ketik semula.';

  @override
  String get worshipToneFailed =>
      'Telefon ini tidak membenarkan Waaiya mengubahnya. Dalam tetapan Bunyi, pilih nada bernama “Waaiya plain”.';

  @override
  String get worshipOpenSound => 'Buka tetapan Bunyi';

  @override
  String get worshipSmsTitle => 'Balas panggilan dengan SMS semasa solat';

  @override
  String get worshipSmsBody =>
      'Dalam minit senyap selepas setiap waktu solat, panggilan yang dibiarkan berdering menerima satu SMS. Sekali bagi setiap nombor bagi setiap solat; tidak sekali-kali kepada nombor tersembunyi atau kod pendek.';

  @override
  String worshipSmsDelay(Object seconds) {
    return 'Selepas: $seconds saat berdering';
  }

  @override
  String get worshipSmsDelayTitle => 'Saat berdering sebelum SMS';

  @override
  String worshipSmsSecondsOption(Object seconds) {
    return '$seconds saat';
  }

  @override
  String worshipSmsText(Object text) {
    return 'Mesej: $text';
  }

  @override
  String get worshipSmsTextTitle => 'Mesej anda';

  @override
  String get worshipSmsTextDefault => 'Guna lalai';

  @override
  String get worshipSmsCost =>
      'Setiap balasan ialah SMS biasa daripada SIM anda, pada harga pelan anda. Tiada apa-apa dihantar semasa perayauan.';

  @override
  String get worshipSmsRoaming => 'Sedang merayau: tiada SMS dihantar.';

  @override
  String get worshipSmsLogTitle =>
      'Balasan dihantar (disimpan dalam telefon ini sahaja)';

  @override
  String get worshipContinue => 'Teruskan';

  @override
  String get worshipWhyDnd =>
      'Untuk menyenyapkan telefon pada waktu solat, benarkan akses Jangan Ganggu untuk Waaiya pada halaman seterusnya.';

  @override
  String get worshipWhyExact =>
      'Untuk bertindak tepat pada masanya, benarkan Waaiya menetapkan penggera & peringatan pada halaman seterusnya. Tanpanya, perubahan mungkin lewat sehingga 10 minit.';

  @override
  String get worshipWhyNotifications =>
      'Benarkan pemberitahuan supaya anda nampak setiap perubahan dan boleh membatalkannya.';

  @override
  String get worshipWhyWrite =>
      'Untuk menukar nada dering atau bunyi pemberitahuan, benarkan Waaiya mengubah suai tetapan sistem pada halaman seterusnya.';

  @override
  String get worshipWhyPhone =>
      'Untuk mengetahui panggilan sedang berdering dan nombornya, Waaiya memerlukan kebenaran Telefon dan Log panggilan. Tiada apa-apa keluar dari telefon kecuali balasan anda.';

  @override
  String get worshipWhySms =>
      'Untuk menghantar balasan anda, Waaiya memerlukan kebenaran menghantar SMS. Ia hanya menghantar balasan itu, paling banyak sekali bagi setiap nombor bagi setiap solat.';

  @override
  String get worshipMissingDnd =>
      'Akses Jangan Ganggu tidak dibenarkan, jadi senyap kekal dimatikan.';

  @override
  String get worshipMissingPhone =>
      'Kebenaran Telefon dan Log panggilan tidak diberikan, jadi balasan SMS kekal dimatikan.';

  @override
  String get worshipMissingSms =>
      'Kebenaran menghantar SMS tidak diberikan, jadi balasan SMS kekal dimatikan.';

  @override
  String get worshipTryAgain => 'Cuba lagi';

  @override
  String get protectTitle => 'Perlindungan untuk saat lemah';

  @override
  String get protectBody =>
      'Untuk saat lemah apabila anda mungkin mahu mematikan penapis. Pilih masa menunggu sekarang, semasa anda tenang: butang henti tidak terus menghentikan penapis, dan anda membuat keputusan semula selepas masa itu tamat. Ibu bapa juga boleh menetapkan PIN.';

  @override
  String protectDelay(Object value) {
    return 'Tunggu sebelum mematikan: $value';
  }

  @override
  String get protectDelayTitle => 'Tunggu sebelum mematikan';

  @override
  String get protectDelayBody =>
      'Contohnya dengan 30 minit: anda menekan butang untuk berhenti, tetapi penapis terus berfungsi. Selepas 30 minit, halaman ini bertanya sama ada anda masih mahu berhenti. Tekan “Sahkan” dalam masa 15 minit dan ia berhenti; jika tidak, tiada apa yang berubah. Begitu juga untuk mematikan penutup atau perlindungan lain. Menghidupkan sesuatu sentiasa berlaku serta-merta.';

  @override
  String get protectDelayOff => 'Tiada';

  @override
  String get protectDelay1m => '1 minit';

  @override
  String get protectDelay5m => '5 minit';

  @override
  String get protectDelay15m => '15 minit';

  @override
  String get protectDelay30m => '30 minit';

  @override
  String get protectDelay1h => '1 jam';

  @override
  String get protectDelay4h => '4 jam';

  @override
  String get protectDelay24h => '24 jam';

  @override
  String protectDelayOther(Object minutes) {
    return '$minutes minit';
  }

  @override
  String get protectPinNone => 'PIN: belum ditetapkan';

  @override
  String get protectPinIsSet => 'PIN: ditetapkan';

  @override
  String get protectPinSet => 'Tetapkan PIN';

  @override
  String get protectPinRemove => 'Buang';

  @override
  String get protectPinBody =>
      'Dengan PIN, menghentikan penapis atau mematikan mana-mana perlindungan akan meminta PIN dahulu. Contohnya, ibu bapa menetapkan PIN supaya anak tidak boleh mematikan penapis dalam Waaiya (apa yang tidak dapat dihalangnya disenaraikan di bawah). Menukar masa menunggu atau PIN juga memintanya.';

  @override
  String get protectPinForgot =>
      'Tulis PIN di tempat yang selamat: jika terlupa, tiada cara untuk menetapkannya semula. Satu-satunya jalan ialah mengosongkan data Waaiya atau memasangnya semula, yang juga memadam semua tetapannya.';

  @override
  String get protectPinTitle => 'Masukkan PIN';

  @override
  String get protectPinNewTitle => 'Pilih PIN';

  @override
  String get protectPinChangeTitle => 'Tukar PIN';

  @override
  String get protectPinCurrent => 'PIN semasa';

  @override
  String get protectPinNew => 'PIN baharu (4 hingga 8 digit)';

  @override
  String get protectPinAgain => 'PIN baharu sekali lagi';

  @override
  String get protectPinBad => 'Gunakan 4 hingga 8 digit.';

  @override
  String get protectPinDiffer => 'Kedua-dua PIN baharu tidak sama.';

  @override
  String protectPinWrong(Object count) {
    return 'PIN salah. Cubaan yang tinggal sebelum rehat: $count.';
  }

  @override
  String protectLocked(Object time) {
    return 'Terlalu banyak cubaan salah. Cuba lagi pada $time.';
  }

  @override
  String get protectOk => 'OK';

  @override
  String get protectCancel => 'Batal';

  @override
  String get protectCancelChange => 'Batalkan perubahan';

  @override
  String get protectConfirm => 'Sahkan';

  @override
  String protectPending(Object time, Object what) {
    return '$what: menunggu hingga $time. Kemudian sahkan di “Tetapan”.';
  }

  @override
  String protectReady(Object time, Object what) {
    return '$what: masa menunggu sudah tamat. Masih mahukannya? Tekan “Sahkan” sebelum $time; jika tidak, tiada apa yang berubah.';
  }

  @override
  String get protectWaitTitle => 'Perubahan ini menunggu';

  @override
  String protectWaitBody(Object time, Object what) {
    return '$what tidak berlaku sekarang. Pada $time, jika anda masih mahukannya, sahkan di “Tetapan” dalam masa 15 minit. Jika anda tidak berbuat apa-apa, tiada apa yang berubah.';
  }

  @override
  String get protectWaitStart => 'Mula menunggu';

  @override
  String protectAlreadyWaiting(Object time) {
    return 'Sudah menunggu hingga $time.';
  }

  @override
  String protectStarted(Object time) {
    return 'Menunggu hingga $time. Kemudian sahkan di “Tetapan”.';
  }

  @override
  String protectTomorrow(Object time) {
    return 'esok pada $time';
  }

  @override
  String get protectHeldBack =>
      'Bukan sekarang: tetapan perlindungan anda membuat perubahan ini menunggu, atau meminta PIN.';

  @override
  String get protectLimits =>
      'Apa yang tidak dapat dihalang: memulakan semula telefon (penapisan tidak bermula semula dengan sendiri), henti paksa, nyahpasang, mengosongkan data Waaiya dan tetapan Android sendiri. Menyekatnya memerlukan kebenaran khas Android yang tidak digunakan oleh Waaiya. Ini melindungi daripada saat lemah, bukan daripada orang yang berazam.';

  @override
  String get protectLimitsDesktop =>
      'Apa yang tidak dapat dihalang: arahan waaiya dalam terminal, membuang Waaiya atau memadam folder tetapannya. Ini melindungi daripada saat lemah, bukan daripada orang yang berazam.';

  @override
  String get protectLimitsWindows =>
      'Apa yang tidak dapat dihalang: arahan waaiya-filter.exe dalam terminal, membuang Waaiya atau memadam folder tetapannya. Ini melindungi daripada saat lemah, bukan daripada orang yang berazam.';

  @override
  String get protectWhatStop => 'Hentikan penapis';

  @override
  String protectWhatOff(Object name) {
    return 'Matikan: $name';
  }

  @override
  String protectWhatOn(Object name) {
    return 'Hidupkan: $name';
  }

  @override
  String protectWhatApps(Object name) {
    return 'Tambah aplikasi ke: $name';
  }

  @override
  String get protectWhatStrictness => 'Jadikan kabur kurang ketat';

  @override
  String get protectWhatGender => 'Tukar siapa yang menggunakan Waaiya';

  @override
  String get protectWhatTarget => 'Tukar siapa yang dikaburkan';

  @override
  String get protectWhatStrength => 'Jadikan kabur lebih ringan';

  @override
  String protectWhatDelay(Object value) {
    return 'Tukar masa tunggu sebelum mematikan kepada: $value';
  }

  @override
  String get protectWhatPinChange => 'Tukar PIN';

  @override
  String get protectWhatPinClear => 'Buang PIN';

  @override
  String get protectWhatSetting => 'Tukar tetapan';

  @override
  String get onboardBodyDesktop =>
      'Waaiya membuang alat muzik daripada bunyi apl pada komputer ini. Percakapan dan bacaan al-Quran dikekalkan. Suara nyanyian turut dibuang.';

  @override
  String get worshipUseLocation => 'Guna lokasi saya';

  @override
  String get worshipWhyLocation =>
      'Untuk mencari waktu solat di tempat anda, Waaiya membaca anggaran lokasi telefon ini sekali, sekarang. Ia disimpan dalam telefon sebagai tempat anda dan tidak dihantar ke mana-mana.';

  @override
  String get worshipLocating => 'Mencari lokasi anda…';

  @override
  String get worshipLocationDenied =>
      'Lokasi tidak dibenarkan. Anda boleh mencari bandar anda.';

  @override
  String get worshipLocationOff =>
      'Lokasi dimatikan pada telefon ini. Hidupkan dan cuba lagi, atau cari bandar anda.';

  @override
  String get worshipLocationSettings => 'Tetapan lokasi';

  @override
  String get worshipLocationFailed =>
      'Lokasi anda tidak dapat ditemui. Cuba lagi sebentar lagi, atau cari bandar anda.';

  @override
  String worshipPlaceNear(Object city) {
    return 'berhampiran $city';
  }

  @override
  String worshipHabousNote(Object city) {
    return 'Waktu yang dikira agar sepadan dengan jadual Kementerian Wakaf dan Hal Ehwal Islam (Habous) bagi $city.';
  }

  @override
  String get trayOpen => 'Buka Waaiya';

  @override
  String get trayQuit => 'Keluar';

  @override
  String get engineErrorAutostartBlocked =>
      'Windows tidak membenarkan Waaiya bermula semasa log masuk. Hidupkan Waaiya dalam Tetapan › Aplikasi › Permulaan, kemudian hidupkan pilihan ini semula.';

  @override
  String get engineErrorAutostartPolicy =>
      'Tetapan komputer ini, yang dipilih oleh pentadbirnya, tidak membenarkan Waaiya bermula semasa log masuk.';

  @override
  String get notifTextTitle => 'Tunjukkan teks pemberitahuan semasa menapis';

  @override
  String get notifTextBody =>
      'Android menyembunyikan isi pemberitahuan selagi mana-mana apl merakam seluruh skrin, dan penapisan dikira begitu. Hidup: Waaiya mengangkat perlindungan ini hanya semasa menapis, supaya anda boleh membaca pemberitahuan. Semasa ia diangkat, perkongsian skrin lain pada masa yang sama juga boleh menunjukkan pemberitahuan dan kod anda kepada orang lain.';

  @override
  String get notifTextNextStart =>
      'Hentikan dan mulakan semula penapisan supaya perubahan ini berkuat kuasa.';

  @override
  String get notifTextRefused =>
      'Telefon ini menolak perubahan. Hidupkan sendiri “Lumpuhkan perlindungan perkongsian skrin” dalam Pilihan pembangun.';

  @override
  String get notifTextByHand =>
      'Ditunjukkan: perlindungan Android dimatikan dalam Pilihan pembangun (“Lumpuhkan perlindungan perkongsian skrin”). Ia kekal mati untuk setiap perkongsian skrin sehingga anda menghidupkannya semula di sana.';

  @override
  String get notifTextHowTo =>
      'Android menyembunyikan isi pemberitahuan semasa Waaiya menapis. Selepas persediaan sekali, Waaiya menunjukkannya: perlindungan ini diangkat hanya semasa menapis.';

  @override
  String get notifTextOpenDev => 'Buka Pilihan pembangun';

  @override
  String get notifTextLockNote =>
      'Pada telefon ini Android juga menghentikan penapisan apabila skrin dikunci, dan apl lain kekal senyap sehingga anda mengetik Sambung. Persediaan juga menghalangnya.';

  @override
  String get notifTextHandOptional =>
      'Pilihan, tanpa persediaan: hidupkan “Lumpuhkan perlindungan perkongsian skrin” dalam Pilihan pembangun. Ia kemudian kekal mati untuk setiap perkongsian skrin, dan sesetengah telefon tiada suis ini.';

  @override
  String get notifTextForced =>
      'Hidup: pada telefon ini Android bertanya sebelum setiap permulaan, lalu akan menghentikan penapisan setiap kali skrin dikunci. Waaiya mengangkat perlindungan ini semasa menapis, jadi teks pemberitahuan juga ditunjukkan. Semasa ia diangkat, perkongsian skrin lain pada masa yang sama juga boleh menunjukkan pemberitahuan dan kod anda kepada orang lain.';

  @override
  String get oneAppTitle => 'Semasa mula: “Kongsi satu apl”, kemudian Waaiya';

  @override
  String get oneAppBody =>
      'Apabila Android bertanya apa yang hendak dikongsi, pilih “Kongsi satu apl”, kemudian Waaiya. Apl lain masih ditapis, pemberitahuan kekal boleh dibaca, dan penapisan terus berjalan apabila skrin dikunci. Dengan seluruh skrin, Android menyembunyikan teks pemberitahuan dan menghentikan penapisan setiap kali skrin dikunci.';

  @override
  String get oneAppPair =>
      'Supaya Waaiya berfungsi sepenuhnya, gandingkannya sekali dengan Penyahpepijatan wayarles di halaman Persediaan: muzik asal juga akan disenyapkan, dan Android berhenti bertanya pada setiap permulaan.';

  @override
  String get notifTextOneApp =>
      'Ditunjukkan apabila anda memilih “Kongsi satu apl”, kemudian Waaiya, semasa mula. Dengan seluruh skrin Android menyembunyikannya; selepas persediaan sekali, Waaiya mengangkatnya semasa menapis.';

  @override
  String get blurNeedsRestart =>
      'Hentikan dan mulakan semula penapisan untuk menggunakan kabur: ia memerlukan seluruh skrin, dan penapisan ini bermula dengan pilihan “Kongsi satu apl”.';

  @override
  String get micOpenSettings =>
      'Buka tetapan Waaiya untuk membenarkan mikrofon';

  @override
  String get keepRunningTitle => 'Biarkan Waaiya terus berjalan';

  @override
  String get keepRunningBattery =>
      'Telefon ini mungkin menutup Waaiya selepas beberapa ketika untuk menjimatkan bateri, lalu penapisan berhenti. Dalam tetapan Waaiya, di bawah Bateri, pilih “Tanpa had”. Pada Xiaomi, Redmi dan POCO: “Tiada sekatan”, dan hidupkan juga Mula automatik.';

  @override
  String get keepRunningNotifications =>
      'Pemberitahuan Waaiya dimatikan, jadi ia tidak dapat memberitahu anda apabila penapisan berhenti. Hidupkannya dalam tetapan Waaiya.';

  @override
  String get keepRunningOpen => 'Buka tetapan Waaiya';

  @override
  String get lockAskTitle => 'Teruskan menapis apabila skrin dikunci?';

  @override
  String get lockTitle => 'Teruskan menapis apabila skrin dikunci';

  @override
  String get lockBody =>
      'Pada telefon ini Android bertanya sebelum setiap permulaan, kemudian menghentikan penapisan setiap kali skrin dikunci. Waaiya boleh mengelakkannya dengan menarik balik perlindungan perkongsian skrin Android semasa menapis, dan memulihkannya apabila penapisan berhenti. Selagi ia ditarik balik, perkongsian skrin lain pada masa yang sama (panggilan video, misalnya) juga boleh menunjukkan pemberitahuan anda. Perubahan berkuat kuasa pada permulaan seterusnya.';

  @override
  String get lockYes => 'Teruskan menapis';

  @override
  String get lockNo => 'Henti setiap kali dikunci';

  @override
  String get sendToSupport => 'Hantar kepada Waaiya';

  @override
  String get stateTooSlowNoLinks =>
      'Telefon ini terlalu perlahan untuk menapis bunyi secara langsung, jadi bunyi terputus-putus.';

  @override
  String get startNoSetupBodyNoLinks =>
      'Persediaan sekali sahaja belum dibuat. Tanpanya Waaiya tidak dapat menyenyapkan bunyi asal: anda akan mendengar muzik dan bunyi yang ditapis serentak.';

  @override
  String protectDelayLongAsk(String value) {
    return 'Pilih masa menunggu $value? Mulai sekarang, mematikan penapis atau sebarang perlindungan menunggu $value, begitu juga memendekkan masa menunggu ini.';
  }

  @override
  String get keepRunningKilled =>
      'Android menutup Waaiya semasa ia menapis, jadi bunyi tidak lagi ditapis.';

  @override
  String get reportProblem => 'Laporkan masalah';

  @override
  String get onboardBodyTv =>
      'Waaiya membuang alat muzik daripada bunyi apl pada TV ini. Percakapan dan bacaan al-Quran dikekalkan. Suara nyanyian turut dibuang.';

  @override
  String get stateTooSlowTv =>
      'TV ini terlalu perlahan untuk menapis bunyi secara langsung, jadi bunyi terputus-putus.';

  @override
  String get computerTv =>
      'Pada TV: hidupkan Penyahpepijatan USB dalam Pilihan pembangun TV. Pada komputer dalam Wi-Fi yang sama, dengan adb dipasang, jalankan “adb connect” diikuti alamat IP TV (Tetapan → Rangkaian), terima soalan pada TV, kemudian jalankan:';
}
