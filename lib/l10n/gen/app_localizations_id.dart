// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Salat';

  @override
  String get navQuran => 'Al-Qur’an';

  @override
  String get navAthkar => 'Zikir';

  @override
  String get navAlarms => 'Alarm';

  @override
  String get navSettings => 'Setelan';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Subuh';

  @override
  String get sunrise => 'Terbit';

  @override
  String get dhuhr => 'Zuhur';

  @override
  String get asr => 'Asar';

  @override
  String get maghrib => 'Magrib';

  @override
  String get isha => 'Isya';

  @override
  String get midnight => 'Tengah malam';

  @override
  String get lastThird => 'Sepertiga malam terakhir';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count detik',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Berikutnya:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer dalam $duration, pukul $time';
  }

  @override
  String atTimeOf(String name) {
    return 'Saat $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset sebelum $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset setelah $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'Waktu $prayer telah tiba';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year H';
  }

  @override
  String get hijriMonth1 => 'Muharam';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabiulawal';

  @override
  String get hijriMonth4 => 'Rabiulakhir';

  @override
  String get hijriMonth5 => 'Jumadilawal';

  @override
  String get hijriMonth6 => 'Jumadilakhir';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Syakban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Syawal';

  @override
  String get hijriMonth11 => 'Zulkaidah';

  @override
  String get hijriMonth12 => 'Zulhijah';

  @override
  String get eventNewYear => 'Tahun Baru Islam';

  @override
  String get eventAshura => 'Hari Asyura';

  @override
  String get eventRamadan => 'Awal Ramadan';

  @override
  String get eventArafah => 'Hari Arafah';

  @override
  String get eventEidFitr => 'Idulfitri';

  @override
  String get eventEidAdha => 'Iduladha';

  @override
  String get eventWhiteDay => 'Ayyamul Bidh';

  @override
  String get today => 'Hari ini';

  @override
  String get day => 'Hari';

  @override
  String get previousDay => 'Hari sebelumnya';

  @override
  String get nextDay => 'Hari berikutnya';

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get nextMonth => 'Bulan berikutnya';

  @override
  String get monthTable => 'Lihat sebulan penuh';

  @override
  String get calendar => 'Kalender';

  @override
  String get chooseLocation => 'Pilih lokasi';

  @override
  String get locationNeeded => 'Pilih lokasi Anda untuk melihat waktu salat.';

  @override
  String get timesUnavailable =>
      'Waktu salat hari ini tidak dapat dihitung di sini.';

  @override
  String untilTime(String time) {
    return 'Sampai $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Ikamah $time';
  }

  @override
  String movedTo(String place) {
    return 'Anda tampaknya berada di $place.';
  }

  @override
  String get update => 'Perbarui';

  @override
  String get qibla => 'Kiblat';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° dari utara';
  }

  @override
  String get noCompass =>
      'Ponsel ini tidak memiliki kompas. Gunakan sudut dari utara.';

  @override
  String get facingQibla => 'Anda menghadap kiblat.';

  @override
  String get compassHint =>
      'Pegang ponsel mendatar, jauh dari logam dan magnet.';

  @override
  String get newAlarm => 'Alarm baru';

  @override
  String get noAlarms =>
      'Pasang alarm di sekitar waktu salat, misalnya 30 menit sebelum Subuh. Alarm ikut bergeser bersama waktu salat setiap hari.';

  @override
  String get alarmDeleted => 'Alarm dihapus';

  @override
  String get undo => 'Urungkan';

  @override
  String get once => 'Sekali';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get ringsOnce => 'Tidak ada hari dipilih, jadi berbunyi sekali.';

  @override
  String nextRings(String date, String time) {
    return 'Berbunyi berikutnya: $date, $time';
  }

  @override
  String get noNextRing => 'Pilih lokasi untuk melihat kapan alarm berbunyi.';

  @override
  String get anchor => 'Berdasarkan';

  @override
  String get before => 'Sebelum';

  @override
  String get after => 'Setelah';

  @override
  String get offset => 'Berapa lama';

  @override
  String get repeat => 'Ulangi';

  @override
  String get label => 'Label';

  @override
  String get vibrate => 'Getar';

  @override
  String get snooze => 'Tunda';

  @override
  String get dismiss => 'Matikan';

  @override
  String get stop => 'Berhenti';

  @override
  String get snoozeLength => 'Lama tunda';

  @override
  String get snoozeLimit => 'Batas tunda';

  @override
  String get challenge => 'Cara mematikan';

  @override
  String get challengeNone => 'Ketuk tombol';

  @override
  String get challengeShake => 'Goyangkan ponsel';

  @override
  String get challengeMath => 'Selesaikan hitungan';

  @override
  String get challengeAndroidOnly =>
      'Alarm iPhone selalu menampilkan tombol berhenti sistem, jadi ini hanya berlaku di Android.';

  @override
  String get shakeToDismiss => 'Goyangkan ponsel untuk mematikan';

  @override
  String get solveToDismiss => 'Selesaikan ini untuk mematikan';

  @override
  String get missedAlarm => 'Alarm terlewat';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get choose => 'Pilih';

  @override
  String get sound => 'Suara';

  @override
  String get soundChime => 'Lonceng';

  @override
  String get soundSoft => 'Lembut';

  @override
  String get soundDawn => 'Fajar';

  @override
  String get pickAudio => 'Tambah audio dari perangkat ini';

  @override
  String get iosSoundLimit =>
      'iPhone memutar suara notifikasi paling lama 30 detik.';

  @override
  String increase(String label) {
    return 'Tambah $label';
  }

  @override
  String decrease(String label) {
    return 'Kurangi $label';
  }

  @override
  String get morningAthkar => 'Zikir pagi';

  @override
  String get eveningAthkar => 'Zikir petang';

  @override
  String get athkarReminderBody => 'Ketuk untuk membuka Ascend dan membaca.';

  @override
  String get searchAthkar => 'Cari zikir';

  @override
  String get allAthkar => 'Semua zikir';

  @override
  String get timeForThis => 'Sekarang waktunya';

  @override
  String get noResults => 'Tidak ditemukan';

  @override
  String get textSize => 'Ukuran teks';

  @override
  String get startAgain => 'Mulai lagi';

  @override
  String get progress => 'Kemajuan';

  @override
  String get sessionDone => 'Selesai. Semoga Allah menerimanya.';

  @override
  String get countRepetition => 'Hitung satu ulangan';

  @override
  String get searchQuran => 'Cari surah dan ayat';

  @override
  String get surahs => 'Surah';

  @override
  String get juz => 'Juz';

  @override
  String get bookmarks => 'Penanda';

  @override
  String get meccan => 'Makkiyah';

  @override
  String get medinan => 'Madaniyah';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String hizbNumber(int number) {
    return 'Hizb $number';
  }

  @override
  String pageNumber(int number) {
    return 'Halaman $number';
  }

  @override
  String get noBookmarks => 'Ketuk ayat saat membaca untuk menandainya.';

  @override
  String get addBookmark => 'Tambah penanda';

  @override
  String get removeBookmark => 'Hapus penanda';

  @override
  String get searchSettings => 'Cari setelan';

  @override
  String get location => 'Lokasi';

  @override
  String get useGps => 'Gunakan lokasi saya';

  @override
  String get locating => 'Mencari lokasi Anda…';

  @override
  String get searchCity => 'Cari kota';

  @override
  String get coordinates => 'Koordinat';

  @override
  String get enterCoordinates => 'Masukkan koordinat';

  @override
  String get useCoordinates => 'Gunakan koordinat ini';

  @override
  String get latitude => 'Lintang';

  @override
  String get longitude => 'Bujur';

  @override
  String get timeZone => 'Zona waktu';

  @override
  String get invalidCoordinates =>
      'Lintang harus antara −90 dan 90, bujur antara −180 dan 180.';

  @override
  String get locationDenied =>
      'Akses lokasi Ascend nonaktif. Cari kota Anda atau izinkan akses di setelan.';

  @override
  String get locationOff =>
      'Lokasi di ponsel ini nonaktif. Aktifkan atau cari kota Anda.';

  @override
  String get locationFailed =>
      'Lokasi Anda tidak ditemukan. Coba di luar ruangan atau cari kota Anda.';

  @override
  String get openSettings => 'Buka setelan';

  @override
  String get autoUpdateLocation => 'Perbarui saat bepergian';

  @override
  String get autoUpdateLocationHint =>
      'Jika nonaktif, Ascend bertanya sebelum mengubah lokasi Anda.';

  @override
  String get checkMethod =>
      'Anda berpindah negara. Periksa metode perhitungan di setelan.';

  @override
  String get calculation => 'Metode waktu salat';

  @override
  String get method => 'Metode';

  @override
  String get madhab => 'Waktu Asar';

  @override
  String get madhabShafi => 'Standar (Syafii, Maliki, Hambali)';

  @override
  String get madhabHanafi => 'Hanafi (lebih lambat)';

  @override
  String get highLatitude => 'Lintang tinggi';

  @override
  String get automatic => 'Otomatis';

  @override
  String get middleOfNight => 'Pertengahan malam';

  @override
  String get seventhOfNight => 'Sepertujuh malam';

  @override
  String get twilightAngle => 'Sudut senja';

  @override
  String get useSuggested => 'Kembalikan ke saran untuk wilayah saya';

  @override
  String get adjustments => 'Sesuaikan waktu (menit)';

  @override
  String get iqama => 'Ikamah';

  @override
  String get iqamaHint =>
      'Menampilkan waktu ikamah di masjid Anda, dihitung dari azan.';

  @override
  String get off => 'Nonaktif';

  @override
  String get display => 'Bahasa dan tampilan';

  @override
  String get language => 'Bahasa';

  @override
  String get use24Hour => 'Format 24 jam';

  @override
  String get arabicDigits => 'Angka Arab-India';

  @override
  String get firstWeekday => 'Hari pertama dalam pekan';

  @override
  String get appearance => 'Tampilan';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sama dengan ponsel';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get pureBlack => 'Hitam pekat (OLED)';

  @override
  String get pureBlackHint => 'Mematikan piksel dalam mode gelap.';

  @override
  String get dynamicColor => 'Warna wallpaper';

  @override
  String get dynamicColorHint => 'Di Android 12 dan lebih baru.';

  @override
  String get accentColor => 'Warna aksen';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get allowReminders => 'Pengingat salat';

  @override
  String get persistentNotification => 'Notifikasi hitung mundur';

  @override
  String get persistentAndroidHint =>
      'Notifikasi senyap yang tetap ada dengan salat berikutnya. Jika Anda geser, ia kembali selama ini aktif.';

  @override
  String get persistentIosHint =>
      'iPhone tidak mengizinkan notifikasi permanen. Ascend memakai Aktivitas Langsung. iOS mengakhirinya setelah sekitar 8 jam, dan ia kembali saat Ascend dibuka. Widget selalu terkini.';

  @override
  String get showPersistent => 'Tampilkan hitung mundur';

  @override
  String get showLiveActivity => 'Tampilkan Aktivitas Langsung';

  @override
  String get showAllPrayers => 'Tampilkan semua salat saat dibentangkan';

  @override
  String get showOnLockScreen => 'Tampilkan di layar kunci';

  @override
  String get reminders => 'Pengingat';

  @override
  String get defaultForAll => 'Bawaan untuk semua salat';

  @override
  String get usesDefault => 'Sama dengan bawaan';

  @override
  String get useDefault => 'Gunakan bawaan';

  @override
  String get enabled => 'Ingatkan saya';

  @override
  String get atTime => 'Pada waktu salat';

  @override
  String get delivery => 'Jenis pemberitahuan';

  @override
  String get deliverySilent => 'Senyap';

  @override
  String get deliveryStandard => 'Suara';

  @override
  String get deliveryAdhan => 'Azan penuh';

  @override
  String get adhanPlaceholderHint =>
      'Ascend tidak memiliki rekaman azan dan memutar nada pengganti. Tambahkan rekaman Anda sendiri di Suara.';

  @override
  String get quietHours => 'Jam tenang';

  @override
  String get quietHoursHint =>
      'Pengingat tetap datang tanpa suara. Alarm selalu berbunyi.';

  @override
  String get from => 'Dari';

  @override
  String get to => 'Sampai';

  @override
  String get silenceAdhan => 'Senyapkan azan';

  @override
  String get silenceAdhanHint => 'Azan penuh datang tanpa suara.';

  @override
  String get alarmDefaultsHint =>
      'Dipakai untuk alarm baru. Volume berlaku untuk semua alarm di Android.';

  @override
  String get volumeRamp => 'Naikkan volume selama';

  @override
  String get morningEnds => 'Pagi berakhir saat';

  @override
  String get eveningStarts => 'Petang dimulai saat';

  @override
  String get eveningEnds => 'Petang berakhir saat';

  @override
  String reminderAfter(String prayer) {
    return 'Ingatkan saya setelah $prayer';
  }

  @override
  String get counter => 'Penghitung';

  @override
  String get haptics => 'Bergetar saat menghitung';

  @override
  String get dailyReset => 'Mulai lagi setiap hari';

  @override
  String get dailyResetHint => 'Hitungan pagi dan petang dihapus saat Subuh.';

  @override
  String get font => 'Font';

  @override
  String get keepAwake => 'Layar tetap menyala saat membaca';

  @override
  String get resumeReading => 'Ingat tempat terakhir saya';

  @override
  String get resumeReadingHint =>
      'Menampilkan tombol untuk kembali ke ayat terakhir Anda.';

  @override
  String get hijriCalendar => 'Kalender Hijriah';

  @override
  String get maghribRule =>
      'Hari Hijriah dimulai saat Magrib, dan tanggal berganti saat itu.';

  @override
  String get calendarSystem => 'Kalender';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get tabular => 'Kalender tetap';

  @override
  String get dayAdjustment => 'Sesuaikan hari';

  @override
  String get dayAdjustmentHint =>
      'Gunakan ini jika bulan dimulai pada hari lain di tempat Anda.';

  @override
  String get reliability => 'Pastikan alarm berbunyi';

  @override
  String get reliabilityAndroid =>
      'Pengingat dan alarm memakai alarm tepat Android dan dipulihkan setelah ponsel dimulai ulang. Beberapa ponsel menghentikannya jika hal di bawah tidak diizinkan.';

  @override
  String get reliabilityIos =>
      'iPhone menyimpan hingga 64 notifikasi mendatang. Ascend mengisinya lagi saat dibuka dan saat iOS mengizinkan, jadi buka aplikasi setiap beberapa hari.';

  @override
  String get permissions => 'Izin';

  @override
  String get permissionNotifications => 'Notifikasi';

  @override
  String get permissionNotificationsWhy =>
      'Diperlukan untuk pengingat dan hitung mundur.';

  @override
  String get permissionExact => 'Alarm tepat';

  @override
  String get permissionExactWhy => 'Agar pengingat datang tepat pada menitnya.';

  @override
  String get permissionFullScreen => 'Alarm layar penuh';

  @override
  String get permissionFullScreenWhy =>
      'Menampilkan alarm di atas layar kunci.';

  @override
  String get permissionSystemAlarms => 'Alarm sistem';

  @override
  String get permissionSystemAlarmsWhy =>
      'Di iOS 26 ke atas, alarm berbunyi walau mode senyap. Versi sebelumnya mengirim pemberitahuan berulang.';

  @override
  String get battery => 'Baterai tanpa batasan';

  @override
  String get batteryWhy =>
      'Mencegah ponsel menunda pengingat demi menghemat daya.';

  @override
  String get backgroundRefresh => 'Penyegaran latar belakang';

  @override
  String get backgroundRefreshWhy =>
      'Agar iOS dapat mengisi pengingat mendatang.';

  @override
  String makerSettings(String maker) {
    return 'Setelan latar belakang $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Ponsel ini mungkin menghentikan aplikasi di latar belakang. Izinkan Ascend berjalan sendiri.';

  @override
  String get allow => 'Izinkan';

  @override
  String get allowed => 'Diizinkan';

  @override
  String get open => 'Buka';

  @override
  String get rescheduleNow => 'Jadwalkan ulang semuanya sekarang';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders pengingat dan $alarms alarm dijadwalkan';
  }

  @override
  String get diagnostics => 'Terjadwal berikutnya';

  @override
  String scheduledCount(int count) {
    return '$count terdaftar di sistem';
  }

  @override
  String get fastingToday => 'Berpuasa hari ini?';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get fasting => 'Berpuasa';

  @override
  String get notFasting => 'Tidak berpuasa';

  @override
  String get changeAnswer => 'Ubah jawaban';

  @override
  String get northShort => 'U';

  @override
  String get preview => 'Pratinjau';

  @override
  String get notificationTextHint =>
      'Teks notifikasi mengikuti ukuran font di setelan layar ponsel Anda.';

  @override
  String get notificationIcon => 'Ikon notifikasi';

  @override
  String get iconMoon => 'Bulan malam ini';

  @override
  String get iconPrayer => 'Salat berikutnya';

  @override
  String get iconSymbol => 'Simbol Ascend';

  @override
  String get appIcon => 'Ikon aplikasi';

  @override
  String get iconGraphite => 'Grafit';

  @override
  String get iconCobalt => 'Kobalt';

  @override
  String get iconNavy => 'Biru tua';

  @override
  String get iconWhite => 'Putih';

  @override
  String get iconBlack => 'Hitam';

  @override
  String get iconEmerald => 'Zamrud';

  @override
  String get iconDome => 'Kubah';

  @override
  String get iconCrescent => 'Bulan sabit';

  @override
  String get iconGateway => 'Gerbang';

  @override
  String get iconStar => 'Bintang';

  @override
  String get appIconHint =>
      'Ikon baru muncul sesaat setelah Anda keluar dari aplikasi.';

  @override
  String get notificationColor => 'Warna notifikasi';

  @override
  String get iftarCountdown => 'Hitung mundur buka puasa';

  @override
  String get iftarCountdownHint =>
      'Pada hari Anda berpuasa, dari Subuh sampai Magrib.';

  @override
  String get showMoon => 'Bulan di samping tanggal';

  @override
  String get reminderLook => 'Isi pengingat';

  @override
  String get reminderCountdownHint =>
      'Pada pengingat awal, sisa waktu menuju salat.';

  @override
  String get popUp => 'Muncul di layar';

  @override
  String get popUpHint =>
      'Jika nonaktif, pengingat langsung masuk ke panel. Azan penuh dan alarm selalu muncul agar bisa dihentikan.';

  @override
  String get removeAfter => 'Hapus setelah';

  @override
  String get keepUntilDismissed => 'Sampai ditutup';

  @override
  String get colorAmber => 'Kuning sawo';

  @override
  String get colorNeutral => 'Netral';

  @override
  String get tryNotification => 'Coba notifikasi';

  @override
  String get notificationsBlocked =>
      'Notifikasi Ascend nonaktif. Aktifkan di setelan ponsel.';

  @override
  String get phoneNotificationSettings => 'Setelan notifikasi ponsel';

  @override
  String get phoneNotificationSettingsHint =>
      'Aktifkan atau nonaktifkan tiap jenis notifikasi.';

  @override
  String get shownDetails => 'Tampilkan';

  @override
  String get showHijriDate => 'Tanggal Hijriah';

  @override
  String get showCity => 'Kota';

  @override
  String get showSunrise => 'Sertakan waktu terbit dalam daftar';

  @override
  String get showCountdown => 'Hitung mundur';

  @override
  String get showPrayerList => 'Semua waktu salat';

  @override
  String get showPrayerListHint => 'Perlu widget lebar, sekitar 4 kolom.';

  @override
  String get homeWidget => 'Widget layar utama';

  @override
  String get addWidget => 'Tambahkan ke layar utama';

  @override
  String get addWidgetFailed =>
      'Layar utama Anda tidak dapat menambahkannya dari sini. Tekan lama layar utama lalu pilih Widget.';

  @override
  String get background => 'Latar';

  @override
  String get opacity => 'Opasitas latar';

  @override
  String get askOnHome => 'Tanyakan di beranda';

  @override
  String get askOnHomeHint =>
      'Bertanya setiap hari di luar rencana Anda. Hari dalam rencana langsung menampilkan hitung mundur ke Magrib.';

  @override
  String get fastingRemindersHint =>
      'Pengingat ini datang pada hari-hari dalam rencana Anda. Pengingat buka puasa juga datang pada hari lain saat Anda menjawab ya. Jam tenang membuatnya senyap juga.';

  @override
  String get suhoorReminder => 'Sebelum sahur berakhir';

  @override
  String get iftarReminder => 'Sebelum buka puasa';

  @override
  String get iftarNowReminder => 'Saat buka puasa';

  @override
  String get fastingDays => 'Rencana puasa';

  @override
  String get fastingDaysHint =>
      'Pada hari-hari ini Ascend menganggap Anda berpuasa, kecuali Anda menjawab tidak di beranda. Hari raya dan hari Tasyrik tidak pernah disertakan.';

  @override
  String get fastMondayThursday => 'Senin dan Kamis';

  @override
  String get fastWhiteDays => 'Ayyamul Bidh';

  @override
  String get suhoor => 'Sahur';

  @override
  String get iftar => 'Buka puasa';

  @override
  String suhoorEndsIn(String time) {
    return 'Sahur berakhir dalam $time';
  }

  @override
  String iftarIn(String time) {
    return 'Buka puasa dalam $time';
  }

  @override
  String get breakFast => 'Waktunya berbuka puasa';

  @override
  String get remindersOff =>
      'Pengingat salat nonaktif, jadi pengingat ini tidak akan datang.';

  @override
  String get fastCompleted => 'Puasa selesai';

  @override
  String get nextHolidays => 'Hari besar berikutnya';

  @override
  String get holidaysHint =>
      'Tanggal hasil perhitungan. Rukyat setempat dapat menggesernya satu atau dua hari.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days hari lagi',
      one: 'Besok',
      zero: 'Hari ini',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Hitung mundur berpindah ke salat berikutnya';

  @override
  String get nothingScheduled => 'Tidak ada yang dijadwalkan.';

  @override
  String get data => 'Data Anda';

  @override
  String get exportSettings => 'Cadangkan';

  @override
  String get exportHint =>
      'Menyimpan semua milik Anda dalam satu berkas: setelan, lokasi, alarm, rencana puasa, penanda, kemajuan membaca, hitungan, suara yang Anda tambahkan, dan ikon aplikasi.';

  @override
  String get exported => 'Cadangan disimpan';

  @override
  String get importSettings => 'Pulihkan cadangan';

  @override
  String get imported => 'Cadangan dipulihkan';

  @override
  String get importFailed => 'Berkas itu bukan cadangan Ascend.';

  @override
  String get resetSettings => 'Atur ulang setelan';

  @override
  String get resetHint =>
      'Kembali ke bawaan. Lokasi, bahasa, alarm, dan penanda tetap ada.';

  @override
  String get about => 'Tentang';

  @override
  String get version => 'Versi';

  @override
  String get licenses => 'Lisensi';

  @override
  String get credits => 'Kredit';

  @override
  String get offlinePromise =>
      'Ascend bekerja sepenuhnya di ponsel Anda. Ia tidak pernah terhubung ke internet.';

  @override
  String get welcome => 'Selamat datang di Ascend';

  @override
  String get whereAreYou => 'Di mana Anda?';

  @override
  String get locationReason =>
      'Waktu salat bergantung pada posisi Anda. Posisi itu tetap di ponsel ini.';

  @override
  String get howCalculated => 'Bagaimana waktu dihitung?';

  @override
  String get methodReason =>
      'Ini metode yang lazim di wilayah Anda. Bandingkan dengan masjid Anda dan ubah bila perlu.';

  @override
  String get stayOnTime => 'Selalu tepat waktu';

  @override
  String get permissionsReason =>
      'Izinkan ini agar pengingat dan alarm tidak terlambat. Anda dapat mengubahnya nanti di setelan.';

  @override
  String get back => 'Kembali';

  @override
  String get start => 'Mulai';

  @override
  String get channelReminders => 'Pengingat salat';

  @override
  String get channelSilent => 'Pengingat senyap';

  @override
  String get channelAdhan => 'Azan penuh';

  @override
  String get repeatWeekly => 'Mingguan';

  @override
  String get repeatInterval => 'Setiap beberapa hari';

  @override
  String get repeatMonthly => 'Bulanan';

  @override
  String get repeatDates => 'Tanggal pilihan';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Setiap $count minggu',
      one: 'Setiap minggu',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Setiap $count hari',
      one: 'Setiap hari',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Seberapa sering';

  @override
  String get startingOn => 'Mulai';

  @override
  String monthlyOn(String days) {
    return 'Setiap bulan: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Setiap bulan Hijriah: $days';
  }

  @override
  String get hijriMonths => 'Gunakan bulan Hijriah';

  @override
  String get monthDayHint => 'Bulan tanpa tanggal pilihan dilewati.';

  @override
  String get addDate => 'Tambah tanggal';

  @override
  String get removeDate => 'Hapus tanggal ini';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tanggal',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Waktu berbeda untuk tiap hari';

  @override
  String get noUpcoming => 'Tidak ada hari mendatang. Pilih setidaknya satu.';

  @override
  String get clockTime => 'Jam';

  @override
  String get ringAt => 'Berbunyi pukul';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'Waktu Subuh telah berakhir';

  @override
  String get otherTimes => 'Waktu lain';

  @override
  String get duhaHint =>
      'Duha dimulai sekitar 15 menit setelah matahari terbit dan berakhir sekitar 10 menit sebelum matahari melewati titik tertingginya.';

  @override
  String get monochrome => 'Monokrom';

  @override
  String get tasbeeh => 'Penghitung zikir';

  @override
  String get tasbeehHint => 'Hitung zikir beserta sumbernya';

  @override
  String get afterPrayer => 'Setelah salat';

  @override
  String get beforeSleep => 'Sebelum tidur';

  @override
  String get goal => 'Target saya';

  @override
  String get noGoal => 'Tanpa target';

  @override
  String get noNarratedCount =>
      'Tidak ada jumlah yang diriwayatkan untuk ini, jadi target adalah pilihan Anda.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count putaran selesai',
      zero: 'Belum ada putaran',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Hari ini: $count';
  }

  @override
  String get undoCount => 'Batalkan satu';

  @override
  String get moon => 'Bulan';

  @override
  String get moonNew => 'Bulan baru';

  @override
  String get moonWaxingCrescent => 'Sabit awal';

  @override
  String get moonFirstQuarter => 'Paruh awal';

  @override
  String get moonWaxingGibbous => 'Cembung awal';

  @override
  String get moonFull => 'Purnama';

  @override
  String get moonWaningGibbous => 'Cembung akhir';

  @override
  String get moonLastQuarter => 'Paruh akhir';

  @override
  String get moonWaningCrescent => 'Sabit akhir';

  @override
  String moonLit(String percent) {
    return '$percent terang';
  }

  @override
  String get nextPhases => 'Fase berikutnya';

  @override
  String get moonHint =>
      'Dihitung untuk zona waktu Anda. Bulan Hijriah dimulai dengan hilal, sehari atau lebih setelah bulan baru, jadi tanggalnya sedikit berbeda.';

  @override
  String get chooseDhikr => 'Pilih zikir lain';

  @override
  String get hapticStrength => 'Kekuatan getar';

  @override
  String get hapticMilestones => 'Hanya saat hitungan selesai';

  @override
  String get hapticMilestonesHint =>
      'Bergetar saat satu lafaz atau putaran selesai, bukan pada tiap hitungan.';

  @override
  String get hapticHint => 'Dalam mode senyap tidak ada getaran.';

  @override
  String get hapticUnsupported => 'Perangkat ini tidak dapat bergetar.';

  @override
  String resetToDefault(String label) {
    return 'Kembalikan $label ke bawaan';
  }

  @override
  String get motionAndProgress => 'Animasi dan kemajuan';

  @override
  String get animationSpeed => 'Kecepatan animasi';

  @override
  String get progressThickness => 'Ketebalan bilah kemajuan';

  @override
  String get tapToTry => 'Ketuk angka untuk mencoba';

  @override
  String get alarmVolume => 'Volume alarm';

  @override
  String get adhanVolume => 'Volume azan';

  @override
  String get volumeHint =>
      'Bagian dari volume ponsel Anda, yang tetap berlaku.';

  @override
  String get listen => 'Dengarkan';

  @override
  String get custom => 'Khusus';

  @override
  String numberRange(String min, String max) {
    return 'Dari $min sampai $max';
  }

  @override
  String get arabicFont => 'Font Arab';

  @override
  String get interfaceFont => 'Font aplikasi';

  @override
  String get phoneFont => 'Font ponsel';

  @override
  String get defaultLabel => 'Bawaan';

  @override
  String get fontSample => 'Sebaik-baik ucapan adalah mengingat Allah.';

  @override
  String get interfaceFontHint =>
      'Untuk menu dan terjemahan. Judul halaman memakai fontnya sendiri. Font tanpa huruf Arab memakai font ponsel untuk teks Arab.';

  @override
  String get quranFontHint =>
      'Hanya font dengan semua tanda mushaf Utsmani yang ditampilkan.';

  @override
  String get minutesUnit => 'menit';

  @override
  String get hapticFollow => 'Ikuti getar sentuhan ponsel';

  @override
  String get hapticFollowHint =>
      'Jika getar sentuhan ponsel nonaktif, hitungan juga tidak bergetar.';

  @override
  String get deliveryVibrate => 'Hanya getar';

  @override
  String get vibration => 'Getaran';

  @override
  String get vibrationBrief => 'Pendek';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Panjang';

  @override
  String get vibrationPulsing => 'Berdenyut';

  @override
  String get dnd => 'Senyap saat salat';

  @override
  String get dndSwitch => 'Senyapkan ponsel selama salat';

  @override
  String get dndHint =>
      'Mengaktifkan Jangan Ganggu pada tiap salat, lalu mematikannya. Jika Anda sendiri yang mengaktifkannya, ia tetap aktif.';

  @override
  String get dndPrayers => 'Salat';

  @override
  String get dndTimes => 'Waktu';

  @override
  String get dndStart => 'Dimulai setelah azan';

  @override
  String get dndLength => 'Berlangsung';

  @override
  String get dndFriday => 'Salat Jumat berlangsung';

  @override
  String get dndTimesHint =>
      'Jika Anda mengatur waktu ikamah, dimulai saat ikamah. Pada hari Jumat dimulai saat Zuhur.';

  @override
  String get dndAllows => 'Yang tetap masuk';

  @override
  String get dndPriority => 'Yang diizinkan ponsel saya';

  @override
  String get dndAlarmsOnly => 'Hanya alarm';

  @override
  String get dndAllowsHint =>
      'Pilih orang dan aplikasi di setelan Jangan Ganggu ponsel. Pengingat Ascend tetap senyap selama waktu ini.';

  @override
  String get permissionDnd => 'Akses Jangan Ganggu';

  @override
  String get permissionDndWhy =>
      'Agar Ascend dapat mengaktifkan dan mematikan Jangan Ganggu.';

  @override
  String get dndTurnsOn => 'Jangan Ganggu aktif';

  @override
  String get dndTurnsOff => 'Jangan Ganggu nonaktif';

  @override
  String get readingLayout => 'Tata letak';

  @override
  String get layoutFlowing => 'Teks bersambung';

  @override
  String get pageColor => 'Warna halaman';

  @override
  String get pageApp => 'Aplikasi';

  @override
  String get pageSepia => 'Sepia';

  @override
  String get pageNight => 'Gelap hangat';

  @override
  String get goTo => 'Buka';

  @override
  String get page => 'Halaman';

  @override
  String get textAndPage => 'Teks dan halaman';

  @override
  String get copyVerse => 'Salin ayat';

  @override
  String get copied => 'Disalin';

  @override
  String get continueReading => 'Lanjut membaca';

  @override
  String get highLatitudeHint =>
      'Setelan lain untuk lintang tinggi mungkin membantu.';

  @override
  String get openCalculation => 'Buka metode waktu salat';

  @override
  String hoursShort(int count) {
    return '$count j';
  }

  @override
  String minutesShort(int count) {
    return '$count mnt';
  }

  @override
  String get firstReading => 'Bacaan saya';

  @override
  String get readings => 'Bacaan';

  @override
  String get readingsHint =>
      'Hanya “Lanjut membaca” yang menyimpan posisi Anda dan dihitung untuk target. Membuka surah, markah, atau hasil pencarian tidak mengubah apa pun.';

  @override
  String get newReading => 'Bacaan baru';

  @override
  String get editReading => 'Ubah bacaan';

  @override
  String get readingName => 'Nama';

  @override
  String get readingNameHint => 'Misalnya, Hafalan';

  @override
  String get startsAt => 'Mulai dari';

  @override
  String get lastVerseRead => 'Ayat terakhir dibaca';

  @override
  String get surah => 'Surah';

  @override
  String get verse => 'Ayat';

  @override
  String get deleteReading => 'Hapus bacaan';

  @override
  String get deleteReadingHint =>
      'Posisi dan kemajuannya akan dihapus. Target dan rangkaian hari Anda tetap ada.';

  @override
  String yourPlace(String place) {
    return 'Posisi Anda: $place';
  }

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get startReading => 'Mulai membaca';

  @override
  String quartersOf(String juz) {
    return 'Seperempat dari $juz';
  }

  @override
  String get bookmarkRemoved => 'Penanda dihapus';

  @override
  String get accuracyHigh => 'Akurasi tinggi';

  @override
  String get accuracyMedium => 'Akurasi sedang';

  @override
  String get accuracyLow => 'Akurasi rendah';

  @override
  String get accuracyUnknown => 'Ponsel ini tidak melaporkan akurasinya';

  @override
  String accuracyWithin(String degrees) {
    return 'Dalam kisaran $degrees°';
  }

  @override
  String get calibrateHint =>
      'Gerakkan ponsel membentuk angka delapan beberapa kali sampai membaik.';

  @override
  String get magnetNearby =>
      'Ada benda magnetis di dekat Anda. Jauhi logam dan pengeras suara, dan lepas casing magnetis.';

  @override
  String get compassUnreliable => 'Jangan andalkan kompas dulu.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Berbunyi dalam $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Pengingat bergetar alih-alih memutar suara atau azan. Alarm tetap berbunyi.';

  @override
  String get layoutVerses => 'Daftar ayat';

  @override
  String get layoutAyah => 'Ayat demi ayat';

  @override
  String get dailyGoal => 'Target harian';

  @override
  String get dailyGoalHint =>
      'Setiap ayat dihitung sekali sehari, setelah Anda berhenti sejenak padanya. Hanya Anda yang melihatnya.';

  @override
  String versesToday(String count, String goal) {
    return '$count dari $goal ayat hari ini';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari berturut-turut',
      one: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get startStreak => 'Capai target hari ini untuk memulai rangkaian';

  @override
  String get goalReached => 'Target hari ini tercapai';

  @override
  String surahFinished(String surah) {
    return '$surah selesai';
  }

  @override
  String get quranFinished => 'Anda telah khatam Al-Qur’an';

  @override
  String get quranFinishedDetail => 'Bacaan berikutnya dimulai sekarang.';

  @override
  String wholeQuran(String count, String total) {
    return 'Seluruh Al-Qur’an: $count dari $total ayat';
  }

  @override
  String get toYourRight => 'ke kanan Anda';

  @override
  String get toYourLeft => 'ke kiri Anda';

  @override
  String get backToTop => 'Kembali ke atas';

  @override
  String get returnToVerse => 'Kembali';

  @override
  String get gregorian => 'Masehi';

  @override
  String get yourReading => 'Bacaan Anda';

  @override
  String get lastSevenDays => '7 hari terakhir';

  @override
  String get hijri => 'Hijriah';

  @override
  String get monthTitle => 'Waktu sebulan';

  @override
  String get importHint =>
      'Menggantikan setelan, alarm, penanda, dan kemajuan di ponsel ini.';

  @override
  String get prayerTimes => 'Waktu salat';

  @override
  String get saveAthkar => 'Simpan';

  @override
  String get saved => 'Tersimpan';

  @override
  String get share => 'Bagikan';

  @override
  String get suggestions => 'Saran';

  @override
  String get topicDaily => 'Keseharian';

  @override
  String get topicFood => 'Makanan dan puasa';

  @override
  String get topicHajj => 'Haji dan kurban';

  @override
  String get topicHardship => 'Kegelisahan dan perlindungan';

  @override
  String get topicIllness => 'Sakit dan kematian';

  @override
  String get topicPeople => 'Sesama dan majelis';

  @override
  String get topicPraise => 'Ampunan dan pujian';

  @override
  String get topicPrayer => 'Salat dan masjid';

  @override
  String get topicSleep => 'Tidur dan bangun';

  @override
  String get topicTravel => 'Perjalanan';

  @override
  String get topicWeather => 'Cuaca dan hilal';

  @override
  String get unsaveAthkar => 'Hapus dari tersimpan';

  @override
  String get minutesLeft => 'menit lagi';

  @override
  String get hoursLeft => 'jam lagi';

  @override
  String get widgetNextHint => 'Salat berikutnya, waktunya, dan sisa waktunya.';

  @override
  String get widgetDay => 'Salat hari ini';

  @override
  String get widgetDayHint => 'Lima waktu salat, yang berikutnya ditandai.';

  @override
  String get timesNeedUpdate => 'Waktu perlu diperbarui';

  @override
  String get tapToOpen => 'Ketuk untuk membuka Ascend';

  @override
  String get chooseCity => 'Pilih kota Anda';

  @override
  String get deleteAlarm => 'Hapus alarm';

  @override
  String get sortAlarms => 'Urutkan alarm';

  @override
  String get sortNextRing => 'Berbunyi berikutnya';

  @override
  String get sortTimeOfDay => 'Jam dalam sehari';

  @override
  String get sortName => 'Nama';

  @override
  String get sortAdded => 'Tanggal ditambahkan';

  @override
  String get soonestFirst => 'Terdekat dulu';

  @override
  String get latestFirst => 'Paling akhir dulu';

  @override
  String get earliestFirst => 'Paling awal dulu';

  @override
  String get nameUp => 'A ke Z';

  @override
  String get nameDown => 'Z ke A';

  @override
  String get oldestFirst => 'Terlama dulu';

  @override
  String get newestFirst => 'Terbaru dulu';

  @override
  String get testAlarm => 'Uji alarm';

  @override
  String get testAlarmHint =>
      'Berbunyi sekali, persis seperti alarm Anda, dengan suara dan pilihan di atas. Alarm Anda tidak berubah. Kunci ponsel untuk melihat layar kunci.';

  @override
  String get testDelay => 'Berbunyi setelah';

  @override
  String get startTest => 'Mulai uji';

  @override
  String get cancelTest => 'Batalkan uji';

  @override
  String get alarmProblems => 'Yang dapat menghalangi alarm';

  @override
  String get noAlarmProblems => 'Tidak ditemukan hal yang menghalangi alarm.';

  @override
  String get alarmVolumeLow => 'Volume alarm paling rendah';

  @override
  String get alarmVolumeLowWhy =>
      'Alarm mungkin tidak terdengar. Naikkan di setelan suara ponsel.';

  @override
  String get alarmsSilenced => 'Jangan Ganggu menahan alarm';

  @override
  String get alarmsSilencedWhy =>
      'Alarm tidak bersuara selama mode ini aktif seperti sekarang. Izinkan alarm di setelannya.';

  @override
  String get alarmScreenBlocked => 'Notifikasi alarm dibatasi';

  @override
  String get alarmScreenBlockedWhy =>
      'Alarm yang berbunyi mungkin tidak muncul di atas layar kunci.';

  @override
  String get sharedWithMorning => 'Dihitung juga dalam zikir pagi.';

  @override
  String get compassName => 'Kompas';

  @override
  String metersShort(String number) {
    return '$number m';
  }

  @override
  String kilometersShort(String number) {
    return '$number km';
  }

  @override
  String locationWithin(String distance) {
    return 'Lokasi dalam jarak $distance';
  }

  @override
  String get locationCityCenter => 'Pusat kota';

  @override
  String get locationByHand => 'Koordinat yang Anda masukkan';

  @override
  String get locationFromGps => 'Lokasi dari GPS';

  @override
  String get locationUpdateHint => 'Perbarui untuk melihat ketepatannya.';

  @override
  String get qiblaUnaffected => 'Cukup tepat: tidak mengubah kiblat di sini.';

  @override
  String qiblaAffected(String degrees) {
    return 'Di sini kiblat bisa bergeser hingga $degrees°.';
  }

  @override
  String get qiblaTooClose =>
      'Terlalu dekat dengan Kakbah untuk menentukan arah dari ini.';

  @override
  String fastNext(String date) {
    return 'Puasa berikutnya: $date';
  }

  @override
  String get fastNone => 'Belum ada hari yang direncanakan';

  @override
  String get repeatYearly => 'Tahunan';

  @override
  String get fastDawud => 'Puasa Daud';

  @override
  String get fastDawudHint => 'Sehari puasa, sehari tidak';

  @override
  String get fastWhiteDaysHint => 'Tanggal 13, 14, dan 15 bulan Hijriah';

  @override
  String get fastShawwal => 'Enam hari Syawal';

  @override
  String get fastShawwalHint =>
      'Direncanakan tanggal 2 sampai 7. Anda bisa mengubahnya di bawah.';

  @override
  String get fastAshura => 'Asyura dan sehari sebelumnya';

  @override
  String get fastDayByDay => 'Hari demi hari';

  @override
  String get fastDayByDayHint =>
      'Rencana Anda ditandai. Ketuk hari untuk menambah atau melewatkannya.';

  @override
  String get fastUndoDays => 'Urungkan perubahan hari tertentu';

  @override
  String get fastFridayHint =>
      'Hari Jumat dipuasai bersama hari sebelum atau sesudahnya.';

  @override
  String get noFastingDay => 'Tidak ada puasa pada hari ini';

  @override
  String get fastBeforeRamadanHint =>
      'Satu atau dua hari sebelum Ramadan tidak dipuasai, kecuali oleh yang biasa berpuasa pada hari itu.';

  @override
  String get fastEveryDayHint =>
      'Berpuasa setiap hari tidak dianjurkan. Puasa terbaik adalah selang sehari.';

  @override
  String get fastArafahHint => 'Bagi yang tidak sedang berhaji';

  @override
  String get sunset => 'Matahari terbenam';

  @override
  String get sunHighest => 'Matahari di puncaknya';

  @override
  String get afterFajrPrayer => 'Setelah salat Subuh';

  @override
  String get afterAsrPrayer => 'Setelah salat Asar';

  @override
  String get forbiddenTimes => 'Waktu terlarang untuk salat';

  @override
  String noVoluntaryUntil(String time) {
    return 'Tidak ada salat sunah sampai $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Ini tentang salat sunah. Menurut kebanyakan ulama, salat wajib yang terlambat tetap dikerjakan pada waktu itu. Mereka berbeda pendapat tentang salat yang memiliki sebab, seperti tahiyatul masjid. Menit saat matahari terbit, tengah hari, dan terbenam adalah perkiraan.';

  @override
  String exportedWithout(String names) {
    return 'Cadangan tersimpan. Terlalu besar untuk disertakan: $names';
  }

  @override
  String get month => 'Bulan';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint =>
      'Tahun ketika bulan ini tidak memiliki tanggal itu dilewati.';

  @override
  String get ok => 'OK';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get settingsLostTitle => 'Beberapa setelan rusak';

  @override
  String get settingsLostBody =>
      'Setelan itu tidak dapat dibaca dan kembali ke nilai bawaan. Alarm, penanda, dan kemajuan bacaan Anda tidak berubah. Periksa kota dan pengingat Anda.';

  @override
  String get damagedAlarms =>
      'Beberapa alarm tersimpan rusak dan tidak akan berbunyi. Hapus lalu atur kembali.';

  @override
  String get deleteDamagedAlarms => 'Hapus alarm yang rusak';

  @override
  String get alarmsNotLoaded =>
      'Alarm Anda tidak dapat dimuat. Tutup Ascend lalu buka kembali.';

  @override
  String get planFailed => 'Pengingat dan alarm tidak dapat diperbarui';

  @override
  String get planFailedHint =>
      'Yang sudah diatur tetap berbunyi. Ketuk untuk mencoba lagi.';

  @override
  String get errorLog => 'Bagikan catatan kesalahan';

  @override
  String get errorLogHint =>
      'Membantu menemukan masalah. Tetap di ponsel ini sampai Anda membagikannya.';

  @override
  String get startFailed => 'Ascend tidak dapat dimulai';

  @override
  String get startFailedHint =>
      'Tidak ada yang dihapus. Coba lagi atau mulai ulang ponsel Anda.';

  @override
  String get exportFailed => 'Cadangan tidak dapat disimpan.';

  @override
  String get soundFailed => 'Berkas audio ini tidak dapat ditambahkan.';

  @override
  String deleteSound(String name) {
    return 'Hapus $name?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Pengingat dan alarm yang memakainya akan memutar “$sound”.';
  }

  @override
  String get deleteLabel => 'Hapus';

  @override
  String get remindersAreOff => 'Pengingat nonaktif';

  @override
  String get turnOn => 'Aktifkan';

  @override
  String get bellOneDay =>
      'Hanya untuk hari ini. Setelah itu setelan Anda berlaku lagi.';

  @override
  String get restore => 'Pulihkan';

  @override
  String backupFrom(String date) {
    return 'Cadangan ini dari $date.';
  }

  @override
  String get undoForDays => 'Anda dapat mengurungkannya di sini selama 7 hari.';

  @override
  String get resetConfirm =>
      'Rencana puasa, koreksi waktu, waktu iqamah, pengingat, tampilan aplikasi, dan semua setelan lain kembali ke bawaan. Lokasi, bahasa, alarm, penanda, kemajuan bacaan, dan hitungan Anda tetap ada.';

  @override
  String get undoReplace => 'Urungkan pemulihan atau reset';

  @override
  String backFrom(String date) {
    return 'Semuanya kembali seperti pada $date.';
  }

  @override
  String get undone => 'Semuanya kembali seperti semula';

  @override
  String get backupPrivate =>
      'Siapa pun yang memiliki berkas ini dapat membacanya, termasuk lokasi Anda.';

  @override
  String get notSaved => 'Perubahan Anda tidak disimpan';

  @override
  String get keepEditing => 'Lanjutkan mengedit';

  @override
  String get notLoaded => 'Ini tidak dapat dimuat.';

  @override
  String get timeZoneUnknown => 'Pilih zona waktu dari daftar.';

  @override
  String get startAgainHint => 'Semua hitungan zikir ini dihapus.';

  @override
  String get wrongAnswer => 'Belum benar. Coba lagi.';

  @override
  String get colorGreen => 'Hijau';

  @override
  String get colorBlue => 'Biru';

  @override
  String get colorPurple => 'Ungu';

  @override
  String get colorRed => 'Merah';

  @override
  String get colorOrange => 'Oranye';

  @override
  String get colorOlive => 'Zaitun';

  @override
  String get colorGray => 'Abu-abu';

  @override
  String searchLimited(String count) {
    return 'Hanya $count ayat pertama yang ditampilkan. Tambahkan kata untuk mempersempit.';
  }

  @override
  String get fastDaysUndone => 'Perubahan hari tertentu dihapus';

  @override
  String get settingsReset => 'Setelan kembali ke bawaan';
}
