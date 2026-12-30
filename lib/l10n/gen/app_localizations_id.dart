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
  String get jumuah => 'Jumat';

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
  String get wholeDay => 'Lihat sehari penuh';

  @override
  String get onlyPrayers => 'Hanya salat';

  @override
  String get otherTimesHint =>
      'Terbit, Duha, tengah malam, dan sepertiga malam terakhir, di halaman sehari penuh.';

  @override
  String get allTimesInSky => 'Semua waktu di langit';

  @override
  String get allTimesInSkyHint =>
      'Terbit, Duha, tengah malam, dan sepertiga terakhir di lintasan matahari di atas beranda.';

  @override
  String get remindersStay => 'Pengingatnya tetap datang';

  @override
  String get doneToday => 'Selesai hari ini';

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
  String get update => 'Gunakan tempat ini';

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
  String get anchor => 'Kapan';

  @override
  String get before => 'Sebelum';

  @override
  String get after => 'Setelah';

  @override
  String get offset => 'Berapa lama';

  @override
  String get repeat => 'Ulangi';

  @override
  String get label => 'Nama';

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
  String get challenge => 'Tantangan';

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
  String get choose => 'Gunakan suara ini';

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
  String get afterPrayerAthkar => 'Zikir setelah salat';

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
      'Saat Anda membuka Ascend di tempat lain, aplikasi bertanya dulu.';

  @override
  String get checkMethod =>
      'Anda berpindah negara. Periksa metode perhitungan di setelan.';

  @override
  String get calculation => 'Metode waktu salat';

  @override
  String get method => 'Metode';

  @override
  String get ownAngles => 'Sudut sendiri';

  @override
  String get ownAnglesHint =>
      'Seberapa jauh matahari di bawah ufuk. Masjid Anda dapat memberi tahu sudutnya.';

  @override
  String get fajrAngle => 'Sudut Subuh';

  @override
  String get ishaAngle => 'Sudut Isya';

  @override
  String get madhab => 'Waktu Asar';

  @override
  String get madhabShafi => 'Standar (Syafii, Maliki, Hambali)';

  @override
  String get madhabHanafi => 'Hanafi (lebih lambat)';

  @override
  String get highLatitude => 'Subuh dan Isya pada malam yang pendek';

  @override
  String get automatic => 'Otomatis (disarankan)';

  @override
  String get middleOfNight => 'Sampai pertengahan malam';

  @override
  String get seventhOfNight => 'Dalam sepertujuh pertama dan terakhir malam';

  @override
  String get twilightAngle => 'Menurut sudut metode';

  @override
  String get useSuggested => 'Gunakan metode yang lazim di negara saya';

  @override
  String get adjustments => 'Sesuaikan waktu (menit)';

  @override
  String get iqama => 'Ikamah';

  @override
  String get iqamaHint =>
      'Menampilkan ikamah masjid Anda di bawah tiap salat di beranda, dihitung dari azan. Tanpa pengingat.';

  @override
  String sermonAt(String time) {
    return 'Khotbah $time';
  }

  @override
  String get hasJumuah => 'Salat Jumat pada hari Jumat';

  @override
  String get hasJumuahHint =>
      'Pada hari Jumat, salat Jumat menggantikan Zuhur, dengan pengingatnya sendiri. Matikan jika Anda salat Zuhur di rumah.';

  @override
  String get sermonFixed => 'Khotbah pada jam tetap';

  @override
  String get dhuhrFixed => 'Ikamah Zuhur pada jam tetap';

  @override
  String get fixedTime => 'Jam tetap';

  @override
  String get fixedTimeHint =>
      'Pengingat sebelum dan sesudahnya dihitung dari jam ini. Pengingat saat waktu salat tetap datang ketika Zuhur masuk.';

  @override
  String get dhuhrFixedHint =>
      'Tidak dipakai pada hari ketika Zuhur masuk lebih lambat.';

  @override
  String get off => 'Nonaktif';

  @override
  String get display => 'Bahasa dan tampilan';

  @override
  String get language => 'Bahasa';

  @override
  String get clockFormat => 'Format waktu';

  @override
  String get use12Hour => 'Format 12 jam (AM/PM)';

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
  String get pureBlack => 'Hitam pekat';

  @override
  String get pureBlackHint =>
      'Untuk mode gelap. Dapat menghemat baterai pada layar OLED.';

  @override
  String get dynamicColor => 'Warna wallpaper';

  @override
  String get dynamicColorHint =>
      'Memakai warna wallpaper Anda, bukan warna aksen di bawah.';

  @override
  String get accentColor => 'Warna aksen';

  @override
  String get notifications => 'Notifikasi';

  @override
  String get allowReminders => 'Pengingat';

  @override
  String get persistentNotification => 'Notifikasi hitung mundur';

  @override
  String get persistentAndroidHint =>
      'Notifikasi senyap yang tetap ada dengan salat berikutnya. Jika Anda geser, ia kembali selama ini aktif.';

  @override
  String get persistentIosHint =>
      'iPhone tidak mengizinkan notifikasi permanen. Ascend memakai Aktivitas Langsung. iOS mengakhirinya setelah sekitar 8 jam, dan ia kembali saat Ascend dibuka. Widget selalu terkini.';

  @override
  String get showPersistent => 'Tampilkan salat berikutnya';

  @override
  String get showLiveActivity => 'Tampilkan Aktivitas Langsung';

  @override
  String get showAllPrayers => 'Tampilkan semua salat saat dibentangkan';

  @override
  String get showOnLockScreen => 'Tampilkan di layar kunci';

  @override
  String get reminders => 'Pengingat';

  @override
  String get defaultForAll => 'Semua salat';

  @override
  String usesRuleOf(String name) {
    return 'Sama dengan “$name”';
  }

  @override
  String useRuleOf(String name) {
    return 'Gunakan setelan “$name”';
  }

  @override
  String get enabled => 'Ingatkan saya';

  @override
  String get atTime => 'Pada waktu salat';

  @override
  String get delivery => 'Cara memberi tahu';

  @override
  String get deliverySilent => 'Senyap';

  @override
  String get deliveryStandard => 'Suara';

  @override
  String get deliveryAdhan => 'Azan penuh';

  @override
  String get adhanPlaceholderHint =>
      'Pilih rekaman Anda di Suara. Sampai saat itu, nada pendek yang diputar.';

  @override
  String get quietHours => 'Jam tenang';

  @override
  String get quietHoursHint =>
      'Pada jam-jam ini pengingat datang tanpa suara atau getaran, termasuk Subuh jika jatuh di dalamnya. Alarm tetap berbunyi.';

  @override
  String get from => 'Dari';

  @override
  String get to => 'Sampai';

  @override
  String get silenceAdhan => 'Senyapkan azan';

  @override
  String get silenceAdhanHint =>
      'Rekaman Anda tidak diputar. Pengingat datang tanpa suara.';

  @override
  String get alarmDefaultsHint => 'Alarm baru dimulai dengan setelan ini.';

  @override
  String get volumeRamp => 'Mulai pelan';

  @override
  String get morningEnds => 'Pagi berakhir saat';

  @override
  String get eveningStarts => 'Petang dimulai saat';

  @override
  String get eveningEnds => 'Petang berakhir saat';

  @override
  String get counter => 'Penghitung';

  @override
  String get haptics => 'Bergetar saat menghitung';

  @override
  String get dailyReset => 'Mulai lagi setiap hari';

  @override
  String get dailyResetHint =>
      'Hitungan semua zikir dihapus saat Subuh. Zikir setelah salat dihapus di setiap salat.';

  @override
  String get font => 'Font';

  @override
  String get keepAwake => 'Layar tetap menyala saat membaca';

  @override
  String get hijriCalendar => 'Kalender Hijriah';

  @override
  String get maghribRule =>
      'Hari Hijriah dimulai saat Magrib, dan tanggal berganti saat itu.';

  @override
  String get calendarSystem => 'Kalender';

  @override
  String get ummAlQura => 'Umm al-Qura (Arab Saudi)';

  @override
  String get tabular => 'Pola tetap';

  @override
  String get dayAdjustment => 'Sesuaikan hari';

  @override
  String get dayAdjustmentHint =>
      'Gunakan ini jika bulan dimulai pada hari lain di tempat Anda. Ramadan, Ayyamul Bidh, dan alarm Hijriah ikut bergeser.';

  @override
  String get reliability => 'Pastikan alarm berbunyi';

  @override
  String get reliabilityAndroid =>
      'Beberapa ponsel menahan pengingat dan alarm untuk menghemat daya. Izinkan semuanya di sini agar datang tepat waktu.';

  @override
  String get reliabilityIos =>
      'iPhone menyimpan hingga 64 notifikasi mendatang. Ascend mengisinya lagi saat dibuka dan saat iOS mengizinkan, jadi buka aplikasi setiap beberapa hari.';

  @override
  String get permissions => 'Izin';

  @override
  String get permissionNotifications => 'Notifikasi';

  @override
  String get permissionNotificationsWhy =>
      'Tanpa ini, pengingat, hitung mundur, dan layar alarm tidak dapat muncul.';

  @override
  String get permissionExact => 'Alarm tepat';

  @override
  String get permissionExactWhy =>
      'Tanpa ini, pengingat dan alarm bisa terlambat.';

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
  String get rescheduleNow => 'Atur semuanya lagi';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders pengingat dan $alarms alarm telah diatur';
  }

  @override
  String get diagnostics => 'Berikutnya';

  @override
  String scheduledCount(int count) {
    return '$count diatur di ponsel ini';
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
      'Ponsel Anda juga dapat membisukan atau menyembunyikan tiap jenis notifikasi.';

  @override
  String get shownDetails => 'Yang ditampilkan widget';

  @override
  String get showHijriDate => 'Tanggal Hijriah';

  @override
  String get showCity => 'Kota';

  @override
  String get showSunrise => 'Sertakan waktu terbit dalam daftar';

  @override
  String get showCountdown => 'Sisa waktu';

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
  String get askOnHome => 'Tanyakan apakah saya berpuasa';

  @override
  String get askOnHomeHint =>
      'Pada hari di luar rencana Anda, beranda bertanya. Setelah menjawab ya, beranda menghitung mundur ke buka puasa.';

  @override
  String get fastingRemindersHint =>
      'Pengingat ini datang pada hari-hari rencana Anda. Pengingat buka puasa juga datang saat Anda menyatakan di beranda bahwa Anda berpuasa.';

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
  String dayEndsIn(String time) {
    return 'Siang berakhir dalam $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'Malam berakhir dalam $time';
  }

  @override
  String get breakFast => 'Waktunya berbuka puasa';

  @override
  String get remindersOff =>
      'Pengingat nonaktif di setelan notifikasi, jadi pengingat ini tidak akan datang.';

  @override
  String get fastCompleted => 'Puasa selesai';

  @override
  String get notFasting => 'Tidak berpuasa';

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
  String get nothingScheduled => 'Tidak ada yang diatur.';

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
  String get importFailed =>
      'Berkas ini tidak dapat dipulihkan. Pilih berkas yang dibuat dengan “Cadangkan”. Jika berasal dari Ascend yang lebih baru, perbarui dulu.';

  @override
  String get resetSettings => 'Atur ulang setelan';

  @override
  String get resetHint =>
      'Menghapus rencana puasa, koreksi waktu, pengingat, dan semua setelan lain. Lokasi, bahasa, alarm, dan penanda tetap ada.';

  @override
  String get about => 'Tentang';

  @override
  String get support => 'Dukung pengembangan';

  @override
  String get supportHint => 'Kontribusi sukarela · membuka patreon.com';

  @override
  String get supportMission =>
      'Ascend gratis untuk semua orang, tanpa iklan dan tanpa akun. Jika bermanfaat bagi Anda, Anda dapat membantu membiayai pengembangannya.';

  @override
  String get supportFree =>
      'Semua fitur gratis. Kontribusi bersifat sukarela dan tidak membuka apa pun di aplikasi.';

  @override
  String get openPatreon => 'Buka Patreon';

  @override
  String get supportThanks => 'Senang ini membantu Anda hari ini';

  @override
  String get supportAsk =>
      'Ascend gratis untuk semua orang. Jika berkenan, Anda dapat membantu agar tetap demikian.';

  @override
  String get maybeLater => 'Mungkin nanti';

  @override
  String get supportLater =>
      'Kami tidak akan bertanya lagi. Anda selalu dapat menemukannya di Setelan.';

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
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get privacyPolicyHint => 'Dalam bahasa Inggris · terbuka di browser';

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
  String get channelReminders => 'Pengingat';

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
  String get adhanVolume => 'Volume suara Anda sendiri';

  @override
  String get volumeHint => '100% sekeras volume alarm ponsel Anda.';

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
      'Untuk menu, judul, dan terjemahan. Font tanpa huruf Arab memakai font ponsel untuk teks Arab.';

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
  String get dndStart => 'Dimulai setelah azan';

  @override
  String get dndLength => 'Berlangsung';

  @override
  String dndFromAdhan(String length) {
    return 'Sejak azan, selama $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes setelah azan, selama $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'Sejak ikamah, selama $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'Sejak khotbah, selama $length';
  }

  @override
  String get dndTarawih => 'Isya dengan Tarawih berlangsung';

  @override
  String get dndTarawihHint =>
      'Hanya di bulan Ramadan. Mati: sama seperti hari lain.';

  @override
  String get dndTimesHint =>
      'Dengan waktu ikamah, dimulai saat itu. Ketuk satu salat untuk memberinya waktu sendiri.';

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
  String get pageApp => 'Sama dengan aplikasi';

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
  String get highLatitudeHint =>
      'Pilihan lain untuk malam yang pendek mungkin membantu.';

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
  String secondsShort(int count) {
    return '$count dtk';
  }

  @override
  String get firstReading => 'Bacaan saya';

  @override
  String get readings => 'Bacaan';

  @override
  String get readingsHint =>
      'Membuka Al-Qur’an dari beranda menyimpan posisi Anda dan dihitung untuk target. Membuka surah, markah, atau hasil pencarian tidak mengubah apa pun.';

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
      'Mungkin ada benda magnetis di dekat Anda. Jauhi logam dan pengeras suara, dan lepas casing magnetis. Lalu gerakkan ponsel membentuk angka delapan.';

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
      'Ayat yang Anda baca setelah membuka Al-Qur’an dari beranda dihitung, masing-masing sekali sehari. Hanya Anda yang melihat ini.';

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
  String get hijri => 'Hijriah';

  @override
  String get monthTitle => 'Waktu sebulan';

  @override
  String get downloadTimes => 'Unduh jadwal salat';

  @override
  String get ownPeriod => 'Periode lain';

  @override
  String get filePdf => 'PDF untuk dicetak';

  @override
  String get fileCalendar => 'Aplikasi kalender';

  @override
  String get fileCalendarHint =>
      'Menambahkan setiap salat ke kalender Anda. Entri tidak berubah bila Anda mengganti tempat atau metode di sini.';

  @override
  String get importHint =>
      'Menggantikan setelan, alarm, penanda, dan kemajuan di ponsel ini.';

  @override
  String get prayerTimes => 'Waktu salat';

  @override
  String get saveAthkar => 'Simpan zikir ini';

  @override
  String get saved => 'Tersimpan';

  @override
  String get share => 'Bagikan';

  @override
  String get asImage => 'Bagikan atau simpan sebagai gambar';

  @override
  String get imageSquare => 'Persegi';

  @override
  String get imagePortrait => 'Potret';

  @override
  String get imageStory => 'Story';

  @override
  String get translation => 'Terjemahan';

  @override
  String get translationHint =>
      'Dalam bahasa Inggris, di bawah teks Arab Al-Qur’an, zikir, dan penghitung.';

  @override
  String get translationByTap =>
      'Dalam teks bersambung, ketuk ayat untuk membacanya.';

  @override
  String get transliteration => 'Transliterasi';

  @override
  String get reward => 'Keutamaan';

  @override
  String get transliterationHint =>
      'Bunyi teks Arab dalam huruf Latin, untuk penghitung serta zikir pagi, petang, dan setelah salat.';

  @override
  String get belowArabic => 'Di bawah teks Arab';

  @override
  String get sizeBelowArabic => 'Ukuran di bawah teks Arab';

  @override
  String get rewardHint =>
      'Keutamaan yang dijanjikan hadis, atau catatan tentangnya.';

  @override
  String get meaningAndTafsir => 'Makna dan tafsir';

  @override
  String get textColor => 'Warna teks';

  @override
  String get alignLeft => 'Rata kiri';

  @override
  String get alignCenter => 'Rata tengah';

  @override
  String get alignRight => 'Rata kanan';

  @override
  String get fileFailed => 'Gagal. Mungkin penyimpanan ponsel penuh.';

  @override
  String get gradeSahih => 'Sahih (autentik)';

  @override
  String get gradeHasan => 'Hasan (baik)';

  @override
  String get companionWords => 'Ucapan seorang sahabat';

  @override
  String get openSource => 'Buka sumber di peramban';

  @override
  String get noBrowser =>
      'Tidak ada aplikasi di ponsel ini yang dapat membuka tautan.';

  @override
  String get narratedIn => 'Sumber riwayat';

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
  String untilNext(String prayer) {
    return 'menuju $prayer';
  }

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
  String noVoluntaryAfter(String prayer, String time) {
    return 'Setelah $prayer: tanpa salat sunah sampai $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Ini tentang salat sunah. Menurut kebanyakan ulama, salat wajib yang terlambat tetap dikerjakan pada waktu itu. Mereka berbeda pendapat tentang salat yang memiliki sebab, seperti tahiyatul masjid.';

  @override
  String get forbiddenMinutesHint =>
      'Menit saat matahari terbit, tengah hari, dan terbenam adalah perkiraan.';

  @override
  String get whichPrayersAllowed => 'Salat apa yang boleh?';

  @override
  String get isAllowed => 'Boleh';

  @override
  String get isNotAllowed => 'Tidak boleh';

  @override
  String get notAtThreeTimes =>
      'Tidak saat matahari terbit, di puncak dan terbenam';

  @override
  String get allFourSchools => 'Keempat mazhab';

  @override
  String get schoolsButHanafi => 'Mazhab Maliki, Syafii, dan Hanbali';

  @override
  String get schoolHanafi => 'Mazhab Hanafi';

  @override
  String get schoolsButShafii => 'Mazhab Hanafi, Maliki, dan Hanbali';

  @override
  String get shafiiAndOthers =>
      'Mazhab Syafii, juga Ibnu Taimiyah, Ibnul Qayyim, Ibnu Baz, dan Ibnu Utsaimin';

  @override
  String get todaysAsr => 'Asar hari ini, juga saat matahari terbenam';

  @override
  String get todaysAsrNote =>
      'Siapa mendapat satu rakaat sebelum terbenam, ia mendapat Asar. Jangan menundanya sampai saat itu.';

  @override
  String get funeralAfterFajrAsr => 'Salat jenazah setelah Subuh dan Asar';

  @override
  String get funeralNote =>
      'Saat matahari terbit, di puncak, dan terbenam, mazhab berbeda pendapat.';

  @override
  String get missedPrayer => 'Salat wajib yang terlewat';

  @override
  String get missedPrayerNote =>
      'Siapa lupa salat, ia mengerjakannya saat ingat.';

  @override
  String get prayerWithReason => 'Salat sunah yang punya sebab';

  @override
  String get prayerWithReasonNote =>
      'Seperti dua rakaat saat masuk masjid, atau salat gerhana.';

  @override
  String get otherVoluntary => 'Salat sunah lainnya';

  @override
  String get otherVoluntaryNote =>
      'Kerjakan sebelum atau sesudah waktu-waktu ini.';

  @override
  String get forbiddenExceptions => 'Pengecualian';

  @override
  String get middayMaliki =>
      'Tengah hari bukan waktu terlarang dalam mazhab Maliki. Dalam mazhab Syafii, bukan pada hari Jumat.';

  @override
  String get meccaExceptions =>
      'Di Makkah, mazhab Syafii membolehkan salat kapan saja. Mazhab Hanbali membolehkan dua rakaat setelah tawaf.';

  @override
  String get whyForbidden => 'Mengapa waktu-waktu ini?';

  @override
  String get whyForbiddenText =>
      'Saat matahari terbit dan terbenam, para penyembahnya bersujud kepadanya. Di tengah hari, Jahanam dinyalakan. Demikian Nabi ﷺ menjelaskannya.';

  @override
  String get forbiddenSummaryNote =>
      'Ringkasan singkat Ensiklopedia Fikih Kuwait (jilid 7) dan ensiklopedia fikih dorar.net. Belum ada ulama yang memeriksa halaman ini. Ikuti mazhab Anda atau tanyakan kepada orang berilmu.';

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
  String get soundFailed =>
      'Berkas ini tidak dapat ditambahkan. Coba berkas audio lain.';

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
  String get notSaved => 'Tidak disimpan';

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
  String get ownColor => 'Warna pilihan sendiri';

  @override
  String get ownPicture => 'Gambar pilihan sendiri';

  @override
  String get pictureFailed => 'Gambar ini tidak dapat dibuka. Coba yang lain.';

  @override
  String get accentShades =>
      'Aplikasi membuat nuansa terang dan gelap dari warna ini, sehingga teks tetap mudah dibaca.';

  @override
  String get colorTeal => 'Toska';

  @override
  String get colorPink => 'Merah muda';

  @override
  String get colorYellow => 'Kuning';

  @override
  String get colorBrown => 'Cokelat';

  @override
  String compassOffBy(String degrees) {
    return 'Arah perkiraan: bisa meleset $degrees°.';
  }

  @override
  String get qiblaAhead => 'Kiblat kira-kira di depan Anda.';

  @override
  String searchLimited(String count) {
    return 'Hanya $count ayat pertama yang ditampilkan. Tambahkan kata untuk mempersempit.';
  }

  @override
  String get fastDaysUndone => 'Perubahan hari tertentu dihapus';

  @override
  String get settingsReset => 'Setelan kembali ke bawaan';

  @override
  String get resetPage => 'Atur ulang halaman ini';

  @override
  String get pageReset => 'Halaman ini kembali ke bawaan';

  @override
  String get remindersOnHint => 'Untuk salat, zikir, puasa, dan waktu lainnya.';

  @override
  String get remindersOffHint =>
      'Tidak ada pengingat yang datang. Alarm tetap berbunyi dan hitung mundur tetap ada.';

  @override
  String offsetBefore(String offset) {
    return '$offset sebelumnya';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset sesudahnya';
  }

  @override
  String get silentHint => 'Datang tanpa suara atau getaran.';

  @override
  String get soundHint =>
      'Tidak berbunyi saat ponsel Anda dalam mode senyap atau Jangan Ganggu.';

  @override
  String get adhanHint =>
      'Memutar seluruh rekaman Anda pada waktu salat. Anda dapat menghentikannya dari notifikasi.';

  @override
  String get addAdhanHint =>
      'Untuk mendengar azan, tambahkan rekaman Anda sendiri di Suara.';

  @override
  String get ownSoundsHint =>
      'Untuk azan dan suara lain yang Anda tambahkan. 100% sekeras nada dering ponsel Anda.';

  @override
  String get timeLeftHint =>
      'Jika nonaktif, hanya waktu salat yang ditampilkan.';

  @override
  String get expandHint => 'Geser notifikasi ke bawah untuk melihatnya.';

  @override
  String get removeAfterHint =>
      'Pengingat yang datang lebih awal juga hilang saat waktunya tiba.';

  @override
  String changeTo(String mode) {
    return 'Ubah ke: $mode';
  }

  @override
  String get methodHint =>
      'Terutama mengubah Subuh dan Isya. Pilih yang dipakai masjid Anda.';

  @override
  String get madhabHint =>
      'Mazhab berbeda tentang awal Asar. Menurut Hanafi lebih lambat.';

  @override
  String get shortNightsHint =>
      'Penting di tempat jauh dari khatulistiwa, yang mungkin tidak benar-benar gelap di musim panas.';

  @override
  String get adjustmentsHint =>
      'Untuk masjid yang selalu beberapa menit lebih awal atau lambat. Pengingat dan alarm ikut bergeser.';

  @override
  String get gpsHint => 'Posisi Anda tetap berada di ponsel ini.';

  @override
  String get travelOnHint =>
      'Saat Anda membuka Ascend di tempat lain, waktunya menyesuaikan sendiri.';

  @override
  String get travelNeedsGps =>
      'Berfungsi setelah Anda mengetuk “Gunakan lokasi saya”.';

  @override
  String zoneOf(String city) {
    return 'waktu $city';
  }

  @override
  String get coordinatesHint =>
      'Untuk tempat yang tidak ada di daftar. Selatan dan barat bernilai negatif.';

  @override
  String get alarmDefaultsShared =>
      'Volume dan mulai pelan berlaku untuk semua alarm.';

  @override
  String get volumeRampHint =>
      'Alarm makin keras selama waktu ini, tidak langsung dengan volume penuh.';

  @override
  String get challengeHint =>
      'Lebih sulit dilakukan saat setengah tidur. Untuk menunda tidak diperlukan.';

  @override
  String get anchorHint => 'Ikut bergeser bersama waktu ini dari hari ke hari.';

  @override
  String get labelHint => 'Ditampilkan saat alarm berbunyi.';

  @override
  String get noSnoozeHint => 'Alarm tidak memiliki tombol tunda.';

  @override
  String get snoozeLimitHint =>
      'Alarm yang tidak dihentikan selama 10 menit akan menunda sendiri sampai jatah ini habis.';

  @override
  String get hijriMonthsHint => 'Mengikuti setelan kalender Hijriah Anda.';

  @override
  String get widgetLook => 'Tampilan kedua widget';

  @override
  String opacityHint(String percent) {
    return 'Pada $percent, wallpaper Anda terlihat di baliknya.';
  }

  @override
  String get morningEndsHint =>
      'Beranda menawarkan zikir pagi dari Subuh sampai saat itu.';

  @override
  String get eveningHint =>
      'Beranda menawarkan zikir petang di antara waktu ini.';

  @override
  String arrivesAfter(String prayer) {
    return 'Datang setelah $prayer.';
  }

  @override
  String get tapOpensAthkar => 'Ketuk untuk membuka zikirnya.';

  @override
  String get athkarSoundHint =>
      'Suara dan getarannya sama dengan “Semua salat” di setelan notifikasi.';

  @override
  String get dailyResetOffHint =>
      'Hitungan tetap ada sampai Anda memilih “Mulai lagi”. Penghitung zikir tetap dihapus saat Subuh.';

  @override
  String get counterSettings => 'Setelan penghitung';

  @override
  String get keepAwakeHint => 'Memakai lebih banyak baterai.';

  @override
  String get goToPageOrJuz => 'Buka halaman atau juz';

  @override
  String get languageHint => 'Untuk aplikasi, notifikasi, dan widget.';

  @override
  String showsTime(String time) {
    return 'Menampilkan $time.';
  }

  @override
  String get firstWeekdayHint => 'Untuk kalender dan daftar hari.';

  @override
  String get thicknessHint => 'Untuk bilah dan lingkaran zikir dan Al-Qur’an.';

  @override
  String get animationSpeedHint =>
      'Makin tinggi makin cepat. Tidak ada animasi saat ponsel Anda mengurangi gerakan.';

  @override
  String get calendarSystemHint => 'Keduanya bisa berbeda satu atau dua hari.';

  @override
  String get rescheduleHint =>
      'Coba ini jika ada yang tidak datang. Setelan Anda tetap seperti semula.';

  @override
  String get nothingReplaced =>
      'Tidak ada yang diubah, karena cara untuk kembali tidak dapat disimpan. Kosongkan penyimpanan lalu coba lagi.';

  @override
  String get undoFailed => 'Ini tidak dapat diurungkan.';

  @override
  String get qiblaNeedsPlace => 'Pilih lokasi Anda untuk melihat kiblat.';

  @override
  String get satellites => 'Satelit';

  @override
  String get satellitesSearching => 'Mencari';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'Dalam $distance · $used dari $inView dipakai';
  }

  @override
  String satellitesWithin(String distance) {
    return 'Dalam $distance. Ponsel ini tidak memberi tahu berapa satelit yang dipakai.';
  }

  @override
  String satellitesInView(String inView) {
    return 'Terlihat: $inView. Paling baik di luar atau di dekat jendela.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Waktu sejak posisi terakhir: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Tanpa satelit, kiblat di sini bisa meleset hingga $degrees°.';
  }

  @override
  String get satellitesNotAllowed =>
      'Izinkan lokasi persis Anda untuk memakai satelit. Data tetap di ponsel ini.';

  @override
  String get satellitesOff =>
      'Lokasi di ponsel ini mati. Ketuk untuk menyalakannya.';

  @override
  String get satellitesUnavailable =>
      'Ponsel ini tidak dapat menerima satelit. Tempat yang Anda pilih dipakai.';

  @override
  String get memorize => 'Hafalan';

  @override
  String get memorizeIntro =>
      'Hafalkan beberapa ayat, dan Ascend menghadirkannya kembali sebelum Anda lupa.';

  @override
  String get memorizeTeacher =>
      'Ascend tidak dapat mendengar Anda. Pelajari pelafalannya dengan seorang guru.';

  @override
  String get memorizeChoose => 'Pilih yang akan dihafal';

  @override
  String get memorizeNone => 'Mulai dengan surah pendek';

  @override
  String ofVerses(String count, String total) {
    return '$count dari $total ayat';
  }

  @override
  String get addVerses => 'Tambah ayat';

  @override
  String get someVerses => 'Ayat';

  @override
  String get fromVerse => 'Dari ayat';

  @override
  String get toVerse => 'Sampai ayat';

  @override
  String get knowAlready => 'Saya sudah hafal ini';

  @override
  String knowAlreadyHint(int count) {
    return 'Ayat ini muncul untuk diulang selama $count hari ke depan.';
  }

  @override
  String get memorizeFromHere => 'Hafalkan mulai dari sini';

  @override
  String get alreadyOnList => 'Ayat-ayat ini sudah ada di daftar Anda.';

  @override
  String versesAdded(String place) {
    return '$place ada di daftar Anda';
  }

  @override
  String get stopReviewing => 'Berhenti mengulang';

  @override
  String stopReviewingAsk(String place) {
    return 'Berhenti mengulang $place? Kemajuannya akan dihapus.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place tidak lagi diulang';
  }

  @override
  String get learnRead =>
      'Bacalah ayat ini beberapa kali, dengan suara jika bisa.';

  @override
  String get learnEveryOther =>
      'Setiap kata kedua ditutup. Ucapkan seluruh ayat.';

  @override
  String get learnFirstWord => 'Hanya kata pertama yang terlihat.';

  @override
  String get learnMemory => 'Sekarang dari hafalan.';

  @override
  String get learnJoined => 'Sekarang bersama ayat sebelumnya.';

  @override
  String get nextStep => 'Lanjut';

  @override
  String get again => 'Ulangi';

  @override
  String get skip => 'Lewati';

  @override
  String get sayThenUncover => 'Ucapkan ayatnya, lalu bukalah.';

  @override
  String get showNextWord => 'Tampilkan kata berikutnya';

  @override
  String get showVerse => 'Tampilkan ayat';

  @override
  String get howDidItGo => 'Bagaimana hasilnya?';

  @override
  String get neededHelp => 'Perlu bantuan';

  @override
  String get hesitated => 'Ragu-ragu';

  @override
  String get knewIt => 'Hafal';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kembali dalam $count hari',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Kembali besok';

  @override
  String verseOf(String count, String total) {
    return 'Ayat $count dari $total';
  }

  @override
  String get answersSaved => 'Jawaban Anda sejauh ini tersimpan.';

  @override
  String get coveredWord => 'Kata tertutup';

  @override
  String coveredVerse(String verse) {
    return 'Ayat $verse, tertutup';
  }

  @override
  String get doneForToday => 'Selesai untuk hari ini';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat diulang',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat dihafal',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Berikutnya: $place, dalam $count hari',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Berikutnya: $place, besok';
  }

  @override
  String surahFirm(String surah) {
    return '$surah sudah kuat';
  }

  @override
  String get close => 'Tutup';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ulangi $count ayat',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hafalkan $count ayat baru',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue =>
      'Tidak ada yang perlu diulang hari ini. Anda bisa menghafal yang baru.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat perlu diulang besok.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sekitar $count menit',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Belum dimulai';

  @override
  String get hifzLearning => 'Sedang dihafal';

  @override
  String get hifzNeedsReview => 'Perlu diulang';

  @override
  String get hifzFirm => 'Kuat';

  @override
  String get hifzFirmMeaning =>
      'Kuat: setiap ayat tetap Anda ingat selama dua minggu.';

  @override
  String get timePerDay => 'Waktu per hari';

  @override
  String get timePerDayHint =>
      'Bila pengulangan mengisi waktu ini, ayat baru menunggu.';

  @override
  String reviewEvery(int count) {
    return 'Ulangi semuanya setidaknya setiap $count hari';
  }

  @override
  String get helpedBefore => 'Kata bergaris bawah pernah perlu bantuan.';

  @override
  String get hadithAscend =>
      'Akan dikatakan kepada sahabat Al-Qur’an: “Bacalah dan naiklah, dan bacalah dengan tartil sebagaimana engkau membacanya di dunia.”';

  @override
  String get hadithAscendSource => 'at-Tirmidzi 2914';

  @override
  String get hadithConstant =>
      'Amalan yang paling dicintai Allah adalah yang paling terus-menerus, walaupun sedikit.';

  @override
  String get hadithConstantSource => 'al-Bukhari 6464';

  @override
  String get hadithKeepGoing =>
      'Jagalah Al-Qur’an dengan terus mengulangnya. Demi Dia yang jiwaku di tangan-Nya, ia lebih cepat lepas daripada unta dari ikatannya.';

  @override
  String get hadithKeepGoingSource => 'al-Bukhari 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'Yang Anda baca, hafalkan, dan ucapkan';

  @override
  String get zadMeaning =>
      'Zad berarti bekal perjalanan. Al-Qur’an menyebutkan bahwa sebaik-baik bekal adalah takwa (al-Baqarah 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Baca $count ayat',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Satu putaran zikir atau zikir harian Anda';

  @override
  String get carryOn => 'Lanjutkan dari tempat Anda berhenti.';

  @override
  String progressOf(String count, String total) {
    return '$count dari $total';
  }

  @override
  String get yourSurahs => '114 surah Anda';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ayat dibaca',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ayat dihafal',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => '5 minggu terakhir';

  @override
  String get restDayHint =>
      'Satu hari terlewat dalam seminggu tidak memutus hari berturut-turut Anda.';

  @override
  String get showZad => 'Tampilkan Zad';

  @override
  String get zadHidden =>
      'Disembunyikan di mana-mana. Kemajuan Anda tetap tersimpan.';

  @override
  String get dhikrThird => 'Zikir sebagai langkah ketiga';

  @override
  String stepsDoneToday(String done, String total) {
    return '$done dari $total langkah selesai hari ini';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Tampilkan di beranda';

  @override
  String get showOnHomeHint => 'Baris ini hilang saat hari ini selesai.';

  @override
  String get pause => 'Jeda';

  @override
  String get pauseHint =>
      'Pengulangan menunggu dan tidak ada pengingat. Hari-hari Anda tetap ada.';

  @override
  String get pauseOpen => 'Sampai saya melanjutkan';

  @override
  String get pauseUntilDate => 'Sampai tanggal tertentu';

  @override
  String get paused => 'Dijeda. Hari-hari Anda tetap seperti semula.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Selamat datang kembali. Hari ini dimulai dengan $count ayat.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Apabila seorang hamba sakit atau bepergian, dicatat baginya apa yang biasa ia kerjakan saat di rumah dan sehat.';

  @override
  String get hadithAwaySource => 'al-Bukhari 2996';

  @override
  String get remindMe => 'Ingatkan saya';

  @override
  String get remindAfterPrayer => 'Setelah salat';

  @override
  String get remindAtTime => 'Pada jam tertentu';

  @override
  String get remindOnce =>
      'Paling banyak sekali sehari, dan tidak saat Anda sudah selesai.';

  @override
  String get remindQuiet =>
      'Ini jatuh pada jam tenang Anda, jadi tidak ada pengingat.';

  @override
  String dueForReview(String place) {
    return 'Waktunya mengulang $place';
  }

  @override
  String readyToLearn(String place) {
    return '$place siap dihafal';
  }

  @override
  String get narrated => 'Diriwayatkan';

  @override
  String get yourOwnGoal => 'Target Anda sendiri';

  @override
  String get challengeKahf => 'Sepuluh ayat al-Kahf';

  @override
  String get challengeKahfTask => 'Hafalkan sepuluh ayat pertama.';

  @override
  String get challengeBaqara => 'Penutup al-Baqarah';

  @override
  String get challengeBaqaraTask => 'Hafalkan dua ayat terakhir.';

  @override
  String get challengeMulk => 'Al-Mulk';

  @override
  String get challengeMulkTask => 'Hafalkan 30 ayatnya, satu ayat sehari.';

  @override
  String get challengeJuzAmma => 'Juz Amma';

  @override
  String get challengeJuzAmmaTask =>
      'Hafalkan 37 surahnya, sepelan yang Anda mau.';

  @override
  String get challengeMonth => 'Al-Qur’an dalam sebulan';

  @override
  String get challengeMonthTask => 'Sekitar 20 halaman sehari.';

  @override
  String get challengeRamadan => 'Al-Qur’an di bulan Ramadan';

  @override
  String get challengeRamadanTask => 'Khatamkan bulan ini.';

  @override
  String get challengeSteady => 'Sedikit tapi rutin';

  @override
  String get challengeSteadyTask => 'Satu langkah pada 30 hari.';

  @override
  String get challengeFirm => 'Kuat kembali';

  @override
  String get challengeFirmTask => 'Ulangi semua yang perlu diulang.';

  @override
  String get challengeMornings => 'Sepekan zikir pagi';

  @override
  String get challengeMorningsTask => 'Zikir pagi Anda pada 7 hari.';

  @override
  String get challengeLengthHint =>
      'Jumlah hari hanyalah saran. Anda dapat mengubahnya.';

  @override
  String get stopChallenge => 'Hentikan tantangan';

  @override
  String challengeProgress(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get challengeOver =>
      'Harinya sudah habis, dan yang Anda kerjakan tetap ada. Lanjutkan?';

  @override
  String get carryOnButton => 'Lanjutkan';

  @override
  String get finishHere => 'Selesai di sini';

  @override
  String challengeComplete(String name) {
    return 'Tantangan selesai: $name';
  }

  @override
  String get inviteToChallenge => 'Ajak seseorang ke tantangan ini';

  @override
  String inviteMessage(String name, String link) {
    return '$name, di Ascend: $link';
  }

  @override
  String get inviteHint => 'Tautan hanya memuat nama tantangan.';

  @override
  String get unknownChallenge =>
      'Tantangan ini tidak ada di Ascend Anda. Pembaruan mungkin membantu.';

  @override
  String get milestones => 'Tonggak';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surah dihafal',
      one: 'Surah pertama dihafal',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Juz Amma dihafal';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz dihafal',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Seluruh Al-Qur’an dihafal';

  @override
  String get milestoneTeacher =>
      'Setorkan kepada guru yang dapat membenarkannya.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anda mengkhatamkan Al-Qur’an $count kali',
      one: 'Anda mengkhatamkan Al-Qur’an',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'Yang pertama datang bersama surah pertama Anda.';

  @override
  String get hadithLastTwo =>
      'Barang siapa membaca dua ayat terakhir al-Baqarah pada suatu malam, keduanya mencukupinya.';

  @override
  String get hadithLastTwoSource => 'al-Bukhari 5009, Muslim 807';

  @override
  String get hadithKahf =>
      'Barang siapa menghafal sepuluh ayat dari awal al-Kahf, ia dilindungi dari Dajjal.';

  @override
  String get hadithKahfSource => 'Muslim 809';

  @override
  String get hadithMulk =>
      'Ada satu surah dalam Al-Qur’an berisi tiga puluh ayat yang memberi syafaat kepada seseorang hingga ia diampuni. Itu al-Mulk.';

  @override
  String get hadithMulkSource => 'at-Tirmidzi 2891';

  @override
  String get hadithMonth =>
      'Nabi ﷺ menyuruh Abdullah bin Amr membaca Al-Qur’an dalam sebulan. Ketika ia berkata mampu lebih dari itu, beliau menyuruhnya dalam tujuh hari, dan jangan kurang.';

  @override
  String get hadithMonthSource => 'al-Bukhari 5054';

  @override
  String get hadithRamadan =>
      'Jibril menemui Nabi ﷺ setiap malam Ramadan dan mempelajari Al-Qur’an bersamanya.';

  @override
  String get hadithRamadanSource => 'al-Bukhari 1902, Muslim 2308';

  @override
  String get challengeLength => 'Lamanya';

  @override
  String get challengeRamadanLater => 'Bisa dimulai di bulan Ramadan.';

  @override
  String get challengeNothingToReview =>
      'Saat ini tidak ada yang perlu diulang.';

  @override
  String get editAlarm => 'Ubah alarm';

  @override
  String get wakeForFajr => 'Ingin bangun untuk Subuh?';

  @override
  String get wakeForFajrReason =>
      'Alarm berbunyi sampai Anda menghentikannya. Lonceng di beranda hanya mengirim notifikasi.';

  @override
  String get wakeForFajrHint => 'Anda dapat mengubahnya nanti di “Alarm”.';

  @override
  String get countAnywhere => 'Ketuk di mana saja untuk menghitung.';

  @override
  String get done => 'Selesai';

  @override
  String get showNames => 'Tampilkan nama';

  @override
  String get showStars => 'Tampilkan bintang';

  @override
  String get on => 'Aktif';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zikir',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'Tepat waktu';

  @override
  String get more => 'Lainnya';

  @override
  String get chooseDays => 'Pilih hari';

  @override
  String get wholeMonth => 'Sebulan penuh';

  @override
  String get firstTenDays => '10 hari pertama';

  @override
  String get lastTenDays => '10 hari terakhir';

  @override
  String firstTenDaysOf(String month) {
    return '10 hari pertama $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return '10 hari terakhir $month';
  }

  @override
  String get arrangeHome => 'Atur beranda';

  @override
  String get arrangeHomeHint =>
      'Tekan lama sebuah kartu di beranda untuk memindahkannya.';

  @override
  String hideCard(String name) {
    return 'Sembunyikan $name';
  }

  @override
  String get halfWidth => 'Setengah lebar';

  @override
  String get fullWidth => 'Lebar penuh';

  @override
  String get hiddenCards => 'Kartu tersembunyi';
}
