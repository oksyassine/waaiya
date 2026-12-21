// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Waaiya';

  @override
  String get tagline =>
      'Menghapus alat musik dari suara aplikasi Anda dan mempertahankan suara bicara serta tilawah.';

  @override
  String get onboardTitle => 'Selamat datang';

  @override
  String get onboardBody =>
      'Waaiya menghapus alat musik dari suara aplikasi di ponsel ini. Suara bicara dan tilawah Al-Quran tetap terdengar. Suara nyanyian juga dihapus.';

  @override
  String get onboardQuestion => 'Saya';

  @override
  String get genderMan => 'Laki-laki';

  @override
  String get genderWoman => 'Perempuan';

  @override
  String get onboardWhy =>
      'Ini hanya menentukan setelan tambahan yang Anda lihat. Misalnya, “Bisukan nyanyian perempuan” hanya ditawarkan kepada laki-laki. Anda bisa mengubahnya nanti.';

  @override
  String get stateOnTitle => 'Filter aktif';

  @override
  String get stateOffTitle => 'Filter nonaktif';

  @override
  String get stateStarting => 'Memulai…';

  @override
  String stateOnDetail(int delayMs) {
    return 'Memfilter suara aplikasi Anda. Suara terlambat sekitar $delayMs milidetik (1000 milidetik sama dengan satu detik).';
  }

  @override
  String get stateOffDetail => 'Tekan tombol untuk memulai.';

  @override
  String get stateModelFailed =>
      'Filter tidak bisa dimuat, jadi suara dibisukan alih-alih diputar tanpa filter.';

  @override
  String get stateCaptureDenied =>
      'Izin mikrofon diperlukan untuk menerima suara aplikasi lain.';

  @override
  String get stateStoppedBySystem =>
      'Android menghentikan filter. Tekan tombol untuk memulai lagi.';

  @override
  String get stateSilencedTitle => 'Filter berhenti';

  @override
  String get stateSilenced =>
      'Filter berhenti: aplikasi lain dibisukan. Tekan tombol untuk memulai lagi, atau Berhenti untuk mendengarnya tanpa filter.';

  @override
  String get releaseSilence => 'Berhenti: dengar aplikasi tanpa filter';

  @override
  String get powerStartCd => 'Mulai filter';

  @override
  String get powerStopCd => 'Hentikan filter';

  @override
  String get captureHint =>
      'Android akan meminta untuk membagikan layar Anda. Tidak ada yang direkam atau dikirim.';

  @override
  String get needRecordAudio =>
      'Waaiya memerlukan izin mikrofon untuk menerima suara aplikasi lain. Waaiya tidak pernah merekam Anda.';

  @override
  String get setupBannerTitle => 'Satu langkah lagi';

  @override
  String get setupBannerBody =>
      'Tanpa penyiapan satu kali, Anda akan mendengar musik dan suara yang difilter secara bersamaan.';

  @override
  String get step1Title => 'Instal Shizuku';

  @override
  String get step1Body => 'Aplikasi bantu gratis dari Play Store.';

  @override
  String get step1Action => 'Dapatkan Shizuku';

  @override
  String get step2Title => 'Jalankan Shizuku';

  @override
  String get step2Body =>
      'Shizuku berjalan lewat Wi-Fi dengan proses debug nirkabel Android. Ketuk tombol untuk melihat langkahnya, lalu kembali ke sini.';

  @override
  String get step2Action => 'Buka Shizuku';

  @override
  String get step2Update => 'Perbarui Shizuku';

  @override
  String get step2TooOld =>
      'Versi Shizuku Anda terlalu lama. Perbarui dari Play Store.';

  @override
  String get step2Denied =>
      'Shizuku diatur untuk selalu menolak Waaiya. Di Shizuku, izinkan Waaiya di daftar aplikasi.';

  @override
  String get step3Title => 'Beri izin';

  @override
  String get step3Body => 'Sekali ketuk, lalu pilih “Izinkan”.';

  @override
  String get step3Action => 'Beri izin';

  @override
  String get step3Busy => 'Menyiapkan…';

  @override
  String get setupDoneRestart =>
      'Selesai. Hentikan lalu mulai filter sekali untuk menerapkannya.';

  @override
  String setupFailed(String details) {
    return 'Penyiapan tidak selesai. Detail:\n$details';
  }

  @override
  String get shizukuRefused =>
      'Izin Shizuku ditolak. Ketuk tombol untuk mencoba lagi.';

  @override
  String get setupSlow =>
      'Shizuku butuh waktu lebih lama dari biasanya. Tunggu saja: di beberapa ponsel, aplikasi bantunya butuh hingga satu menit untuk berjalan pertama kali.';

  @override
  String get setupTimeout =>
      'Shizuku tidak menjawab dalam 2 menit. Buka Shizuku, pastikan tertulis bahwa Shizuku sedang berjalan, lalu ketuk tombol lagi. Jika penyiapan selesai nanti, layar ini akan diperbarui sendiri.';

  @override
  String get setupRefusedXiaomi =>
      'Ponsel ini menolak izinnya. Di Xiaomi, Redmi, dan POCO, aktifkan “USB debugging (Security settings)” (Proses debug USB (Setelan keamanan)) di Opsi developer (Anda akan diminta masuk ke akun Xiaomi), lalu coba lagi.';

  @override
  String get setupRefusedColoros =>
      'Ponsel ini menolak izinnya. Di OPPO, OnePlus, dan realme, di Opsi developer, aktifkan “Disable permission monitoring” (Nonaktifkan pemantauan izin) (di versi terbaru namanya “Disable system optimization” (Nonaktifkan pengoptimalan sistem), dan mungkin hanya muncul jika bahasa ponsel diatur ke Inggris). Untuk menemukannya, telusuri “permission” di Setelan. Lalu coba lagi.';

  @override
  String get setupNoteXiaomi =>
      'Xiaomi, Redmi, dan POCO: jika notifikasi tidak punya kolom untuk mengetik kode, ubah gaya notifikasi menjadi “Android” di setelan notifikasi, atau ketik kode di Waaiya dengan layar terpisah.';

  @override
  String get stepDoneCd => 'Selesai';

  @override
  String stepTodoCd(int step) {
    return 'Langkah $step';
  }

  @override
  String get computerToggle => 'Gunakan komputer saja';

  @override
  String get computerWeb =>
      'Paling mudah: di komputer, buka waaiya.mssid.org/usb di Chrome atau Edge, aktifkan Proses debug USB, lalu sambungkan ponsel dengan kabel. Tidak perlu memasang apa pun, dan juga berfungsi di Android 10. Atau, jika adb sudah terpasang:';

  @override
  String get computerBody =>
      'Aktifkan Proses debug USB, sambungkan ponsel, lalu jalankan:';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Disalin';

  @override
  String get computerNote =>
      'Baris kedua opsional: baris ini menghilangkan pertanyaan berbagi layar di setiap awal.';

  @override
  String get settingsTitle => 'Setelan';

  @override
  String get settingSilenceTitle => 'Bisukan aplikasi yang menghalangi filter';

  @override
  String get settingSilenceBody =>
      'Disarankan. Beberapa aplikasi tidak mengizinkan suaranya difilter; ini membisukannya agar musik tidak lolos.';

  @override
  String get settingHoldSilenceTitle =>
      'Tetap bisukan aplikasi jika filter berhenti sendiri';

  @override
  String get settingHoldSilenceBody =>
      'Disarankan. Jika Android yang menghentikan filter (bukan Anda), aplikasi lain tetap bisu sampai Anda memulai lagi atau mengetuk Berhenti, bukannya memutar musik tanpa filter. Memerlukan penyiapan satu kali.';

  @override
  String get settingStereoTitle => 'Suara stereo';

  @override
  String get settingStereoBody =>
      'Nonaktif: mono, yang memakai sekitar separuh baterai dan lancar di lebih banyak ponsel. Aktif: memisahkan sisi kiri dan kanan. Jika ponsel terlalu lambat untuk stereo, otomatis beralih ke mono.';

  @override
  String get settingSingingTitle => 'Bisukan nyanyian perempuan';

  @override
  String get settingSingingBody =>
      'Misalnya, lagu yang dinyanyikan perempuan dibisukan, tetapi perempuan yang sedang berceramah tetap terdengar.';

  @override
  String get settingSingingNoModel =>
      'Versi ini tidak punya pendeteksi nyanyian, jadi semua suara orang dibisukan selama opsi ini aktif.';

  @override
  String get settingRestart =>
      'Hentikan lalu mulai filter untuk menerapkan perubahan.';

  @override
  String get settingGenderTitle => 'Saya';

  @override
  String get change => 'Ubah';

  @override
  String get playerTitle => 'Video dengan suara dan gambar yang sinkron';

  @override
  String get playerBody =>
      'Bagikan video ke Waaiya (atau gunakan “Buka dengan”) untuk menontonnya dengan filter, dengan suara dan gambar yang sinkron, tanpa jeda filter langsung.';

  @override
  String get licences => 'Lisensi sumber terbuka';

  @override
  String get licencesIntro =>
      'Waaiya adalah perangkat lunak bebas dengan lisensi GNU Affero General Public License v3 atau yang lebih baru. Kode sumber: https://github.com/oksyassine/waaiya';

  @override
  String get licencesCc =>
      'Creative Commons Attribution 4.0 (data pelatihan): https://creativecommons.org/licenses/by/4.0/';

  @override
  String get licencesFull => 'Teks lengkap';

  @override
  String get back => 'Kembali';

  @override
  String get linkEntryTitle => 'Buka tautan';

  @override
  String get linkEntryBody =>
      'Tempel tautan YouTube, TikTok, atau Instagram untuk menontonnya atau menyimpannya tanpa musik.';

  @override
  String get linkTitle => 'Buka tautan';

  @override
  String get linkHint => 'https://… (YouTube, TikTok, Instagram…)';

  @override
  String get linkFieldLabel => 'Tautan video atau audio';

  @override
  String get linkPaste => 'Tempel';

  @override
  String get linkOpen => 'Buka';

  @override
  String get linkResolving => 'Membuka tautan…';

  @override
  String linkMeta(String first, String second) {
    return '$first · $second';
  }

  @override
  String get linkWatch => 'Tonton tanpa musik';

  @override
  String get linkSave => 'Simpan tanpa musik';

  @override
  String get linkListen => 'Dengarkan tanpa musik';

  @override
  String get linkAudioOnly =>
      'Video dari tautan ini belum bisa dibuka: hanya suaranya.';

  @override
  String get linkDownloading => 'Mendownload…';

  @override
  String get linkFiltering => 'Menghapus musik…';

  @override
  String get linkCancel => 'Batal';

  @override
  String get linkCancelled => 'Dibatalkan. Tidak ada yang disimpan.';

  @override
  String get linkTimedOut =>
      'Android menghentikan penyimpanan: Android hanya mengizinkan pekerjaan seperti ini beberapa jam sehari. Tidak ada yang disimpan; buka Waaiya dan coba lagi.';

  @override
  String get linkExportFailed =>
      'Tidak bisa menyimpan yang ini. Tidak ada yang disimpan.';

  @override
  String get linkSaved => 'Disimpan tanpa musik';

  @override
  String get linkSavedVideo => 'Di galeri Anda: Movies › Waaiya';

  @override
  String get linkSavedAudio => 'Di musik Anda: Music › Waaiya';

  @override
  String get linkPlay => 'Putar';

  @override
  String get linkShare => 'Bagikan';

  @override
  String get linkShareNote => 'Hanya bagikan video yang boleh Anda bagikan.';

  @override
  String get linkLive => 'Siaran langsung tidak bisa disimpan.';

  @override
  String get linkBusy =>
      'Video lain sedang disimpan. Harap tunggu sampai selesai.';

  @override
  String get linkInvalid => 'Tempel tautan web (yang diawali https://).';

  @override
  String get linkLogin =>
      'Situs tidak mau menampilkan video ini tanpa akun. Postingan publik biasanya bisa dibuka: coba lagi beberapa menit lagi. Postingan pribadi tidak bisa dibuka.';

  @override
  String get linkUnsupported => 'Situs ini tidak didukung.';

  @override
  String get linkPlaylist => 'Ini adalah playlist. Buka satu video saja.';

  @override
  String get linkNoFormat =>
      'Video ini belum dalam format yang bisa difilter Waaiya.';

  @override
  String get linkFailed =>
      'Tidak bisa membuka tautan ini. Periksa koneksi Anda dan coba lagi.';

  @override
  String get linkPlayFailed =>
      'Tidak bisa memutar ini. Tidak ada yang diputar tanpa filter.';

  @override
  String get linkLimited =>
      'Situs sedang membatasi permintaan. Coba lagi beberapa menit lagi.';

  @override
  String get blurTitle => 'Buram layar';

  @override
  String get blurBody =>
      'Menutupi orang dan gambar di layar selama filter aktif. Berjalan di ponsel; tidak ada yang dikirim ke mana pun.';

  @override
  String get blurOnTitle => 'Buram aktif';

  @override
  String get blurOffTitle => 'Buram nonaktif';

  @override
  String get blurStartCd => 'Mulai buram';

  @override
  String get blurStopCd => 'Hentikan buram';

  @override
  String get blurOffDetail =>
      'Tekan tombol untuk memulai. Penyaringan ikut dimulai.';

  @override
  String get blurWhatTitle => 'Yang diburamkan';

  @override
  String get blurWomenTitle => 'Buramkan gambar perempuan';

  @override
  String get blurWomenBody =>
      'Menutup seluruh tubuh. Jika aplikasi tidak yakin seseorang itu laki-laki, orang itu juga ditutup.';

  @override
  String get blurNudityTitle => 'Buramkan gambar yang membuka aurat';

  @override
  String get blurNudityBody =>
      'Ketelanjangan atau pakaian terbuka, pada siapa pun: seluruh layar ditutup.';

  @override
  String get blurFailTitle => 'Tutup layar jika buram tidak sanggup mengikuti';

  @override
  String get blurFailBody =>
      'Aktif: seluruh layar ditutup saat ponsel terlalu lambat atau buram gagal. Nonaktif: layar tetap terlihat dengan peringatan.';

  @override
  String get blurSetupManual => 'Izinkan di setelan Android';

  @override
  String get blurStatusNeedsSetup =>
      'Untuk memburamkan, Waaiya harus tampil di atas aplikasi lain. Terbaik: “Ke penyiapan”, agar ketukan Anda tetap sampai ke aplikasi di bawah buram. Atau “Izinkan di setelan Android”, tetapi mengetuk area yang buram lalu tidak berpengaruh apa-apa.';

  @override
  String get blurStatusNeedsOverlay =>
      'Untuk memburamkan, Waaiya harus tampil di atas aplikasi lain. Terbaik: lakukan penyiapan satu kali, agar ketukan Anda tetap sampai ke aplikasi di bawah buram. Atau izinkan “Tampilkan di atas aplikasi lain” di setelan Android, tetapi mengetuk area yang buram lalu tidak berpengaruh apa-apa.';

  @override
  String get blurFailUnavailable =>
      'Tidak tersedia untuk sementara: penutup layar penuh akan menghalangi setiap ketukan dan Anda bisa terjebak. Jalankan asisten Waaiya (Android 12 atau yang lebih baru) dan opsi ini aktif: penutup lalu digambar sehingga ketukan bisa menembusnya. Sampai saat itu, jika buram tidak sanggup mengikuti, layar tetap terlihat dengan peringatan.';

  @override
  String get blurFailNeedsA11y =>
      'Tidak tersedia untuk sementara: penutup layar penuh akan menghalangi setiap ketukan dan Anda bisa terjebak. Jalankan asisten Waaiya (Android 12 atau yang lebih baru) atau aktifkan layanan aksesibilitas Waaiya Blur di setelan Android dan opsi ini aktif. Sampai saat itu, layar tetap terlihat dengan peringatan.';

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
      'Hentikan lalu mulai filter untuk menerapkan setelan buram.';

  @override
  String get blurStatusStarting => 'Buram dimulai…';

  @override
  String get blurStatusOn => 'Buram aktif.';

  @override
  String get blurStatusOnVisible =>
      'Buram aktif, dalam mode hati-hati: ponsel ini menampilkan buram di tangkapan layarnya sendiri, jadi area yang diburamkan tetap buram sampai adegannya berubah.';

  @override
  String get blurStatusModels =>
      'Versi ini tidak punya model buram untuk opsi yang dipilih.';

  @override
  String get blurStatusFailing => 'Buram tidak sanggup mengikuti saat ini.';

  @override
  String get blurStatusNoOverlay =>
      'Buram tidak bisa tampil di atas aplikasi lain: izinkan di atas.';

  @override
  String blurStatusNoCapture(String details) {
    return 'Buram tidak bisa melihat layar. Detail:\n$details';
  }

  @override
  String get step2Guide => 'Cara menjalankan Shizuku';

  @override
  String get blurFailOldAndroid =>
      'Tidak tersedia: di versi Android ini, penutup layar penuh akan menghalangi setiap ketukan dan Anda bisa terjebak (penutup yang bisa ditembus ketukan memerlukan Android 12 atau yang lebih baru). Jika buram tidak sanggup mengikuti, layar tetap terlihat dengan peringatan.';

  @override
  String get guideTitle => 'Jalankan Shizuku, langkah demi langkah';

  @override
  String get guideOpenDev => 'Opsi developer';

  @override
  String get guideOpenShizuku => 'Buka Shizuku';

  @override
  String get guideClose => 'Tutup';

  @override
  String get guideBody =>
      'Anda memerlukan Wi-Fi dan Android 11 atau yang lebih baru. Penyambungan hanya dilakukan sekali; setelah ponsel dimulai ulang, Anda cukup mengulangi langkah 7.\n\n1. Sambungkan ponsel ke Wi-Fi.\n\n2. Aktifkan Opsi developer: Setelan › Tentang ponsel › “Software information” (Informasi perangkat lunak) › ketuk “Nomor build” 7 kali. (Di ponsel lain: Setelan › Tentang ponsel › Nomor build.)\n\n3. Buka Shizuku. Jika diminta menampilkan notifikasi, izinkan: kode penyambungan diketik di notifikasi Shizuku.\n\n4. Di Shizuku, di bagian “Start via Wireless debugging” (Mulai melalui proses debug nirkabel), ketuk “Pairing” (Penyambungan). Di halaman yang terbuka, ketuk “Opsi developer”, aktifkan “Proses debug nirkabel” dan konfirmasi dengan “Izinkan”.\n\n5. Ketuk tulisan “Proses debug nirkabel” (bukan tombol aktif/nonaktifnya), lalu “Sambungkan perangkat dengan kode penyambungan”. Kode 6 digit akan muncul.\n\n6. Biarkan layar itu terbuka dan tarik turun notifikasi. Saat notifikasi Shizuku menampilkan “Pairing service found” (Layanan penyambungan ditemukan), ketuk “Enter pairing code” (Masukkan kode penyambungan) dan ketik kodenya. Shizuku akan menyatakan penyambungan berhasil.\n\n7. Kembali ke Shizuku dan ketuk “Start” (Mulai) di bawah “Start via Wireless debugging”. Tunggu sampai tertulis “Shizuku is running” (Shizuku sedang berjalan).\n\n8. Kembali ke Waaiya dan ketuk “Beri izin”, lalu “Izinkan”.\n\nSetelah ponsel dimulai ulang, Shizuku berhenti: sambungkan ke Wi-Fi, aktifkan lagi “Proses debug nirkabel” jika nonaktif, buka Shizuku, dan ketuk “Start”. Tidak perlu menyambungkan ulang.';

  @override
  String get wsetupRouteTitle => 'Siapkan di ponsel ini';

  @override
  String get wsetupRouteBody =>
      'Empat langkah singkat, sekali saja. Tanpa aplikasi tambahan dan tanpa komputer. Waaiya mencentang setiap langkah yang sudah selesai.';

  @override
  String get wizDevTitle => 'Aktifkan Opsi developer';

  @override
  String get wizDevBody =>
      'Di Tentang ponsel, ketuk “Nomor build” 7 kali, lalu kembali ke sini. Jika tidak menemukannya, telusuri “Nomor build” di Setelan.';

  @override
  String get wizDevBodySamsung =>
      'Di Tentang ponsel › “Software information” (Informasi perangkat lunak), ketuk “Nomor build” 7 kali, lalu kembali ke sini.';

  @override
  String get wizDevBodyXiaomi =>
      'Di Tentang ponsel, ketuk “OS version” (Versi OS) 7 kali (di ponsel lama “MIUI version” (Versi MIUI); di beberapa ponsel ada di bawah “Detailed info and specs” (Info dan spesifikasi detail)), lalu kembali ke sini.';

  @override
  String get wizDevBodyColoros =>
      'Di “About device” (Tentang perangkat) (atau Tentang ponsel) › “Version” (Versi), ketuk “Nomor build” 7 kali, lalu kembali ke sini.';

  @override
  String get wizDevBodyVivo =>
      'Di Tentang ponsel, ketuk “Software version” (Versi perangkat lunak) 7 kali (di beberapa ponsel: “Software information” (Informasi perangkat lunak) › “Nomor build”), lalu kembali ke sini.';

  @override
  String get wizDevBodyHuawei =>
      'Di Tentang ponsel, ketuk “Nomor build” 7 kali, lalu kembali ke sini.';

  @override
  String get wizDevBodyTranssion =>
      'Di “My phone” (Ponsel saya) (atau Tentang ponsel), ketuk “Nomor build” 7 kali, lalu kembali ke sini.';

  @override
  String get setupNoteHuawei =>
      'Huawei: banyak ponsel Huawei tidak punya “Proses debug nirkabel”. Jika Anda tidak menemukannya di Opsi developer, gunakan komputer (“Cara lain” di bawah).';

  @override
  String get wsetupFilterOn =>
      'Filter sedang aktif: di versi Android ini, kode tidak bisa diketik di notifikasi selama filter berjalan. Hentikan filter dulu, atau gunakan layar terpisah dan “Ketik kode di sini”.';

  @override
  String get wizDevSearch =>
      'Nama menu bisa berbeda tergantung bahasa ponsel: jika tidak menemukannya, gunakan kolom penelusuran di bagian atas Setelan.';

  @override
  String get wizDevAction => 'Buka Tentang ponsel';

  @override
  String get wizWifiTitle => 'Sambungkan ke Wi-Fi';

  @override
  String get wizWifiBody =>
      'Jaringan Wi-Fi apa pun bisa; internet tidak diperlukan.';

  @override
  String get wizWifiAction => 'Buka setelan Wi-Fi';

  @override
  String get wizWdTitle => 'Aktifkan Proses debug nirkabel';

  @override
  String get wizWdBody =>
      'Waaiya membuka Opsi developer di “Proses debug nirkabel”. Aktifkan lalu ketuk “Izinkan”.';

  @override
  String get wizWdAction => 'Buka Opsi developer';

  @override
  String get wizPairTitle => 'Ketik kode penyambungan';

  @override
  String get wizPairBody =>
      'Ketuk tulisan “Proses debug nirkabel”, lalu “Sambungkan perangkat dengan kode penyambungan”. Ketik 6 digitnya di notifikasi Waaiya. Waaiya mengerjakan sisanya.';

  @override
  String get wizPairBodyPaired =>
      'Waaiya sudah tersambung dengan ponsel ini: tidak perlu kode. Ketuk tombol dan Waaiya akan menyelesaikannya sendiri.';

  @override
  String get wizPairAction => 'Lanjutkan';

  @override
  String get wizAgain => 'Jalankan penyiapan lagi';

  @override
  String get setupShizukuReadyTitle => 'Dengan Shizuku, yang sudah berjalan';

  @override
  String get setupOtherWaysPlain => 'Cara lain untuk penyiapan';

  @override
  String get wizSkip => 'Langsung ke Proses debug nirkabel';

  @override
  String get setupOtherWays => 'Cara lain: Shizuku atau komputer';

  @override
  String get wsetupEnterHere => 'Ketik kode di sini';

  @override
  String get wsetupCancel => 'Batal';

  @override
  String get wsetupAndroid10 =>
      'Android 10 tidak bisa melakukan penyiapan sendiri: perlu komputer, secara langsung (di bawah) atau untuk menjalankan Shizuku sekali.';

  @override
  String get wsetupShizukuHeading => 'Atau dengan aplikasi Shizuku';

  @override
  String get wsetupShizukuNote =>
      'Shizuku juga membuat sentuhan bisa menembus penutup layar.';

  @override
  String get wsetupChannel => 'Penyiapan satu kali';

  @override
  String get wsetupNotifTitle => 'Penyiapan Waaiya: menunggu kode penyambungan';

  @override
  String get wsetupFoundTitle => 'Layar penyambungan ditemukan';

  @override
  String get wsetupBusyTitle => 'Penyiapan Waaiya';

  @override
  String get wsetupDoneTitle => 'Penyiapan selesai';

  @override
  String get wsetupDoneBody =>
      'Waaiya kini bisa membisukan suara aslinya. Anda boleh menonaktifkan Proses debug nirkabel.';

  @override
  String get wsetupDoneHelperBody =>
      'Selesai. Ponsel ini tidak membiarkan aplikasi menyimpan izin ini, jadi asisten Waaiya yang membisukan suara aslinya. Asisten berhenti saat ponsel dimulai ulang dan saat Waaiya diperbarui. Saat Anda membuka Waaiya setelah itu, Waaiya menjalankan asisten lagi secara otomatis jika Proses debug nirkabel aktif; jika tidak, Waaiya menampilkan tombol untuk itu.';

  @override
  String get helperMissingTitle => 'Asisten Waaiya berhenti';

  @override
  String get helperMissingBody =>
      'Ponsel ini tidak menyimpan izin Waaiya, jadi Waaiya memakai asistennya. Asisten berhenti saat ponsel dimulai ulang dan saat Waaiya diperbarui. Sambungkan ke Wi-Fi, aktifkan “Proses debug nirkabel” di Opsi developer, lalu ketuk “Jalankan asisten Waaiya”.';

  @override
  String get helperChannel => 'Asisten Waaiya';

  @override
  String get helperStarting => 'Menjalankan asisten…';

  @override
  String get helperModeNote =>
      'Ponsel ini tidak membiarkan aplikasi menyimpan izin ini: asisten Waaiya yang mengerjakannya. Asisten berhenti saat ponsel dimulai ulang dan saat Waaiya diperbarui. Saat Anda membuka Waaiya setelah itu, Waaiya menjalankan asisten lagi secara otomatis jika Proses debug nirkabel aktif; jika tidak, Waaiya menampilkan tombol untuk itu.';

  @override
  String get helperTipXiaomi =>
      'Opsional, agar izin tersimpan permanen (tanpa asisten setelah dimulai ulang): di Opsi developer, aktifkan “USB debugging (Security settings)” (Proses debug USB (Setelan keamanan)) (Anda akan diminta masuk ke akun Xiaomi), lalu lakukan penyiapan lagi.';

  @override
  String get helperTipColoros =>
      'Opsional, agar izin tersimpan permanen (tanpa asisten setelah dimulai ulang): di Opsi developer, aktifkan “Disable permission monitoring” (Nonaktifkan pemantauan izin) (di versi terbaru “Disable system optimization” (Nonaktifkan pengoptimalan sistem); mungkin hanya muncul jika bahasa ponsel diatur ke Inggris), lalu lakukan penyiapan lagi.';

  @override
  String get stateOnHelperMissing =>
      'Suara aslinya belum dibisukan, jadi Anda mendengar musik bersama suara yang difilter: asisten Waaiya berhenti. Sambungkan ke Wi-Fi, aktifkan Proses debug nirkabel, lalu ketuk “Jalankan asisten Waaiya”.';

  @override
  String get setupRefusedTryWireless =>
      'Atau gunakan “Siapkan di ponsel ini” di halaman ini: asisten Waaiya lalu bekerja tanpa tombol tersebut.';

  @override
  String get helperStartAnywayTitle => 'Asisten Waaiya berhenti';

  @override
  String get helperStartAnywayBody =>
      'Tanpa asisten, Anda akan mendengar musik bersama suara yang difilter. Jalankan asisten dulu (Proses debug nirkabel harus aktif), atau tetap mulai filter.';

  @override
  String get wsetupFailedTitle => 'Penyiapan tidak selesai';

  @override
  String get wsetupPairing => 'Menyambungkan…';

  @override
  String get wsetupConnecting => 'Menghubungkan dan memberi izin…';

  @override
  String get wsetupNeedWifi =>
      'Sambungkan ke jaringan Wi-Fi dulu (internet tidak diperlukan): Proses debug nirkabel hanya bekerja lewat Wi-Fi.';

  @override
  String get wsetupNeedWirelessDebugging =>
      'Di Opsi developer, aktifkan “Proses debug nirkabel”, lalu ketuk namanya dan “Sambungkan perangkat dengan kode penyambungan”.';

  @override
  String get wsetupOpenDialog =>
      'Di Proses debug nirkabel, ketuk “Sambungkan perangkat dengan kode penyambungan”. Biarkan kode tetap di layar dan ketuk “Masukkan kode” di sini.';

  @override
  String get wsetupEnterCodeBody =>
      'Ketuk “Masukkan kode” dan ketik kode 6 digit yang ditampilkan di Setelan.';

  @override
  String get wsetupCodeWaiting =>
      'Kode diterima. Menunggu layar “Sambungkan perangkat dengan kode penyambungan”: biarkan tetap terbuka.';

  @override
  String get wsetupWrongCode =>
      'Kode itu tidak diterima. Periksa 6 digit di layar dan masukkan lagi. Jika layar penyambungan tertutup, buka lagi: kodenya berubah.';

  @override
  String get wsetupPairingFailed =>
      'Penyambungan gagal. Tutup layar penyambungan, buka lagi “Sambungkan perangkat dengan kode penyambungan”, dan masukkan kode yang baru.';

  @override
  String get wsetupWaitingConnect =>
      'Tersambung. Biarkan “Proses debug nirkabel” tetap aktif: Waaiya sedang menghubungkan.';

  @override
  String get wsetupNotPaired =>
      'Ponsel ini tidak lagi mengenali Waaiya (penyambungan dihapus atau kedaluwarsa). Buka “Sambungkan perangkat dengan kode penyambungan” dan masukkan kodenya.';

  @override
  String get wsetupConnectFailed =>
      'Tidak bisa terhubung ke Proses debug nirkabel. Nonaktifkan lalu aktifkan lagi: Waaiya akan mencoba lagi secara otomatis.';

  @override
  String get wsetupGrantFailed =>
      'Terhubung, tetapi izinnya masih belum ada. Gunakan Shizuku atau komputer di bawah.';

  @override
  String get wsetupTimeout =>
      'Dihentikan setelah 10 menit tanpa selesai. Anda bisa mencoba lagi.';

  @override
  String get wsetupCodeUnreadable => 'Ketik 6 digit kode penyambungan.';

  @override
  String get wsetupCodeHint => 'Kode 6 digit';

  @override
  String get wsetupEnterCode => 'Masukkan kode';

  @override
  String wsetupDetail(String details) {
    return 'Detail: $details';
  }

  @override
  String get wsetupErrTimeout => 'tidak ada jawaban tepat waktu';

  @override
  String get wsetupErrRefused => 'koneksi ditolak';

  @override
  String get wsetupDevOff =>
      'Opsi developer nonaktif. Di Tentang ponsel, ketuk “Nomor build” 7 kali, lalu kembali.';

  @override
  String get wsetupOpenAbout => 'Tentang ponsel';

  @override
  String get wsetupNotifOff =>
      'Notifikasi nonaktif untuk Waaiya, jadi kode tidak bisa diketik di notifikasi. Gunakan layar terpisah (Setelan di satu sisi, Waaiya di sisi lain) dan ketuk “Ketik kode di sini”.';

  @override
  String get wsetupCodeDialogTitle => 'Kode penyambungan';

  @override
  String get wsetupCodeDialogBody =>
      'Hanya dengan layar terpisah (Setelan di satu sisi, Waaiya di sisi lain): keluar dari Setelan akan menutup layar penyambungan dan kodenya tidak berlaku lagi. Ketik kode 6 digit yang ditampilkan di bawah “Sambungkan perangkat dengan kode penyambungan”.';

  @override
  String get wsetupCodeOk => 'Sambungkan';

  @override
  String get blurStrictTitle => 'Seberapa yakin sebelum laki-laki ditampilkan';

  @override
  String blurStrictValue(String level) {
    return 'Seberapa yakin sebelum laki-laki ditampilkan: $level';
  }

  @override
  String get blurStrict0 =>
      'Ketat: hanya orang yang hampir pasti laki-laki menurut aplikasi';

  @override
  String get blurStrict1 =>
      'Seimbang: sekitar dua kali lebih banyak laki-laki ditampilkan';

  @override
  String get blurStrict2 =>
      'Longgar: sedikit lebih banyak laki-laki daripada seimbang';

  @override
  String get blurStrict0Short => 'ketat';

  @override
  String get blurStrict1Short => 'seimbang';

  @override
  String get blurStrict2Short => 'longgar';

  @override
  String get blurStrictHelp =>
      'Seseorang hanya ditampilkan jika aplikasi yakin dia laki-laki; semua yang lain diburamkan. Ketat menampilkan sekitar 7 dari 100 laki-laki, seimbang sekitar 14, longgar sekitar 16. Sebagian perempuan tetap terlewat; setiap tingkat yang kurang ketat melewatkan sekitar 1 lagi dari 100.';

  @override
  String get blurMenTitle => 'Buramkan gambar laki-laki';

  @override
  String get blurMenBody =>
      'Menutup seluruh tubuh. Jika aplikasi tidak yakin seseorang itu perempuan, orang itu juga ditutup.';

  @override
  String get blurTargetTitle => 'Siapa yang diburamkan';

  @override
  String blurTargetValue(String who) {
    return 'Siapa yang diburamkan: $who';
  }

  @override
  String get blurTargetWomen => 'Perempuan';

  @override
  String get blurTargetMen => 'Laki-laki';

  @override
  String get blurTargetHelp =>
      'Pilihan Anda sendiri, apa pun jawaban Anda tentang diri sendiri di awal.';

  @override
  String get blurStrictTitleMen =>
      'Seberapa yakin sebelum perempuan ditampilkan';

  @override
  String blurStrictValueMen(String level) {
    return 'Seberapa yakin sebelum perempuan ditampilkan: $level';
  }

  @override
  String get blurStrict0Men =>
      'Ketat: hanya orang yang hampir pasti perempuan menurut aplikasi';

  @override
  String get blurStrict1Men =>
      'Seimbang: lebih banyak perempuan dibiarkan terbuka';

  @override
  String get blurStrict2Men =>
      'Longgar: sedikit lebih banyak perempuan daripada seimbang';

  @override
  String get blurStrictHelpMen =>
      'Seseorang hanya ditampilkan jika aplikasi yakin dia perempuan; yang lain diburamkan. Beberapa laki-laki tetap terlewat, sedikit lebih banyak di setiap langkah yang kurang ketat.';

  @override
  String get blurStrengthTitle => 'Kekuatan buram';

  @override
  String blurStrengthValue(String level) {
    return 'Kekuatan buram: $level';
  }

  @override
  String get blurStrength0 => 'Penuh: tidak ada yang terlihat';

  @override
  String get blurStrength1 => 'Kuat';

  @override
  String get blurStrength2 => 'Sedang';

  @override
  String get blurStrength3 => 'Ringan: bentuk sedikit terlihat';

  @override
  String get blurStrength0Short => 'penuh';

  @override
  String get blurStrength1Short => 'kuat';

  @override
  String get blurStrength2Short => 'sedang';

  @override
  String get blurStrength3Short => 'ringan';

  @override
  String get blurStrengthHelp =>
      'Hanya untuk orang: gambar tidak sopan dan area yang Anda tutup sendiri selalu tertutup penuh. Di beberapa ponsel penutup tetap tertutup penuh apa pun pilihan Anda.';

  @override
  String get stateOnNotMuted =>
      'Suara aslinya belum dibisukan, jadi Anda mendengar musik bersama suara yang difilter. Selesaikan penyiapan satu kali di halaman “Penyiapan”.';

  @override
  String get stateOnMuteFailing =>
      'Waaiya tidak bisa membisukan suara asli dari aplikasi yang sedang diputar, jadi musik mungkin masih terdengar. Hentikan lalu mulai filter. Jika tetap terjadi, kirim laporan diagnostik (Setelan).';

  @override
  String get stateTooSlow =>
      'Ponsel ini terlalu lambat untuk memfilter suara secara langsung, jadi suaranya terputus-putus. “Buka tautan” di halaman “Tautan” tetap berfungsi: video difilter dulu sebelum diputar.';

  @override
  String get stateMonoNote =>
      'Suara dalam mode mono agar ponsel ini sanggup mengikuti.';

  @override
  String stateBlockedSilenced(String apps) {
    return 'Dibisukan karena filter tidak diizinkan oleh: $apps.';
  }

  @override
  String stateBlockedUnfiltered(String apps) {
    return 'Diputar tanpa filter karena filter tidak diizinkan oleh: $apps.';
  }

  @override
  String get stateCaptureFailed =>
      'Android tidak memberikan suara aplikasi lain ke Waaiya. Ketuk tombol untuk memulai lagi.';

  @override
  String get stateCaptureCancelled =>
      'Proses mulai dibatalkan di pertanyaan berbagi layar Android. Waaiya memerlukan “Mulai” di sana untuk menerima suaranya. Tidak ada yang direkam atau dikirim.';

  @override
  String get startNoSetupTitle => 'Musik masih akan terdengar';

  @override
  String get startNoSetupBody =>
      'Penyiapan satu kali belum dilakukan. Tanpanya Waaiya tidak bisa membisukan suara aslinya: Anda akan mendengar musik dan suara yang difilter secara bersamaan.\n\n“Buka tautan” berfungsi tanpa penyiapan apa pun.';

  @override
  String get startNoSetupSetup => 'Lakukan penyiapan';

  @override
  String get startNoSetupAnyway => 'Tetap mulai';

  @override
  String get diagButton => 'Ada masalah? Laporan diagnostik';

  @override
  String get diagTitle => 'Laporan diagnostik';

  @override
  String get diagNote =>
      'Apa yang dilihat Waaiya di ponsel ini. Salin atau bagikan kepada orang yang membantu Anda. Waaiya tidak mengirimnya sendiri: Anda yang memilih siapa yang menerimanya.';

  @override
  String get notifStoppedTitle => 'Waaiya berhenti';

  @override
  String get notifStoppedText =>
      'Suara tidak lagi difilter. Ketuk untuk memulai lagi.';

  @override
  String get wsetupGuide => 'Langkah bergambar';

  @override
  String get navFilter => 'Filter';

  @override
  String get navScreen => 'Layar';

  @override
  String get navLinks => 'Tautan';

  @override
  String get navSetup => 'Penyiapan';

  @override
  String get navSettings => 'Setelan';

  @override
  String get setupDoneTitle => 'Penyiapan selesai';

  @override
  String get setupDoneBody =>
      'Waaiya bisa membisukan suara asli aplikasi lain. Ulangi hanya jika ada yang berubah (penyiapan dibatalkan, atau Waaiya menyatakan penyiapan belum ada).';

  @override
  String get setupRedo => 'Tampilkan penyiapan lagi';

  @override
  String get setupGo => 'Ke penyiapan';

  @override
  String get helperTitle => 'Ketuk menembus area buram';

  @override
  String get helperBodyOff =>
      'Tanpa bantuan, penutup menghalangi sentuhan di bawahnya. Asisten Waaiya menggambar penutup agar sentuhan bisa menembusnya. Aktifkan Proses debug nirkabel (Wi-Fi diperlukan) dan ketuk tombolnya; pertama kali, sambungkan sekali seperti saat penyiapan. Setelah ponsel dimulai ulang, ketuk lagi.';

  @override
  String get helperStart => 'Jalankan asisten Waaiya';

  @override
  String get helperOn =>
      'Asisten Waaiya menggambar area buram: ketukan bisa menembusnya. Asisten berhenti saat ponsel dimulai ulang atau saat “Proses debug USB” (sakelar terpisah di Opsi developer) dinonaktifkan; ketuk tombolnya lagi saat itu.';

  @override
  String get helperShizukuOn =>
      'Shizuku menggambar penutup: sentuhan bisa menembusnya.';

  @override
  String get helperOrShizuku => 'Atau dengan Shizuku:';

  @override
  String get filterOptionsTitle => 'Opsi filter';

  @override
  String get settingsGeneralTitle => 'Umum';

  @override
  String get simpleTitle => 'Mode sederhana (uji coba): tanpa Opsi developer';

  @override
  String get simpleBody =>
      'Untuk ponsel yang terlalu sulit disiapkan dengan penyiapan di bawah. Selama Waaiya memfilter, Waaiya membisukan suara media ponsel dan memutar suara yang sudah difilter di saluran suara lain. Tombol volume Anda mengatur volume Waaiya. Android meminta untuk berbagi layar setiap kali mulai. Suara media kembali saat pemfilteran berhenti.';

  @override
  String get simpleSwitch => 'Gunakan mode sederhana';

  @override
  String simpleChannelTitle(String channel) {
    return 'Saluran suara: $channel';
  }

  @override
  String get simpleChannelAlarm => 'Alarm';

  @override
  String get simpleChannelNotification => 'Notifikasi';

  @override
  String get simpleChannelHelp =>
      'Jika Anda tidak mendengar apa pun, atau suara keluar dari speaker ponsel saat earphone terpasang, coba saluran yang lain. Notifikasi tidak bersuara saat ponsel dalam mode getar atau Jangan Ganggu.';

  @override
  String get simpleTestNote =>
      'Ini uji coba. Setelah mencobanya (speaker, earphone, Bluetooth), mohon kirim laporan diagnostik dari Setelan.';

  @override
  String get simpleOnDetail =>
      'Mode sederhana (uji coba): suara media dibisukan selama Waaiya memfilter.';

  @override
  String get worshipPrayerFajr => 'Subuh';

  @override
  String get worshipPrayerSunrise => 'Terbit';

  @override
  String get worshipPrayerDhuhr => 'Zuhur';

  @override
  String get worshipPrayerAsr => 'Asar';

  @override
  String get worshipPrayerMaghrib => 'Magrib';

  @override
  String get worshipPrayerIsha => 'Isya';

  @override
  String get worshipEndSilent => 'Akhiri senyap sekarang';

  @override
  String get worshipUnmute => 'Bunyikan sekarang';

  @override
  String get worshipSmsDefault =>
      'Sedang waktu salat, saya tidak bisa menjawab sekarang. Nanti saya telepon balik.';

  @override
  String get updateTitle => 'Pembaruan aplikasi';

  @override
  String get updateAuto => 'Periksa versi baru sekali sehari';

  @override
  String get updateAutoBody =>
      'Waaiya bertanya ke waaiya.mssid.org apakah ada versi yang lebih baru, dan tidak mengirim apa pun selain itu. Tidak ada yang diunduh sampai Anda mengetuk Perbarui sekarang.';

  @override
  String get updateCheck => 'Periksa sekarang';

  @override
  String get updateChecking => 'Memeriksa…';

  @override
  String updateNone(String version) {
    return 'Anda memakai versi terbaru ($version).';
  }

  @override
  String updateAvailable(String latest, String current) {
    return 'Waaiya $latest tersedia. Anda memakai $current.';
  }

  @override
  String updateSizePatch(String size, String full) {
    return 'Unduhan: $size, hanya bagian yang berubah (aplikasi lengkap $full).';
  }

  @override
  String updateSizeFull(String size) {
    return 'Unduhan: $size.';
  }

  @override
  String get updateNow => 'Perbarui sekarang';

  @override
  String updateDownloading(String progress) {
    return 'Mengunduh: $progress';
  }

  @override
  String get updatePreparing => 'Menyiapkan pembaruan…';

  @override
  String get updateInstalling =>
      'Konfirmasi pemasangan di layar yang ditampilkan Android.';

  @override
  String get updateStopsFilter =>
      'Pemasangan menghentikan penyaringan. Mulai lagi setelah pembaruan.';

  @override
  String get updatePermission =>
      'Izinkan Waaiya memasang pembaruannya, lalu ketuk Perbarui sekarang lagi.';

  @override
  String get updateFailed =>
      'Pembaruan tidak dapat diselesaikan. Coba lagi nanti, atau unduh dari situs web.';

  @override
  String get updateOpenPage => 'Buka halaman unduhan';

  @override
  String get updateCheckFailed =>
      'Tidak dapat memeriksa saat ini. Coba lagi nanti.';

  @override
  String get moveOldTitle => 'Waaiya telah pindah';

  @override
  String get moveOldBody =>
      'Waaiya kini hadir sebagai aplikasi baru di Android (Waaiya yang sama dengan nama baru), dan aplikasi ini tidak akan mendapat pembaruan lagi. Pasang yang baru: setelan Anda ikut pindah. Lalu lakukan penyiapan satu kali di sana dan hapus yang ini.';

  @override
  String get moveOldInstalled =>
      'Waaiya baru sudah terpasang. Buka: setelan Anda diambilnya. Lakukan penyiapan satu kalinya, lalu hapus yang lama ini agar keduanya tidak pernah memfilter bersamaan.';

  @override
  String get moveInstall => 'Pasang Waaiya baru';

  @override
  String get moveOpenNew => 'Buka Waaiya baru';

  @override
  String get moveRemoveThis => 'Hapus Waaiya lama ini';

  @override
  String get moveNewTitle => 'Waaiya lama masih terpasang';

  @override
  String get moveNewBody =>
      'Waaiya lama (sebelum versi 0.2.15) masih ada di ponsel ini. Hapus agar keduanya tidak pernah memfilter bersamaan.';

  @override
  String get moveNewImported => 'Setelan Anda sudah dibawa dari sana.';

  @override
  String get moveRemoveOld => 'Hapus Waaiya lama';

  @override
  String get captionsCardTitle => 'Teks langsung';

  @override
  String get captionsCardBody =>
      'Menulis di layar apa yang diucapkan dalam bahasa Arab saat khutbah atau kajian: untuk tunarungu dan yang kurang pendengaran. Berjalan di ponsel, tanpa internet.';

  @override
  String get captionsCardOpen => 'Buka teks langsung';

  @override
  String get desktopPreview =>
      'Pratinjau: mesin filter belum terhubung di komputer ini. Tombol hanya menunjukkan cara kerja aplikasi.';

  @override
  String actionFailed(String details) {
    return 'Itu tidak berhasil: $details';
  }

  @override
  String get stateOnDetailNoDelay => 'Memfilter suara aplikasi Anda.';

  @override
  String get engineErrorNoPactl =>
      'Alat suara tidak ditemukan (pactl). Waaiya memerlukan PulseAudio, atau PipeWire dengan pipewire-pulse.';

  @override
  String get engineErrorNoSoundServer =>
      'Server suara tidak berjalan (PulseAudio atau PipeWire).';

  @override
  String get engineErrorNoSystemd =>
      'Sistem ini tidak punya sesi pengguna systemd, yang menjalankan filter di latar belakang.';

  @override
  String get engineErrorNoOutput => 'Speaker atau headphone tidak ditemukan.';

  @override
  String engineErrorInstallFailed(String details) {
    return 'Tidak bisa menginstal filter. Detail:\n$details';
  }

  @override
  String engineErrorStartFailed(String details) {
    return 'Filter tidak berjalan. Detail:\n$details';
  }

  @override
  String engineErrorServiceFailed(String details) {
    return 'Filter berhenti karena error. Detail:\n$details';
  }

  @override
  String get autostartTitle => 'Mulai saat login';

  @override
  String get autostartBody => 'Filter suara begitu Anda login.';

  @override
  String get blurBodyDesktop =>
      'Menutupi orang dan gambar di layar, di atas semua jendela, selama Waaiya terbuka (berfungsi baik filter suara aktif maupun nonaktif). Berjalan di komputer ini; tidak ada yang dikirim ke mana pun. Menutup jendela Waaiya akan menghentikan buram.';

  @override
  String get blurFailBodyDesktop =>
      'Aktif: seluruh layar ditutup saat komputer terlalu lambat atau buram gagal; klik tetap sampai ke jendela di bawahnya. Nonaktif: layar tetap terlihat dengan bilah merah di bagian atas.';

  @override
  String get blurStatusOnVisibleDesktop =>
      'Buram aktif. Desktop ini menampilkan buram di tangkapan layarnya sendiri, jadi area yang diburamkan tetap buram sampai adegannya berubah.';

  @override
  String blurStatusNoOverlayDesktop(String details) {
    return 'Buram tidak bisa tampil di atas jendela lain di desktop ini. Detail:\n$details';
  }

  @override
  String get blurStatusShareDialog =>
      'Pilih layar Anda di jendela berbagi layar dan izinkan. Waaiya hanya meminta sekali; gambarnya tetap di komputer ini.';

  @override
  String blurStatusExited(String details) {
    return 'Buram berhenti secara tak terduga. Nonaktifkan lalu aktifkan lagi salah satu opsi buram untuk mencoba lagi. Detail:\n$details';
  }

  @override
  String get engineDetectorFailed =>
      'Pendeteksi nyanyian perempuan tidak termuat, jadi suara orang dibisukan selama opsi itu aktif.';

  @override
  String get blurStatusUncovered =>
      'Ada monitor yang tidak ditutupi buram: monitor itu tidak dibagikan, atau baru dicolokkan kemudian. Nonaktifkan lalu aktifkan lagi salah satu opsi buram, dan pilih semua layar di jendela berbagi layar.';

  @override
  String get blurStatusModelsMissingDesktop =>
      'Model buram tidak ada di instalasi ini, jadi buram tidak bisa menutupi apa pun; bilah merah tetap di bagian atas layar. Instal ulang Waaiya.';

  @override
  String get diagNoteDesktop =>
      'Apa yang dilihat Waaiya di komputer ini. Salin dan berikan kepada orang yang membantu Anda. Waaiya tidak mengirimnya sendiri: Anda yang memilih siapa yang menerimanya.';

  @override
  String get settingHoldSilenceBodyDesktop =>
      'Disarankan. Jika pemfilteran berhenti sendiri (karena galat, bukan oleh Anda), aplikasi lain tetap senyap sampai Anda memulai lagi atau menekan Berhenti, alih-alih memutar musik tanpa filter.';

  @override
  String get settingStereoBodyDesktop =>
      'Nonaktif: mono, yang lebih ringan bagi komputer. Aktif: memisahkan sisi kiri dan kanan. Jika komputer terlalu lambat untuk stereo, otomatis beralih ke mono.';

  @override
  String get linkEntryBodyDesktop =>
      'Tempel tautan YouTube, TikTok, atau Instagram untuk menontonnya dengan filter aktif, atau untuk menyimpannya tanpa musik.';

  @override
  String get linkEntryBodyWatch =>
      'Tempel tautan YouTube, TikTok, atau Instagram untuk menontonnya di browser Anda dengan filter aktif.';

  @override
  String get linkWatchNoteDesktop =>
      'Terbuka di browser Anda. Waaiya menyalakan filter lebih dulu, jadi musiknya juga dihapus di sana.';

  @override
  String get linkFilterFailed =>
      'Filter tidak berjalan, jadi tautan tidak dibuka. Nyalakan di halaman Filter lalu coba lagi.';

  @override
  String get linkSavedVideoDesktop => 'Di folder Video Anda: Waaiya';

  @override
  String get linkSavedAudioDesktop => 'Di folder Musik Anda: Waaiya';

  @override
  String get linkShowInFolder => 'Tampilkan di folder';

  @override
  String get linkSingingNote =>
      'Nyanyian perempuan juga dibisukan, sesuai pengaturan Anda.';

  @override
  String get singingKeepTitle => 'Pertahankan nyanyian (uji coba)';

  @override
  String get singingKeepBody =>
      'Alat musik dihapus tetapi suara nyanyian tetap ada, sehingga ceramah dengan nasyid di latarnya juga tetap menyimpan suara nasyid; apakah itu dapat diterima adalah pilihan Anda.';

  @override
  String get singingKeepNoModel =>
      'Versi ini tidak memiliki model nyanyian, jadi suara tetap senyap selama opsi ini aktif. Matikan opsi ini.';

  @override
  String get fixFilterAppsTitle => 'Aplikasi yang didengar tanpa filter';

  @override
  String get fixFilterAppsBody =>
      'Aplikasi yang Anda pilih di sini diputar apa adanya: tanpa filter dan tanpa dibisukan. Misalnya, aplikasi panggilan video, agar suara panggilan tidak terlambat.';

  @override
  String get fixAddApp => 'Tambah aplikasi';

  @override
  String fixRemoveApp(Object app) {
    return 'Hapus $app';
  }

  @override
  String get fixNoApps => 'Belum ada aplikasi yang dipilih.';

  @override
  String get fixPickTitle => 'Pilih aplikasi';

  @override
  String get fixPickEmpty => 'Tidak ada aplikasi lain.';

  @override
  String get fixPickPlayingDesktop =>
      'Aplikasi yang sedang memutar suara, dan yang sudah dipilih.';

  @override
  String get fixCancel => 'Batal';

  @override
  String get fixBlurAppsTitle => 'Aplikasi tanpa buram';

  @override
  String get fixBlurAppsBody =>
      'Tidak ada penutup selama salah satu aplikasi ini memenuhi layar, misalnya aplikasi peta atau aplikasi bank Anda. Penutup kembali begitu Anda meninggalkannya, atau kapan pun Waaiya tidak yakin aplikasi mana yang tampil.';

  @override
  String get fixBlurAppsNeedsSetup =>
      'Perlu penyiapan sekali: tanpanya Waaiya tidak tahu aplikasi mana yang ada di layar, jadi buram tetap aktif di mana-mana.';

  @override
  String get fixBlurAppsHelperMode =>
      'Pembantu Waaiya tidak berjalan, jadi aplikasi di layar tidak dapat dibaca. Blur tetap aktif di mana-mana sampai pembantu dijalankan lagi dari halaman Penyiapan.';

  @override
  String get fixHandTitle => 'Tutup area dengan tangan';

  @override
  String get fixHandBody =>
      'Saat buram berjalan, Anda bisa menutup sendiri bagian layar, misalnya gambar yang terlewat oleh buram: ketuk “Tutup area” lalu seret jari Anda di atasnya. Bagian itu tetap tertutup sampai Anda menghapusnya atau buram berhenti.';

  @override
  String get fixHandNotRunning =>
      'Tersedia saat buram berjalan: penyaringan aktif dan satu opsi buram aktif.';

  @override
  String get fixCoverArea => 'Tutup area';

  @override
  String fixRemoveCovers(Object count) {
    return 'Hapus penutup manual ($count)';
  }

  @override
  String get fixNoteTitle => 'Catat kesalahan';

  @override
  String get fixNoteBody =>
      'Saat Waaiya melakukan kesalahan, ketuk apa yang terjadi, misalnya “Musik lolos”. Catatan menyimpan waktu, aplikasi, dan pengaturan, untuk membantu menemukan penyebabnya. Catatan tetap di perangkat ini dan tidak pernah dikirim.';

  @override
  String get fixMissedSound => 'Musik lolos';

  @override
  String get fixWrongSound => 'Suara terhapus karena salah';

  @override
  String get fixMissedScreen => 'Ada yang tidak tertutup';

  @override
  String get fixWrongScreen => 'Tertutup karena salah';

  @override
  String fixNoted(Object count) {
    return 'Dicatat. Catatan di perangkat ini: $count.';
  }

  @override
  String fixNotesCount(Object count) {
    return 'Catatan di perangkat ini: $count';
  }

  @override
  String get fixNotesShow => 'Tampilkan catatan';

  @override
  String get fixNotesDelete => 'Hapus catatan';

  @override
  String get fixNotesDeleteAsk =>
      'Hapus semua catatan? Ini tidak dapat dibatalkan.';

  @override
  String get fixNotesTitle => 'Catatan kesalahan';

  @override
  String get worshipTitle => 'Waktu salat';

  @override
  String get worshipBody =>
      'Opsional. Dihitung di ponsel ini dari tempat yang Anda pilih. Tidak ada yang dikirim.';

  @override
  String worshipPlace(Object place) {
    return 'Tempat: $place';
  }

  @override
  String get worshipPlaceNone => 'Tempat: belum dipilih';

  @override
  String get worshipChoose => 'Pilih';

  @override
  String get worshipPlaceSearch => 'Cari kota';

  @override
  String get worshipPlaceNoMatch =>
      'Kota tidak ditemukan. Anda bisa memasukkan koordinat sebagai gantinya.';

  @override
  String get worshipPlaceCustom => 'Masukkan koordinat';

  @override
  String get worshipLat => 'Lintang (utara +, selatan −)';

  @override
  String get worshipLon => 'Bujur (timur +, barat −)';

  @override
  String get worshipZone => 'Zona waktu, misalnya Asia/Jakarta';

  @override
  String get worshipCustomInvalid => 'Periksa angka dan zona waktunya.';

  @override
  String get worshipPlaceInvalid =>
      'Tempat ini tidak bisa dipakai. Pilih lagi.';

  @override
  String worshipMethod(Object method) {
    return 'Perhitungan: $method';
  }

  @override
  String get worshipMethodTitle => 'Metode perhitungan';

  @override
  String get worshipMethodNote =>
      'Dipilih sesuai negara kota itu. Pilih yang diikuti masjid Anda.';

  @override
  String worshipAsr(Object rule) {
    return 'Asar: $rule';
  }

  @override
  String get worshipAsrTitle => 'Waktu Asar';

  @override
  String get worshipAsrStandard => 'Mayoritas (Syafi\'i, Maliki, Hanbali)';

  @override
  String get worshipAsrHanafi => 'Hanafi';

  @override
  String get worshipMethodMwl => 'Liga Muslim Dunia';

  @override
  String get worshipMethodIsna => 'Islamic Society of North America (ISNA)';

  @override
  String get worshipMethodEgypt => 'Otoritas Survei Umum Mesir';

  @override
  String get worshipMethodUmmAlQura => 'Umm al-Qura, Makkah';

  @override
  String get worshipMethodKarachi => 'Universitas Ilmu Islam, Karachi';

  @override
  String get worshipMethodTehran => 'Institut Geofisika, Universitas Teheran';

  @override
  String get worshipMethodGulf => 'Kawasan Teluk';

  @override
  String get worshipMethodKuwait => 'Kuwait';

  @override
  String get worshipMethodQatar => 'Qatar';

  @override
  String get worshipMethodSingapore => 'Singapura (MUIS)';

  @override
  String get worshipMethodTurkey => 'Turki (Diyanet)';

  @override
  String get worshipMethodFrance => 'Prancis (UOIF, 12°)';

  @override
  String get worshipMethodMorocco => 'Maroko (Kementerian Habous)';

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
      'Tidak ada waktu salat di sini hari ini: matahari tidak terbit atau tidak terbenam.';

  @override
  String get worshipSilentTitle => 'Senyap saat waktu salat';

  @override
  String get worshipSilentBody =>
      'Pada setiap waktu salat, ponsel menjadi senyap (Jangan Ganggu) selama menit di bawah, lalu kembali seperti semula. Misalnya, dari Zuhur pukul 12.00 sampai 12.20.';

  @override
  String worshipSilentMinutes(Object minutes) {
    return 'Senyap selama: $minutes menit';
  }

  @override
  String get worshipMuteTitle => 'Bisukan media saat azan';

  @override
  String get worshipMuteBody =>
      'Pada setiap waktu salat, suara media (video, audio, game) dibisukan selama menit di bawah. Notifikasinya bisa langsung membunyikannya lagi.';

  @override
  String worshipMuteMinutes(Object minutes) {
    return 'Dibisukan selama: $minutes menit';
  }

  @override
  String get worshipMinutesTitle => 'Durasi';

  @override
  String worshipMinutesOption(Object minutes) {
    return '$minutes menit';
  }

  @override
  String get worshipNeedPlace => 'Pilih tempat dulu.';

  @override
  String worshipNext(Object prayer, Object time) {
    return 'Berikutnya: $prayer pukul $time';
  }

  @override
  String worshipSilentNow(Object time) {
    return 'Senyap sampai $time.';
  }

  @override
  String worshipMutedNow(Object time) {
    return 'Media dibisukan sampai $time.';
  }

  @override
  String get worshipDndNeeded =>
      'Izinkan Waaiya mengubah Jangan Ganggu, jika tidak ponsel tidak bisa senyap.';

  @override
  String get worshipAllow => 'Izinkan';

  @override
  String get worshipExactNeeded =>
      'Alarm & pengingat tidak diizinkan untuk Waaiya, jadi setiap perubahan bisa terlambat hingga 10 menit, atau lebih saat ponsel tidur.';

  @override
  String get worshipNotificationsNeeded =>
      'Notifikasi mati: Anda tidak akan melihat kapan ponsel senyap atau kembali.';

  @override
  String get worshipTonesTitle => 'Nada dering dan suara notifikasi polos';

  @override
  String get worshipTonesBody =>
      'Waaiya tidak bisa menyaring nada dering atau suara notifikasi, hanya menggantinya. Pilih nada polos tanpa musik:';

  @override
  String worshipToneRing(Object number) {
    return 'Nada dering polos $number';
  }

  @override
  String worshipToneNotification(Object number) {
    return 'Suara notifikasi polos $number';
  }

  @override
  String get worshipTonePlay => 'Putar';

  @override
  String get worshipToneSet => 'Pakai';

  @override
  String get worshipToneInUse => 'Dipakai';

  @override
  String get worshipToneDone => 'Selesai.';

  @override
  String get worshipTonePermission =>
      'Izinkan Waaiya mengubah setelan sistem, kembali, lalu ketuk lagi.';

  @override
  String get worshipToneFailed =>
      'Ponsel ini tidak mengizinkan Waaiya mengubahnya. Di setelan Suara, pilih nada bernama “Waaiya plain”.';

  @override
  String get worshipOpenSound => 'Buka setelan Suara';

  @override
  String get worshipSmsTitle => 'Balas panggilan dengan SMS saat salat';

  @override
  String get worshipSmsBody =>
      'Selama menit senyap setelah setiap waktu salat, panggilan yang dibiarkan berdering mendapat satu SMS. Sekali per nomor per salat; tidak pernah ke nomor tersembunyi atau nomor pendek.';

  @override
  String worshipSmsDelay(Object seconds) {
    return 'Setelah: $seconds detik berdering';
  }

  @override
  String get worshipSmsDelayTitle => 'Detik berdering sebelum SMS';

  @override
  String worshipSmsSecondsOption(Object seconds) {
    return '$seconds detik';
  }

  @override
  String worshipSmsText(Object text) {
    return 'Pesan: $text';
  }

  @override
  String get worshipSmsTextTitle => 'Pesan Anda';

  @override
  String get worshipSmsTextDefault => 'Pakai bawaan';

  @override
  String get worshipSmsCost =>
      'Setiap balasan adalah SMS biasa dari SIM Anda, dengan tarif paket Anda. Tidak ada yang dikirim saat roaming.';

  @override
  String get worshipSmsRoaming => 'Sedang roaming: tidak ada SMS yang dikirim.';

  @override
  String get worshipSmsLogTitle =>
      'Balasan terkirim (hanya disimpan di ponsel ini)';

  @override
  String get worshipContinue => 'Lanjut';

  @override
  String get worshipWhyDnd =>
      'Agar ponsel senyap saat waktu salat, izinkan akses Jangan Ganggu untuk Waaiya di halaman berikutnya.';

  @override
  String get worshipWhyExact =>
      'Agar tepat waktu, izinkan Waaiya menyetel alarm & pengingat di halaman berikutnya. Tanpanya, perubahan bisa terlambat hingga 10 menit.';

  @override
  String get worshipWhyNotifications =>
      'Izinkan notifikasi agar Anda melihat setiap perubahan dan bisa membatalkannya.';

  @override
  String get worshipWhyWrite =>
      'Untuk mengganti nada dering atau suara notifikasi, izinkan Waaiya mengubah setelan sistem di halaman berikutnya.';

  @override
  String get worshipWhyPhone =>
      'Untuk mengetahui ada panggilan yang berdering dan nomornya, Waaiya memerlukan izin Telepon dan Log panggilan. Tidak ada yang keluar dari ponsel selain balasan Anda.';

  @override
  String get worshipWhySms =>
      'Untuk mengirim balasan Anda, Waaiya memerlukan izin mengirim SMS. Hanya balasan itu yang dikirim, paling banyak sekali per nomor per salat.';

  @override
  String get worshipMissingDnd =>
      'Akses Jangan Ganggu tidak diizinkan, jadi senyap tetap mati.';

  @override
  String get worshipMissingPhone =>
      'Izin Telepon dan Log panggilan tidak diberikan, jadi balasan SMS tetap mati.';

  @override
  String get worshipMissingSms =>
      'Izin mengirim SMS tidak diberikan, jadi balasan SMS tetap mati.';

  @override
  String get worshipTryAgain => 'Coba lagi';

  @override
  String get protectTitle => 'Perlindungan untuk saat lemah';

  @override
  String get protectBody =>
      'Untuk saat lemah ketika Anda mungkin ingin mematikan filter. Pilih waktu tunggu sekarang, saat Anda tenang: tombol berhenti tidak langsung menghentikan filter, dan Anda memutuskan lagi setelah waktu tunggu selesai. Orang tua juga dapat memasang PIN.';

  @override
  String protectDelay(Object value) {
    return 'Tunggu sebelum mematikan: $value';
  }

  @override
  String get protectDelayTitle => 'Tunggu sebelum mematikan';

  @override
  String get protectDelayBody =>
      'Misalnya dengan 30 menit: Anda menekan tombol untuk berhenti, tetapi filter tetap bekerja. Setelah 30 menit, halaman ini bertanya apakah Anda masih ingin berhenti. Tekan “Konfirmasi” dalam 15 menit maka filter berhenti; jika tidak, tidak ada yang berubah. Begitu juga untuk mematikan penutup atau perlindungan lain. Menyalakan sesuatu selalu langsung berlaku.';

  @override
  String get protectDelayOff => 'Tidak ada';

  @override
  String get protectDelay1m => '1 menit';

  @override
  String get protectDelay5m => '5 menit';

  @override
  String get protectDelay15m => '15 menit';

  @override
  String get protectDelay30m => '30 menit';

  @override
  String get protectDelay1h => '1 jam';

  @override
  String get protectDelay4h => '4 jam';

  @override
  String get protectDelay24h => '24 jam';

  @override
  String protectDelayOther(Object minutes) {
    return '$minutes menit';
  }

  @override
  String get protectPinNone => 'PIN: belum dipasang';

  @override
  String get protectPinIsSet => 'PIN: dipasang';

  @override
  String get protectPinSet => 'Pasang PIN';

  @override
  String get protectPinRemove => 'Hapus';

  @override
  String get protectPinBody =>
      'Dengan PIN, menghentikan filter atau mematikan perlindungan apa pun akan meminta PIN dulu. Misalnya, orang tua memasang PIN agar anak tidak bisa mematikan filter di Waaiya (yang tidak bisa dicegahnya tercantum di bawah). Mengubah waktu tunggu atau PIN juga memintanya.';

  @override
  String get protectPinForgot =>
      'Tulis PIN di tempat yang aman: jika terlupa, tidak ada cara mengatur ulang. Satu-satunya jalan adalah menghapus data Waaiya atau memasangnya ulang, yang juga menghapus semua pengaturannya.';

  @override
  String get protectPinTitle => 'Masukkan PIN';

  @override
  String get protectPinNewTitle => 'Pilih PIN';

  @override
  String get protectPinChangeTitle => 'Ubah PIN';

  @override
  String get protectPinCurrent => 'PIN saat ini';

  @override
  String get protectPinNew => 'PIN baru (4 sampai 8 angka)';

  @override
  String get protectPinAgain => 'PIN baru sekali lagi';

  @override
  String get protectPinBad => 'Gunakan 4 sampai 8 angka.';

  @override
  String get protectPinDiffer => 'Kedua PIN baru tidak sama.';

  @override
  String protectPinWrong(Object count) {
    return 'PIN salah. Sisa percobaan sebelum jeda: $count.';
  }

  @override
  String protectLocked(Object time) {
    return 'Terlalu banyak percobaan salah. Coba lagi pukul $time.';
  }

  @override
  String get protectOk => 'OK';

  @override
  String get protectCancel => 'Batal';

  @override
  String get protectCancelChange => 'Batalkan perubahan';

  @override
  String get protectConfirm => 'Konfirmasi';

  @override
  String protectPending(Object time, Object what) {
    return '$what: menunggu sampai $time. Lalu konfirmasi di “Setelan”.';
  }

  @override
  String protectReady(Object time, Object what) {
    return '$what: waktu tunggu selesai. Masih menginginkannya? Tekan “Konfirmasi” sebelum $time; jika tidak, tidak ada yang berubah.';
  }

  @override
  String get protectWaitTitle => 'Perubahan ini menunggu';

  @override
  String protectWaitBody(Object time, Object what) {
    return '$what tidak terjadi sekarang. Pada $time, jika Anda masih menginginkannya, konfirmasi di “Setelan” dalam 15 menit. Jika Anda tidak melakukan apa-apa, tidak ada yang berubah.';
  }

  @override
  String get protectWaitStart => 'Mulai menunggu';

  @override
  String protectAlreadyWaiting(Object time) {
    return 'Sudah menunggu sampai $time.';
  }

  @override
  String protectStarted(Object time) {
    return 'Menunggu sampai $time. Lalu konfirmasi di “Setelan”.';
  }

  @override
  String protectTomorrow(Object time) {
    return 'besok pukul $time';
  }

  @override
  String get protectHeldBack =>
      'Tidak sekarang: pengaturan perlindungan Anda membuat perubahan ini harus menunggu, atau meminta PIN.';

  @override
  String get protectLimits =>
      'Yang tidak bisa dicegah: memulai ulang ponsel (filter tidak mulai lagi dengan sendirinya), paksa berhenti, mencopot pemasangan, menghapus data Waaiya, dan pengaturan Android sendiri. Memblokirnya butuh izin khusus Android yang tidak dipakai Waaiya. Ini melindungi dari saat lemah, bukan dari orang yang bertekad.';

  @override
  String get protectLimitsDesktop =>
      'Yang tidak bisa dicegah: perintah waaiya di terminal, menghapus Waaiya, atau menghapus folder pengaturannya. Ini melindungi dari saat lemah, bukan dari orang yang bertekad.';

  @override
  String get protectLimitsWindows =>
      'Yang tidak bisa dicegah: perintah waaiya-filter.exe di terminal, menghapus Waaiya, atau menghapus folder pengaturannya. Ini melindungi dari saat lemah, bukan dari orang yang bertekad.';

  @override
  String get protectWhatStop => 'Hentikan filter';

  @override
  String protectWhatOff(Object name) {
    return 'Matikan: $name';
  }

  @override
  String protectWhatOn(Object name) {
    return 'Nyalakan: $name';
  }

  @override
  String protectWhatApps(Object name) {
    return 'Tambahkan aplikasi ke: $name';
  }

  @override
  String get protectWhatStrictness => 'Buat blur kurang ketat';

  @override
  String get protectWhatGender => 'Ubah siapa yang memakai Waaiya';

  @override
  String get protectWhatTarget => 'Ubah siapa yang diburamkan';

  @override
  String get protectWhatStrength => 'Membuat buram lebih ringan';

  @override
  String protectWhatDelay(Object value) {
    return 'Ubah waktu tunggu sebelum mematikan menjadi: $value';
  }

  @override
  String get protectWhatPinChange => 'Ubah PIN';

  @override
  String get protectWhatPinClear => 'Hapus PIN';

  @override
  String get protectWhatSetting => 'Ubah pengaturan';

  @override
  String get onboardBodyDesktop =>
      'Waaiya menghapus alat musik dari suara aplikasi di komputer ini. Suara bicara dan tilawah Al-Quran tetap terdengar. Suara nyanyian juga dihapus.';

  @override
  String get worshipUseLocation => 'Gunakan lokasi saya';

  @override
  String get worshipWhyLocation =>
      'Untuk mengetahui waktu salat di tempat Anda, Waaiya membaca perkiraan lokasi ponsel ini satu kali, sekarang. Lokasi disimpan di ponsel sebagai tempat Anda dan tidak dikirim ke mana pun.';

  @override
  String get worshipLocating => 'Mencari lokasi Anda…';

  @override
  String get worshipLocationDenied =>
      'Lokasi tidak diizinkan. Anda bisa mencari kota Anda sebagai gantinya.';

  @override
  String get worshipLocationOff =>
      'Lokasi mati di ponsel ini. Nyalakan lalu coba lagi, atau cari kota Anda.';

  @override
  String get worshipLocationSettings => 'Setelan lokasi';

  @override
  String get worshipLocationFailed =>
      'Lokasi Anda tidak dapat ditemukan. Coba lagi sebentar lagi, atau cari kota Anda.';

  @override
  String worshipPlaceNear(Object city) {
    return 'dekat $city';
  }

  @override
  String worshipHabousNote(Object city) {
    return 'Waktu yang dihitung agar sesuai dengan tabel Kementerian Wakaf dan Urusan Islam (Habous) untuk $city.';
  }

  @override
  String get trayOpen => 'Buka Waaiya';

  @override
  String get trayQuit => 'Keluar';

  @override
  String get engineErrorAutostartBlocked =>
      'Windows tidak mengizinkan Waaiya berjalan saat masuk. Aktifkan Waaiya di Pengaturan › Aplikasi › Startup, lalu aktifkan opsi ini lagi.';

  @override
  String get engineErrorAutostartPolicy =>
      'Pengaturan komputer ini, yang dipilih oleh administratornya, tidak mengizinkan Waaiya berjalan saat masuk.';

  @override
  String get notifTextTitle => 'Tampilkan teks notifikasi saat memfilter';

  @override
  String get notifTextBody =>
      'Android menyembunyikan isi notifikasi selama ada aplikasi yang merekam seluruh layar, dan pemfilteran termasuk itu. Aktif: Waaiya mencabut perlindungan ini hanya selama memfilter, sehingga Anda bisa membaca notifikasi. Selama perlindungan dicabut, berbagi layar lain pada saat yang sama juga bisa menampilkan notifikasi dan kode Anda kepada orang lain.';

  @override
  String get notifTextNextStart =>
      'Hentikan lalu mulai lagi pemfilteran agar perubahan ini berlaku.';

  @override
  String get notifTextRefused =>
      'Ponsel ini menolak perubahan. Aktifkan sendiri “Nonaktifkan perlindungan berbagi layar” di Opsi developer.';

  @override
  String get notifTextByHand =>
      'Ditampilkan: perlindungan Android nonaktif di Opsi developer (“Nonaktifkan perlindungan berbagi layar”). Tetap nonaktif untuk setiap berbagi layar sampai Anda mengaktifkannya lagi di sana.';

  @override
  String get notifTextHowTo =>
      'Android menyembunyikan isi notifikasi selama Waaiya memfilter. Setelah penyiapan sekali, Waaiya menampilkannya: perlindungan ini dicabut hanya selama memfilter.';

  @override
  String get notifTextOpenDev => 'Buka Opsi developer';

  @override
  String get notifTextLockNote =>
      'Di ponsel ini Android juga menghentikan pemfilteran saat layar terkunci, lalu aplikasi lain tetap senyap sampai Anda mengetuk Lanjutkan. Penyiapan juga mencegahnya.';

  @override
  String get notifTextHandOptional =>
      'Opsional, tanpa penyiapan: aktifkan “Nonaktifkan perlindungan berbagi layar” di Opsi developer. Perlindungan lalu tetap nonaktif untuk setiap berbagi layar, dan beberapa ponsel tidak memilikinya.';

  @override
  String get notifTextForced =>
      'Aktif: di ponsel ini Android bertanya sebelum setiap mulai, lalu akan menghentikan pemfilteran setiap layar terkunci. Waaiya mencabut perlindungan ini selama memfilter, sehingga teks notifikasi juga tampil. Selama perlindungan dicabut, berbagi layar lain pada saat yang sama juga bisa menampilkan notifikasi dan kode Anda kepada orang lain.';

  @override
  String get oneAppTitle => 'Saat mulai: “Bagikan satu aplikasi”, lalu Waaiya';

  @override
  String get oneAppBody =>
      'Saat Android menanyakan apa yang dibagikan, pilih “Bagikan satu aplikasi”, lalu Waaiya. Aplikasi lain tetap difilter, notifikasi tetap terbaca, dan pemfilteran terus berjalan saat layar terkunci. Dengan seluruh layar, Android menyembunyikan teks notifikasi dan menghentikan pemfilteran setiap layar terkunci.';

  @override
  String get oneAppPair =>
      'Agar Waaiya bekerja penuh, sambungkan sekali dengan Proses debug nirkabel di halaman Penyiapan: musik asli juga akan dibisukan, dan Android berhenti bertanya setiap kali mulai.';

  @override
  String get notifTextOneApp =>
      'Tampil saat Anda memilih “Bagikan satu aplikasi”, lalu Waaiya, ketika mulai. Dengan seluruh layar Android menyembunyikannya; setelah penyiapan sekali, Waaiya mencabutnya selama memfilter.';

  @override
  String get blurNeedsRestart =>
      'Hentikan lalu mulai lagi pemfilteran untuk memakai blur: blur memerlukan seluruh layar, dan pemfilteran ini dimulai dengan pilihan “Bagikan satu aplikasi”.';

  @override
  String get micOpenSettings =>
      'Buka setelan Waaiya untuk mengizinkan mikrofon';

  @override
  String get keepRunningTitle => 'Biarkan Waaiya tetap berjalan';

  @override
  String get keepRunningBattery =>
      'Ponsel ini bisa menutup Waaiya setelah beberapa waktu untuk menghemat baterai, lalu pemfilteran berhenti. Di setelan Waaiya, pada Baterai, pilih “Tidak dibatasi”. Di Xiaomi, Redmi, dan POCO: “Tidak ada batasan”, dan aktifkan juga Mulai otomatis.';

  @override
  String get keepRunningNotifications =>
      'Notifikasi Waaiya mati, jadi Waaiya tidak bisa memberi tahu saat pemfilteran berhenti. Aktifkan di setelan Waaiya.';

  @override
  String get keepRunningOpen => 'Buka setelan Waaiya';

  @override
  String get lockAskTitle => 'Tetap memfilter saat layar terkunci?';

  @override
  String get lockTitle => 'Tetap memfilter saat layar terkunci';

  @override
  String get lockBody =>
      'Di ponsel ini Android bertanya sebelum setiap mulai, lalu menghentikan pemfilteran setiap kali layar terkunci. Waaiya dapat mencegahnya dengan mencabut perlindungan berbagi layar Android selama memfilter, dan memasangnya kembali saat pemfilteran berhenti. Selama dicabut, berbagi layar lain pada saat yang sama (misalnya panggilan video) juga bisa menampilkan notifikasi Anda. Perubahan berlaku saat mulai berikutnya.';

  @override
  String get lockYes => 'Tetap memfilter';

  @override
  String get lockNo => 'Berhenti tiap terkunci';

  @override
  String get sendToSupport => 'Kirim ke Waaiya';

  @override
  String get stateTooSlowNoLinks =>
      'Ponsel ini terlalu lambat untuk memfilter suara secara langsung, jadi suaranya terputus-putus.';

  @override
  String get startNoSetupBodyNoLinks =>
      'Penyiapan satu kali belum dilakukan. Tanpanya Waaiya tidak bisa membisukan suara aslinya: Anda akan mendengar musik dan suara yang difilter secara bersamaan.';

  @override
  String protectDelayLongAsk(String value) {
    return 'Pilih waktu tunggu $value? Mulai sekarang, mematikan filter atau perlindungan apa pun menunggu $value, begitu juga memperpendek waktu tunggu ini.';
  }

  @override
  String get keepRunningKilled =>
      'Android menutup Waaiya saat sedang memfilter, sehingga suara tidak lagi difilter.';

  @override
  String get reportProblem => 'Laporkan masalah';

  @override
  String get onboardBodyTv =>
      'Waaiya menghapus alat musik dari suara aplikasi di TV ini. Suara bicara dan tilawah Al-Quran tetap terdengar. Suara nyanyian juga dihapus.';

  @override
  String get stateTooSlowTv =>
      'TV ini terlalu lambat untuk memfilter suara secara langsung, jadi suaranya terputus-putus.';

  @override
  String get computerTv =>
      'Di TV: aktifkan Debugging USB di Opsi developer TV. Di komputer yang terhubung ke Wi-Fi yang sama dan sudah terpasang adb, jalankan “adb connect” diikuti alamat IP TV (Setelan → Jaringan), terima pertanyaan di TV, lalu jalankan:';
}
