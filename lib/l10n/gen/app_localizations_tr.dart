// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Namaz';

  @override
  String get navQuran => 'Kur’an';

  @override
  String get navAthkar => 'Zikirler';

  @override
  String get navAlarms => 'Alarmlar';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get am => 'ÖÖ';

  @override
  String get pm => 'ÖS';

  @override
  String get fajr => 'İmsak';

  @override
  String get sunrise => 'Güneş';

  @override
  String get dhuhr => 'Öğle';

  @override
  String get asr => 'İkindi';

  @override
  String get maghrib => 'Akşam';

  @override
  String get isha => 'Yatsı';

  @override
  String get jumuah => 'Cuma';

  @override
  String get midnight => 'Gece yarısı';

  @override
  String get lastThird => 'Gecenin son üçte biri';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dakika',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saat',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saniye',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Sıradaki:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer, $duration sonra, saat $time';
  }

  @override
  String atTimeOf(String name) {
    return '$name vaktinde';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$name vaktinden $offset önce';
  }

  @override
  String afterTime(String offset, String name) {
    return '$name vaktinden $offset sonra';
  }

  @override
  String prayerNow(String prayer) {
    return '$prayer vakti girdi';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String get hijriMonth1 => 'Muharrem';

  @override
  String get hijriMonth2 => 'Safer';

  @override
  String get hijriMonth3 => 'Rebiülevvel';

  @override
  String get hijriMonth4 => 'Rebiülahir';

  @override
  String get hijriMonth5 => 'Cemaziyelevvel';

  @override
  String get hijriMonth6 => 'Cemaziyelahir';

  @override
  String get hijriMonth7 => 'Recep';

  @override
  String get hijriMonth8 => 'Şaban';

  @override
  String get hijriMonth9 => 'Ramazan';

  @override
  String get hijriMonth10 => 'Şevval';

  @override
  String get hijriMonth11 => 'Zilkade';

  @override
  String get hijriMonth12 => 'Zilhicce';

  @override
  String get eventNewYear => 'Hicri yılbaşı';

  @override
  String get eventAshura => 'Aşure Günü';

  @override
  String get eventRamadan => 'Ramazan başlangıcı';

  @override
  String get eventArafah => 'Arefe Günü';

  @override
  String get eventEidFitr => 'Ramazan Bayramı';

  @override
  String get eventEidAdha => 'Kurban Bayramı';

  @override
  String get eventWhiteDay => 'Eyyâm-ı bîd günü';

  @override
  String get today => 'Bugün';

  @override
  String get day => 'Gün';

  @override
  String get previousDay => 'Önceki gün';

  @override
  String get nextDay => 'Sonraki gün';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get monthTable => 'Tüm ayı gör';

  @override
  String get wholeDay => 'Tüm günü gör';

  @override
  String get onlyPrayers => 'Yalnızca namazlar';

  @override
  String get otherTimesHint =>
      'Bütün günün sayfasında güneş, kuşluk, gece yarısı ve gecenin son üçte biri.';

  @override
  String get allTimesInSky => 'Gökyüzünde tüm vakitler';

  @override
  String get allTimesInSkyHint =>
      'Ana sayfanın üstünde güneşin yolunda güneş, kuşluk, gece yarısı ve son üçte bir.';

  @override
  String get remindersStay => 'Hatırlatmaları gelmeye devam eder';

  @override
  String get doneToday => 'Bugün tamamlandı';

  @override
  String get calendar => 'Takvim';

  @override
  String get chooseLocation => 'Konum seç';

  @override
  String get locationNeeded =>
      'Namaz vakitlerini görmek için konumunuzu seçin.';

  @override
  String get timesUnavailable =>
      'Bu gün için burada namaz vakitleri hesaplanamıyor.';

  @override
  String untilTime(String time) {
    return '$time saatine kadar';
  }

  @override
  String iqamaAt(String time) {
    return 'Kamet $time';
  }

  @override
  String movedTo(String place) {
    return 'Şu an $place konumunda görünüyorsunuz.';
  }

  @override
  String get update => 'Bu yeri kullan';

  @override
  String get qibla => 'Kıble';

  @override
  String degreesFromNorth(int degrees) {
    return 'Kuzeyden $degrees°';
  }

  @override
  String get noCompass =>
      'Bu telefonda pusula verisi yok. Kuzeyden açıyı kullanın.';

  @override
  String get facingQibla => 'Kıbleye dönüksünüz.';

  @override
  String get compassHint =>
      'Telefonu yatay tutun, metal ve mıknatıslardan uzak durun.';

  @override
  String get newAlarm => 'Yeni alarm';

  @override
  String get noAlarms =>
      'Bir namaz vaktine göre alarm kurun, örneğin imsaktan 30 dakika önce. Alarm her gün vakitle birlikte değişir.';

  @override
  String get alarmDeleted => 'Alarm silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get once => 'Bir kez';

  @override
  String get everyDay => 'Her gün';

  @override
  String get ringsOnce => 'Gün seçilmedi, bu yüzden bir kez çalar.';

  @override
  String nextRings(String date, String time) {
    return 'Sonraki çalışlar: $date, $time';
  }

  @override
  String get noNextRing => 'Ne zaman çalacağını görmek için konumunuzu seçin.';

  @override
  String get anchor => 'Ne zaman';

  @override
  String get before => 'Önce';

  @override
  String get after => 'Sonra';

  @override
  String get offset => 'Ne kadar';

  @override
  String get repeat => 'Tekrar';

  @override
  String get label => 'Ad';

  @override
  String get vibrate => 'Titreşim';

  @override
  String get snooze => 'Ertele';

  @override
  String get dismiss => 'Kapat';

  @override
  String get stop => 'Durdur';

  @override
  String get snoozeLength => 'Erteleme süresi';

  @override
  String get snoozeLimit => 'Erteleme hakkı';

  @override
  String get challenge => 'Hedef görevi';

  @override
  String get challengeNone => 'Düğmeye dokun';

  @override
  String get challengeShake => 'Telefonu salla';

  @override
  String get challengeMath => 'İşlem çöz';

  @override
  String get challengeAndroidOnly =>
      'iPhone alarmları her zaman sistemin durdurma düğmesini gösterir, bu yüzden yalnızca Android’de geçerlidir.';

  @override
  String get shakeToDismiss => 'Kapatmak için telefonu sallayın';

  @override
  String get solveToDismiss => 'Kapatmak için bunu çözün';

  @override
  String get missedAlarm => 'Kaçırılan alarm';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get choose => 'Bu sesi kullan';

  @override
  String get sound => 'Ses';

  @override
  String get soundChime => 'Çan';

  @override
  String get soundSoft => 'Yumuşak';

  @override
  String get soundDawn => 'Şafak';

  @override
  String get pickAudio => 'Bu cihazdan ses ekle';

  @override
  String get iosSoundLimit =>
      'iPhone en fazla 30 saniyelik bildirim sesi çalar.';

  @override
  String increase(String label) {
    return '$label artır';
  }

  @override
  String decrease(String label) {
    return '$label azalt';
  }

  @override
  String get morningAthkar => 'Sabah zikirleri';

  @override
  String get eveningAthkar => 'Akşam zikirleri';

  @override
  String get afterPrayerAthkar => 'Namaz sonrası zikirler';

  @override
  String get athkarReminderBody => 'Ascend’i açıp okumak için dokunun.';

  @override
  String get searchAthkar => 'Zikir ara';

  @override
  String get allAthkar => 'Tüm zikirler';

  @override
  String get timeForThis => 'Şimdi bunların vakti';

  @override
  String get noResults => 'Sonuç yok';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String get startAgain => 'Baştan başla';

  @override
  String get progress => 'İlerleme';

  @override
  String get sessionDone => 'Hepsi tamam. Allah kabul etsin.';

  @override
  String get countRepetition => 'Bir tekrar say';

  @override
  String get searchQuran => 'Sure ve ayet ara';

  @override
  String get surahs => 'Sureler';

  @override
  String get juz => 'Cüz';

  @override
  String get bookmarks => 'Yer imleri';

  @override
  String get meccan => 'Mekkî';

  @override
  String get medinan => 'Medenî';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayet',
    );
    return '$_temp0';
  }

  @override
  String juzNumber(int number) {
    return '$number. cüz';
  }

  @override
  String hizbNumber(int number) {
    return '$number. hizb';
  }

  @override
  String pageNumber(int number) {
    return 'Sayfa $number';
  }

  @override
  String get noBookmarks => 'Yer imi eklemek için okurken bir ayete dokunun.';

  @override
  String get addBookmark => 'Yer imi ekle';

  @override
  String get removeBookmark => 'Yer imini kaldır';

  @override
  String get searchSettings => 'Ayarlarda ara';

  @override
  String get location => 'Konum';

  @override
  String get useGps => 'Konumumu kullan';

  @override
  String get locating => 'Konumunuz bulunuyor…';

  @override
  String get searchCity => 'Şehir ara';

  @override
  String get coordinates => 'Koordinatlar';

  @override
  String get enterCoordinates => 'Koordinat gir';

  @override
  String get useCoordinates => 'Bu koordinatları kullan';

  @override
  String get latitude => 'Enlem';

  @override
  String get longitude => 'Boylam';

  @override
  String get timeZone => 'Saat dilimi';

  @override
  String get invalidCoordinates =>
      'Enlem −90 ile 90, boylam −180 ile 180 arasında olmalıdır.';

  @override
  String get locationDenied =>
      'Ascend için konum erişimi kapalı. Şehrinizi arayın veya ayarlardan izin verin.';

  @override
  String get locationOff =>
      'Bu telefonda konum kapalı. Açın veya şehrinizi arayın.';

  @override
  String get locationFailed =>
      'Konumunuz bulunamadı. Açık havada deneyin veya şehrinizi arayın.';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get autoUpdateLocation => 'Seyahatte güncelle';

  @override
  String get autoUpdateLocationHint =>
      'Ascend’i başka bir yerde açtığınızda önce sorar.';

  @override
  String get checkMethod =>
      'Ülke değiştirdiniz. Ayarlardan hesaplama yöntemini kontrol edin.';

  @override
  String get calculation => 'Namaz vakti yöntemi';

  @override
  String get method => 'Yöntem';

  @override
  String get ownAngles => 'Kendi açılarım';

  @override
  String get ownAnglesHint =>
      'Güneşin ufkun ne kadar altında olduğu. Caminiz kendi açılarını söyleyebilir.';

  @override
  String get fajrAngle => 'İmsak açısı';

  @override
  String get ishaAngle => 'Yatsı açısı';

  @override
  String get madhab => 'İkindi vakti';

  @override
  String get madhabShafi => 'Standart (Şafii, Maliki, Hanbeli)';

  @override
  String get madhabHanafi => 'Hanefi (daha geç)';

  @override
  String get highLatitude => 'Kısa gecelerde imsak ve yatsı';

  @override
  String get automatic => 'Otomatik (önerilen)';

  @override
  String get middleOfNight => 'Gecenin ortasına kadar';

  @override
  String get seventhOfNight => 'Gecenin ilk ve son yedide biri içinde';

  @override
  String get twilightAngle => 'Yöntemin açısına göre';

  @override
  String get useSuggested => 'Ülkemde yaygın olan yöntemi kullan';

  @override
  String get adjustments => 'Vakitleri ayarla (dakika)';

  @override
  String get iqama => 'Kamet';

  @override
  String get iqamaHint =>
      'Caminizin kametini ana sayfada her namazın altında, ezandan itibaren gösterir. Hatırlatma yapmaz.';

  @override
  String sermonAt(String time) {
    return 'Hutbe $time';
  }

  @override
  String get hasJumuah => 'Cuma günleri Cuma namazı';

  @override
  String get hasJumuahHint =>
      'Cuma günleri öğlenin yerini Cuma alır ve kendi hatırlatmaları olur. Öğleyi evde kılıyorsanız kapatın.';

  @override
  String get sermonFixed => 'Hutbe sabit saatte';

  @override
  String get dhuhrFixed => 'Öğle kameti sabit saatte';

  @override
  String get fixedTime => 'Sabit saat';

  @override
  String get fixedTimeHint =>
      'Öncesi ve sonrası için hatırlatmalar buna göre sayılır. Namaz vaktindeki hatırlatma yine öğle girince gelir.';

  @override
  String get dhuhrFixedHint =>
      'Öğlenin bundan sonra girdiği günlerde kullanılmaz.';

  @override
  String get off => 'Kapalı';

  @override
  String get display => 'Dil ve görünüm';

  @override
  String get language => 'Dil';

  @override
  String get clockFormat => 'Saat biçimi';

  @override
  String get use12Hour => '12 saat biçimi (ÖÖ/ÖS)';

  @override
  String get use24Hour => '24 saat biçimi';

  @override
  String get arabicDigits => 'Arap-Hint rakamları';

  @override
  String get firstWeekday => 'Haftanın ilk günü';

  @override
  String get appearance => 'Görünüm';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Telefonla aynı';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get pureBlack => 'Tam siyah';

  @override
  String get pureBlackHint =>
      'Koyu mod için. OLED ekranlarda pil tasarrufu sağlayabilir.';

  @override
  String get dynamicColor => 'Duvar kâğıdı renkleri';

  @override
  String get dynamicColorHint =>
      'Aşağıdaki vurgu rengi yerine duvar kâğıdınızın renklerini alır.';

  @override
  String get accentColor => 'Vurgu rengi';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get allowReminders => 'Hatırlatmalar';

  @override
  String get persistentNotification => 'Geri sayım bildirimi';

  @override
  String get persistentAndroidHint =>
      'Sıradaki namazı gösteren, yerinde duran sessiz bir bildirim. Kaydırıp silerseniz bu ayar açıkken geri gelir.';

  @override
  String get persistentIosHint =>
      'iPhone kalıcı bildirime izin vermez. Ascend bunun yerine Canlı Etkinlik kullanır. iOS yaklaşık 8 saat sonra bitirir, Ascend açılınca geri gelir. Araç takımları hep günceldir.';

  @override
  String get showPersistent => 'Sonraki namazı göster';

  @override
  String get showLiveActivity => 'Canlı Etkinlik göster';

  @override
  String get showAllPrayers => 'Genişletince tüm vakitleri göster';

  @override
  String get showOnLockScreen => 'Kilit ekranında göster';

  @override
  String get reminders => 'Hatırlatmalar';

  @override
  String get defaultForAll => 'Tüm namazlar';

  @override
  String usesRuleOf(String name) {
    return '“$name” ile aynı';
  }

  @override
  String useRuleOf(String name) {
    return '“$name” ayarlarını kullan';
  }

  @override
  String get enabled => 'Hatırlat';

  @override
  String get atTime => 'Namaz vaktinde';

  @override
  String get delivery => 'Uyarma şekli';

  @override
  String get deliverySilent => 'Sessiz';

  @override
  String get deliveryStandard => 'Sesli';

  @override
  String get deliveryAdhan => 'Tam ezan';

  @override
  String get adhanPlaceholderHint =>
      'Ses bölümünden kaydınızı seçin. O zamana kadar kısa bir ses çalar.';

  @override
  String get quietHours => 'Sessiz saatler';

  @override
  String get quietHoursHint =>
      'Bu saatlerde hatırlatmalar ses ve titreşim olmadan gelir; bu saatlere denk gelirse imsak da. Alarmlar yine çalar.';

  @override
  String get from => 'Başlangıç';

  @override
  String get to => 'Bitiş';

  @override
  String get silenceAdhan => 'Ezanı sessize al';

  @override
  String get silenceAdhanHint => 'Kaydınız çalmaz. Hatırlatma sessizce gelir.';

  @override
  String get alarmDefaultsHint => 'Yeni alarmlar bunlarla başlar.';

  @override
  String get volumeRamp => 'Hafif başla';

  @override
  String get morningEnds => 'Sabahın bitişi';

  @override
  String get eveningStarts => 'Akşamın başlangıcı';

  @override
  String get eveningEnds => 'Akşamın bitişi';

  @override
  String get counter => 'Sayaç';

  @override
  String get haptics => 'Sayarken titreş';

  @override
  String get dailyReset => 'Her gün baştan başla';

  @override
  String get dailyResetHint =>
      'Tüm zikirlerin sayıları imsakta, namaz sonrası zikirlerinki her namazda sıfırlanır.';

  @override
  String get font => 'Yazı tipi';

  @override
  String get keepAwake => 'Okurken ekranı açık tut';

  @override
  String get hijriCalendar => 'Hicri takvim';

  @override
  String get maghribRule =>
      'Hicri gün akşam ezanıyla başlar, tarih o zaman değişir.';

  @override
  String get calendarSystem => 'Takvim';

  @override
  String get ummAlQura => 'Ümmü’l-Kura (Suudi Arabistan)';

  @override
  String get tabular => 'Sabit düzen';

  @override
  String get dayAdjustment => 'Gün ayarı';

  @override
  String get dayAdjustmentHint =>
      'Yaşadığınız yerde ay başka bir günde başladıysa kullanın. Ramazan, eyyâm-ı bîd ve hicri alarmlar da kayar.';

  @override
  String get reliability => 'Alarmların çalmasını sağla';

  @override
  String get reliabilityAndroid =>
      'Bazı telefonlar güç tasarrufu için hatırlatma ve alarmları geciktirir. Vaktinde gelmeleri için buradaki her şeye izin verin.';

  @override
  String get reliabilityIos =>
      'iPhone en fazla 64 bekleyen bildirim tutar. Ascend açıldığında ve iOS izin verdiğinde yeniler, bu yüzden uygulamayı birkaç günde bir açın.';

  @override
  String get permissions => 'İzinler';

  @override
  String get permissionNotifications => 'Bildirimler';

  @override
  String get permissionNotificationsWhy =>
      'Bu olmadan hatırlatma, geri sayım veya alarm ekranı görünemez.';

  @override
  String get permissionExact => 'Kesin alarmlar';

  @override
  String get permissionExactWhy =>
      'Bu olmadan hatırlatmalar ve alarmlar gecikebilir.';

  @override
  String get permissionFullScreen => 'Tam ekran alarmlar';

  @override
  String get permissionFullScreenWhy =>
      'Çalan alarmı kilit ekranının üzerinde gösterir.';

  @override
  String get permissionSystemAlarms => 'Sistem alarmları';

  @override
  String get permissionSystemAlarmsWhy =>
      'iOS 26 ve sonrasında alarmlar sessiz modda da çalar. Önceki sürümler tekrarlanan uyarılar gönderir.';

  @override
  String get battery => 'Kısıtlamasız pil';

  @override
  String get batteryWhy =>
      'Telefonun güç tasarrufu için hatırlatmaları geciktirmesini önler.';

  @override
  String get backgroundRefresh => 'Arka planda yenileme';

  @override
  String get backgroundRefreshWhy =>
      'iOS’un gelecek hatırlatmaları yenilemesini sağlar.';

  @override
  String makerSettings(String maker) {
    return '$maker arka plan ayarları';
  }

  @override
  String get makerSettingsWhy =>
      'Bu telefon arka plandaki uygulamaları durdurabilir. Ascend’in kendiliğinden başlamasına izin verin.';

  @override
  String get allow => 'İzin ver';

  @override
  String get allowed => 'İzin verildi';

  @override
  String get open => 'Aç';

  @override
  String get rescheduleNow => 'Her şeyi yeniden kur';

  @override
  String rescheduled(int reminders, int alarms) {
    return '$reminders hatırlatma ve $alarms alarm kuruldu';
  }

  @override
  String get diagnostics => 'Sırada';

  @override
  String scheduledCount(int count) {
    return 'Bu telefonda $count kayıt kurulu';
  }

  @override
  String get fastingToday => 'Bugün oruçlu musunuz?';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get fasting => 'Oruçlu';

  @override
  String get changeAnswer => 'Yanıtı değiştir';

  @override
  String get northShort => 'K';

  @override
  String get preview => 'Önizleme';

  @override
  String get notificationTextHint =>
      'Bildirimlerdeki yazı, telefonunuzun yazı boyutunu izler.';

  @override
  String get notificationIcon => 'Bildirim simgesi';

  @override
  String get iconMoon => 'Bu gecenin ayı';

  @override
  String get iconPrayer => 'Sıradaki namaz';

  @override
  String get iconSymbol => 'Ascend simgesi';

  @override
  String get appIcon => 'Uygulama simgesi';

  @override
  String get iconGraphite => 'Grafit';

  @override
  String get iconCobalt => 'Kobalt';

  @override
  String get iconNavy => 'Lacivert';

  @override
  String get iconWhite => 'Beyaz';

  @override
  String get iconBlack => 'Siyah';

  @override
  String get iconEmerald => 'Zümrüt';

  @override
  String get iconDome => 'Kubbe';

  @override
  String get iconCrescent => 'Hilal';

  @override
  String get iconGateway => 'Kapı';

  @override
  String get iconStar => 'Yıldız';

  @override
  String get appIconHint =>
      'Yeni simge, uygulamadan çıktıktan kısa süre sonra görünür.';

  @override
  String get notificationColor => 'Bildirim rengi';

  @override
  String get iftarCountdown => 'İftara geri sayım';

  @override
  String get iftarCountdownHint =>
      'Oruç tuttuğunuz günlerde, imsaktan akşama kadar.';

  @override
  String get showMoon => 'Tarihin yanında ay';

  @override
  String get reminderLook => 'Hatırlatmalar ne göstersin';

  @override
  String get reminderCountdownHint =>
      'Önceden gelen hatırlatmalarda namaza kalan süre.';

  @override
  String get popUp => 'Ekranda belir';

  @override
  String get popUpHint =>
      'Kapalıyken hatırlatmalar doğrudan bildirim paneline gider. Tam ezan ve alarmlar durdurabilmeniz için her zaman belirir.';

  @override
  String get removeAfter => 'Şu süre sonra kaldır';

  @override
  String get keepUntilDismissed => 'Kapatılana kadar';

  @override
  String get colorAmber => 'Kehribar';

  @override
  String get colorNeutral => 'Nötr';

  @override
  String get tryNotification => 'Bildirimi dene';

  @override
  String get notificationsBlocked =>
      'Ascend bildirimleri kapalı. Telefon ayarlarından açın.';

  @override
  String get phoneNotificationSettings => 'Telefonun bildirim ayarları';

  @override
  String get phoneNotificationSettingsHint =>
      'Telefonunuz da her bildirim türünü sessize alabilir veya gizleyebilir.';

  @override
  String get shownDetails => 'Araç takımlarının gösterdikleri';

  @override
  String get showHijriDate => 'Hicri tarih';

  @override
  String get showCity => 'Şehir';

  @override
  String get showSunrise => 'Listeye güneşi ekle';

  @override
  String get showCountdown => 'Kalan süre';

  @override
  String get showPrayerList => 'Tüm namaz vakitleri';

  @override
  String get showPrayerListHint =>
      'Yaklaşık 4 sütunluk geniş bir araç takımı gerekir.';

  @override
  String get homeWidget => 'Ana ekran araç takımı';

  @override
  String get addWidget => 'Ana ekrana ekle';

  @override
  String get addWidgetFailed =>
      'Ana ekranınız buradan ekleyemiyor. Ana ekrana uzun basıp Araç takımları’nı seçin.';

  @override
  String get background => 'Arka plan';

  @override
  String get opacity => 'Arka plan opaklığı';

  @override
  String get askOnHome => 'Oruçlu olup olmadığımı sor';

  @override
  String get askOnHomeHint =>
      'Planınız dışındaki günlerde ana sayfa sorar. Evet derseniz iftara geri sayar.';

  @override
  String get fastingRemindersHint =>
      'Planınızdaki günlerde gelirler. İftar hatırlatmaları, ana sayfada oruçlu olduğunuzu söylediğinizde de gelir.';

  @override
  String get suhoorReminder => 'Sahur bitmeden önce';

  @override
  String get iftarReminder => 'İftardan önce';

  @override
  String get iftarNowReminder => 'İftar vaktinde';

  @override
  String get fastingDays => 'Oruç planı';

  @override
  String get fastingDaysHint =>
      'Ascend bu günlerde, ana ekranda hayır demedikçe sizi oruçlu sayar. Bayram ve teşrik günleri hiçbir zaman dahil edilmez.';

  @override
  String get fastMondayThursday => 'Pazartesi ve perşembe';

  @override
  String get fastWhiteDays => 'Eyyâm-ı bîd';

  @override
  String get suhoor => 'Sahur';

  @override
  String get iftar => 'İftar';

  @override
  String suhoorEndsIn(String time) {
    return 'Sahurun bitmesine $time';
  }

  @override
  String iftarIn(String time) {
    return 'İftara $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'Günün bitmesine $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'Gecenin bitmesine $time';
  }

  @override
  String get breakFast => 'İftar vakti';

  @override
  String get remindersOff =>
      'Hatırlatmalar bildirim ayarlarında kapalı olduğundan bunlar gelmez.';

  @override
  String get fastCompleted => 'Oruç tamamlandı';

  @override
  String get notFasting => 'Oruçlu değil';

  @override
  String get nextHolidays => 'Yaklaşan dinî günler';

  @override
  String get holidaysHint =>
      'Tarihler hesaplanmıştır. Hilalin görülmesine göre bir iki gün değişebilir.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün sonra',
      one: 'Yarın',
      zero: 'Bugün',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'Geri sayım sıradaki namaza geçer';

  @override
  String get nothingScheduled => 'Kurulu bir şey yok.';

  @override
  String get data => 'Verileriniz';

  @override
  String get exportSettings => 'Yedekle';

  @override
  String get exportHint =>
      'Size ait her şeyi tek dosyaya kaydeder: ayarlar, konum, alarmlar, oruç planı, yer imleri, okuma ilerlemesi, sayılar, eklediğiniz sesler ve uygulama simgesi.';

  @override
  String get exported => 'Yedek kaydedildi';

  @override
  String get importSettings => 'Yedeği geri yükle';

  @override
  String get imported => 'Yedek geri yüklendi';

  @override
  String get importFailed =>
      'Bu dosya geri yüklenemez. “Yedekle” ile oluşturulmuş birini seçin. Daha yeni bir Ascend’den geliyorsa önce güncelleyin.';

  @override
  String get resetSettings => 'Ayarları sıfırla';

  @override
  String get resetHint =>
      'Oruç planınızı, vakit düzeltmelerini, hatırlatmaları ve diğer tüm ayarları siler. Konum, dil, alarmlar ve yer imleri kalır.';

  @override
  String get about => 'Hakkında';

  @override
  String get support => 'Geliştirmeyi destekle';

  @override
  String get supportHint => 'Gönüllü katkı · patreon.com açılır';

  @override
  String get supportMission =>
      'Ascend herkes için ücretsizdir; reklam ve hesap yoktur. Size faydası oluyorsa geliştirme masraflarına katkıda bulunabilirsiniz.';

  @override
  String get supportFree =>
      'Tüm özellikler ücretsizdir. Katkı gönüllüdür ve uygulamada hiçbir şeyin kilidini açmaz.';

  @override
  String get openPatreon => 'Patreon’u aç';

  @override
  String get supportThanks => 'Bugün faydalı olmasına sevindik';

  @override
  String get supportAsk =>
      'Ascend herkes için ücretsizdir. İsterseniz böyle kalmasına yardımcı olabilirsiniz.';

  @override
  String get maybeLater => 'Belki sonra';

  @override
  String get supportLater =>
      'Bir daha sormayacağız. Bunu her zaman ayarlarda bulabilirsiniz.';

  @override
  String get version => 'Sürüm';

  @override
  String get licenses => 'Lisanslar';

  @override
  String get credits => 'Emeği geçenler';

  @override
  String get offlinePromise =>
      'Ascend tamamen telefonunuzda çalışır. İnternete asla bağlanmaz.';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get privacyPolicyHint => 'İngilizce · tarayıcıda açılır';

  @override
  String get welcome => 'Ascend’e hoş geldiniz';

  @override
  String get whereAreYou => 'Neredesiniz?';

  @override
  String get locationReason =>
      'Namaz vakitleri konumunuza bağlıdır. Konum bu telefonda kalır.';

  @override
  String get howCalculated => 'Vakitler nasıl hesaplansın?';

  @override
  String get methodReason =>
      'Bölgenizde yaygın yöntem budur. Caminizle karşılaştırın, gerekirse değiştirin.';

  @override
  String get stayOnTime => 'Vaktinde olun';

  @override
  String get permissionsReason =>
      'Hatırlatma ve alarmların gecikmemesi için izin verin. Sonradan ayarlardan değiştirebilirsiniz.';

  @override
  String get back => 'Geri';

  @override
  String get start => 'Başla';

  @override
  String get channelReminders => 'Hatırlatmalar';

  @override
  String get channelSilent => 'Sessiz hatırlatmalar';

  @override
  String get channelAdhan => 'Tam ezan';

  @override
  String get repeatWeekly => 'Haftalık';

  @override
  String get repeatInterval => 'Birkaç günde bir';

  @override
  String get repeatMonthly => 'Aylık';

  @override
  String get repeatDates => 'Seçilen tarihler';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count haftada bir',
      one: 'Her hafta',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günde bir',
      one: 'Her gün',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Ne sıklıkla';

  @override
  String get startingOn => 'Başlangıç';

  @override
  String monthlyOn(String days) {
    return 'Her ay: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Her hicri ay: $days';
  }

  @override
  String get hijriMonths => 'Hicri ayları kullan';

  @override
  String get monthDayHint => 'Seçilen günün olmadığı aylar atlanır.';

  @override
  String get addDate => 'Tarih ekle';

  @override
  String get removeDate => 'Bu tarihi kaldır';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarih',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Her gün için farklı saat';

  @override
  String get noUpcoming => 'Yaklaşan gün yok. En az bir gün seçin.';

  @override
  String get clockTime => 'Saat';

  @override
  String get ringAt => 'Çalma saati';

  @override
  String get duha => 'Kuşluk';

  @override
  String get fajrEnded => 'Sabah namazının vakti çıktı';

  @override
  String get otherTimes => 'Diğer vakitler';

  @override
  String get duhaHint =>
      'Kuşluk, güneş doğduktan yaklaşık 15 dakika sonra başlar ve güneş tepe noktasını geçmeden yaklaşık 10 dakika önce biter.';

  @override
  String get monochrome => 'Tek renk';

  @override
  String get tasbeeh => 'Zikir sayacı';

  @override
  String get tasbeehHint => 'Zikri kaynağıyla sayın';

  @override
  String get beforeSleep => 'Uykudan önce';

  @override
  String get goal => 'Hedefim';

  @override
  String get noGoal => 'Hedef yok';

  @override
  String get noNarratedCount =>
      'Bunun için rivayet edilen bir sayı yok, hedef sizin seçiminizdir.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tur tamamlandı',
      zero: 'Henüz tur yok',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Bugün: $count';
  }

  @override
  String get undoCount => 'Birini geri al';

  @override
  String get moon => 'Ay';

  @override
  String get moonNew => 'Yeni ay';

  @override
  String get moonWaxingCrescent => 'Büyüyen hilal';

  @override
  String get moonFirstQuarter => 'İlk dördün';

  @override
  String get moonWaxingGibbous => 'Büyüyen şişkin ay';

  @override
  String get moonFull => 'Dolunay';

  @override
  String get moonWaningGibbous => 'Küçülen şişkin ay';

  @override
  String get moonLastQuarter => 'Son dördün';

  @override
  String get moonWaningCrescent => 'Küçülen hilal';

  @override
  String moonLit(String percent) {
    return '$percent aydınlık';
  }

  @override
  String get nextPhases => 'Sonraki evreler';

  @override
  String get moonHint =>
      'Saat diliminize göre hesaplanmıştır. Hicri ay, yeni aydan bir gün veya daha sonra hilalle başlar, bu yüzden tarihler biraz farklıdır.';

  @override
  String get chooseDhikr => 'Başka zikir seç';

  @override
  String get hapticStrength => 'Titreşim gücü';

  @override
  String get hapticMilestones => 'Yalnızca sayı tamamlanınca';

  @override
  String get hapticMilestonesHint =>
      'Her sayıda değil, bir ifade veya tur bitince titreşir.';

  @override
  String get hapticHint => 'Sessiz modda titreşim olmaz.';

  @override
  String get hapticUnsupported => 'Bu cihaz titreşemiyor.';

  @override
  String resetToDefault(String label) {
    return '$label varsayılana dön';
  }

  @override
  String get motionAndProgress => 'Animasyon ve ilerleme';

  @override
  String get animationSpeed => 'Animasyon hızı';

  @override
  String get progressThickness => 'İlerleme çubuğu kalınlığı';

  @override
  String get tapToTry => 'Denemek için sayıya dokunun';

  @override
  String get alarmVolume => 'Alarm sesi';

  @override
  String get adhanVolume => 'Kendi seslerinizin düzeyi';

  @override
  String get volumeHint => '%100, telefonunuzun alarm sesi kadar yüksektir.';

  @override
  String get listen => 'Dinle';

  @override
  String get custom => 'Özel';

  @override
  String numberRange(String min, String max) {
    return '$min ile $max arası';
  }

  @override
  String get arabicFont => 'Arapça yazı tipi';

  @override
  String get interfaceFont => 'Uygulama yazı tipi';

  @override
  String get phoneFont => 'Telefonun yazı tipi';

  @override
  String get defaultLabel => 'Varsayılan';

  @override
  String get fontSample => 'Sözlerin en güzeli Allah’ı anmaktır.';

  @override
  String get interfaceFontHint =>
      'Menüler, başlıklar ve çeviriler için. Arap harfi içermeyenler Arapça için telefonunkini kullanır.';

  @override
  String get quranFontHint =>
      'Yalnızca Osmanî hattın tüm işaretlerini içeren yazı tipleri listelenir.';

  @override
  String get minutesUnit => 'dakika';

  @override
  String get hapticFollow => 'Telefonun dokunma titreşimini izle';

  @override
  String get hapticFollowHint =>
      'Telefonda dokunma titreşimi kapalıysa sayarken de titreşmez.';

  @override
  String get deliveryVibrate => 'Yalnızca titreşim';

  @override
  String get vibration => 'Titreşim';

  @override
  String get vibrationBrief => 'Kısa';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Uzun';

  @override
  String get vibrationPulsing => 'Aralıklı';

  @override
  String get dnd => 'Namazda sessizlik';

  @override
  String get dndSwitch => 'Namaz sırasında telefonu sustur';

  @override
  String get dndHint =>
      'Her namazda Rahatsız Etme’yi açar, sonra kapatır. Kendiniz açtıysanız açık kalır.';

  @override
  String get dndPrayers => 'Namazlar';

  @override
  String get dndStart => 'Ezandan sonra başlar';

  @override
  String get dndLength => 'Sürer';

  @override
  String dndFromAdhan(String length) {
    return 'Ezandan itibaren, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return 'Ezandan $minutes sonra, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'Kametten itibaren, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'Hutbeden itibaren, $length';
  }

  @override
  String get dndTarawih => 'Teravihle yatsı sürer';

  @override
  String get dndTarawihHint =>
      'Yalnızca Ramazan’da. Kapalı: diğer günlerdeki kadar.';

  @override
  String get dndTimesHint =>
      'Kamet saati varsa onunla başlar. Kendi süresini vermek için bir namaza dokunun.';

  @override
  String get dndAllows => 'Yine de gelenler';

  @override
  String get dndPriority => 'Telefonumun izin verdikleri';

  @override
  String get dndAlarmsOnly => 'Yalnızca alarmlar';

  @override
  String get dndAllowsHint =>
      'Kişi ve uygulamaları telefonun Rahatsız Etme ayarlarından seçin. Ascend hatırlatmaları bu sürede sessiz kalır.';

  @override
  String get permissionDnd => 'Rahatsız Etme erişimi';

  @override
  String get permissionDndWhy =>
      'Ascend’in Rahatsız Etme’yi açıp kapatmasını sağlar.';

  @override
  String get dndTurnsOn => 'Rahatsız Etme açılır';

  @override
  String get dndTurnsOff => 'Rahatsız Etme kapanır';

  @override
  String get readingLayout => 'Düzen';

  @override
  String get layoutFlowing => 'Kesintisiz metin';

  @override
  String get pageColor => 'Sayfa rengi';

  @override
  String get pageApp => 'Uygulamayla aynı';

  @override
  String get pageSepia => 'Sepya';

  @override
  String get pageNight => 'Sıcak koyu';

  @override
  String get goTo => 'Git';

  @override
  String get page => 'Sayfa';

  @override
  String get textAndPage => 'Metin ve sayfa';

  @override
  String get copyVerse => 'Ayeti kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get highLatitudeHint =>
      'Kısa geceler için başka bir seçim yardımcı olabilir.';

  @override
  String get openCalculation => 'Namaz vakti yöntemini aç';

  @override
  String hoursShort(int count) {
    return '$count sa';
  }

  @override
  String minutesShort(int count) {
    return '$count dk';
  }

  @override
  String secondsShort(int count) {
    return '$count sn';
  }

  @override
  String get firstReading => 'Okumam';

  @override
  String get readings => 'Okumalar';

  @override
  String get readingsHint =>
      'Kur’an’ı ana ekrandan açmak yerinizi saklar ve hedefinize sayılır. Bir sure, yer işareti veya arama sonucu açmak hiçbir şeyi değiştirmez.';

  @override
  String get newReading => 'Yeni okuma';

  @override
  String get editReading => 'Okumayı düzenle';

  @override
  String get readingName => 'Ad';

  @override
  String get readingNameHint => 'Örneğin Ezber';

  @override
  String get startsAt => 'Başlangıç';

  @override
  String get lastVerseRead => 'Son okunan ayet';

  @override
  String get surah => 'Sure';

  @override
  String get verse => 'Ayet';

  @override
  String get deleteReading => 'Okumayı sil';

  @override
  String get deleteReadingHint =>
      'Yeri ve ilerlemesi silinir. Hedefiniz ve seriniz kalır.';

  @override
  String yourPlace(String place) {
    return 'Yeriniz: $place';
  }

  @override
  String get continueLabel => 'Devam';

  @override
  String get startReading => 'Okumaya başla';

  @override
  String quartersOf(String juz) {
    return '$juz dörtte birleri';
  }

  @override
  String get bookmarkRemoved => 'Yer imi kaldırıldı';

  @override
  String get accuracyHigh => 'Yüksek doğruluk';

  @override
  String get accuracyMedium => 'Orta doğruluk';

  @override
  String get accuracyLow => 'Düşük doğruluk';

  @override
  String get accuracyUnknown => 'Bu telefon doğruluğunu bildirmiyor';

  @override
  String accuracyWithin(String degrees) {
    return 'Yaklaşık $degrees° sapmayla';
  }

  @override
  String get calibrateHint =>
      'İyileşene kadar telefonu birkaç kez sekiz çizerek hareket ettirin.';

  @override
  String get magnetNearby =>
      'Yakında manyetik bir şey olabilir. Metal ve hoparlörlerden uzaklaşın, manyetik kılıfı çıkarın. Sonra telefonu sekiz çizerek hareket ettirin.';

  @override
  String get compassUnreliable => 'Henüz pusulaya güvenmeyin.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Çalmasına $duration var';
  }

  @override
  String get vibrateOnlyHint =>
      'Hatırlatmalar ses veya ezan yerine titreşir. Alarmlar yine çalar.';

  @override
  String get layoutVerses => 'Ayet listesi';

  @override
  String get layoutAyah => 'Ayet ayet';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get dailyGoalHint =>
      'Kur’an’ı ana ekrandan açıp okuduğunuz ayetler sayılır, her biri günde bir kez. Bunu yalnızca siz görürsünüz.';

  @override
  String versesToday(String count, String goal) {
    return 'Bugün $goal ayetten $count';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün üst üste',
      one: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Bugünkü hedef tamam';

  @override
  String surahFinished(String surah) {
    return '$surah bitti';
  }

  @override
  String get quranFinished => 'Kur’an’ı hatmettiniz';

  @override
  String get quranFinishedDetail => 'Sıradaki okumanız şimdi başlıyor.';

  @override
  String get toYourRight => 'sağınızda';

  @override
  String get toYourLeft => 'solunuzda';

  @override
  String get backToTop => 'Başa dön';

  @override
  String get returnToVerse => 'Geri dön';

  @override
  String get gregorian => 'Miladi';

  @override
  String get hijri => 'Hicri';

  @override
  String get monthTitle => 'Aylık vakitler';

  @override
  String get downloadTimes => 'Namaz vakitlerini indir';

  @override
  String get ownPeriod => 'Başka bir dönem';

  @override
  String get filePdf => 'Yazdırmak için PDF';

  @override
  String get fileCalendar => 'Takvim uygulaması';

  @override
  String get fileCalendarHint =>
      'Her namazı takviminize ekler. Burada yeri veya yöntemi değiştirirseniz kayıtlar değişmez.';

  @override
  String get importHint =>
      'Bu telefondaki ayar, alarm, yer imi ve ilerlemenin yerini alır.';

  @override
  String get prayerTimes => 'Namaz vakitleri';

  @override
  String get saveAthkar => 'Bu zikirleri kaydet';

  @override
  String get saved => 'Kaydedilenler';

  @override
  String get share => 'Paylaş';

  @override
  String get asImage => 'Resim olarak paylaş veya kaydet';

  @override
  String get imageSquare => 'Kare';

  @override
  String get imagePortrait => 'Dikey';

  @override
  String get imageStory => 'Hikâye';

  @override
  String get translation => 'Çeviri';

  @override
  String get translationHint =>
      'İngilizce, Kur’an, zikirler ve sayaçtaki Arapça metnin altında.';

  @override
  String get translationByTap =>
      'Kesintisiz metinde okumak için bir ayete dokunun.';

  @override
  String get transliteration => 'Latin harfleriyle okunuş';

  @override
  String get reward => 'Fazilet';

  @override
  String get transliterationHint =>
      'Arapçanın Latin harfleriyle okunuşu; sayaç ile sabah, akşam ve namaz sonrası zikirler için.';

  @override
  String get belowArabic => 'Arapça metnin altında';

  @override
  String get sizeBelowArabic => 'Arapça metnin altındaki yazının boyutu';

  @override
  String get rewardHint => 'Hadiste vadedilen, ya da hadisle ilgili bir not.';

  @override
  String get meaningAndTafsir => 'Meal ve tefsir';

  @override
  String get textColor => 'Metin rengi';

  @override
  String get alignLeft => 'Sola hizala';

  @override
  String get alignCenter => 'Ortala';

  @override
  String get alignRight => 'Sağa hizala';

  @override
  String get fileFailed => 'Olmadı. Telefon dolu olabilir.';

  @override
  String get gradeSahih => 'Sahih (güvenilir)';

  @override
  String get gradeHasan => 'Hasen (iyi)';

  @override
  String get companionWords => 'Bir sahabinin sözü';

  @override
  String get openSource => 'Kaynağı tarayıcıda aç';

  @override
  String get noBrowser =>
      'Bu telefonda bağlantıyı açabilecek bir uygulama yok.';

  @override
  String get narratedIn => 'Nerede rivayet edildiği';

  @override
  String get suggestions => 'Öneriler';

  @override
  String get topicDaily => 'Günlük hayat';

  @override
  String get topicFood => 'Yemek ve oruç';

  @override
  String get topicHajj => 'Hac ve kurban';

  @override
  String get topicHardship => 'Sıkıntı ve korunma';

  @override
  String get topicIllness => 'Hastalık ve ölüm';

  @override
  String get topicPeople => 'İnsanlar ve meclisler';

  @override
  String get topicPraise => 'İstiğfar ve hamd';

  @override
  String get topicPrayer => 'Namaz ve cami';

  @override
  String get topicSleep => 'Uyku ve uyanma';

  @override
  String get topicTravel => 'Yolculuk';

  @override
  String get topicWeather => 'Hava ve hilal';

  @override
  String get unsaveAthkar => 'Kaydedilenlerden kaldır';

  @override
  String untilNext(String prayer) {
    return '$prayer vaktine kadar';
  }

  @override
  String get widgetNextHint => 'Sıradaki namaz, vakti ve kalan süre.';

  @override
  String get widgetDay => 'Bugünün namazları';

  @override
  String get widgetDayHint => 'Beş vaktin saatleri, sıradaki vurgulanır.';

  @override
  String get timesNeedUpdate => 'Vakitler güncellenmeli';

  @override
  String get tapToOpen => 'Ascend’i açmak için dokunun';

  @override
  String get chooseCity => 'Şehrinizi seçin';

  @override
  String get deleteAlarm => 'Alarmı sil';

  @override
  String get sortAlarms => 'Alarmları sırala';

  @override
  String get sortNextRing => 'İlk çalacak';

  @override
  String get sortTimeOfDay => 'Günün saati';

  @override
  String get sortName => 'Ad';

  @override
  String get sortAdded => 'Eklenme tarihi';

  @override
  String get soonestFirst => 'Önce en yakın';

  @override
  String get latestFirst => 'Önce en geç';

  @override
  String get earliestFirst => 'Önce en erken';

  @override
  String get nameUp => 'A’dan Z’ye';

  @override
  String get nameDown => 'Z’den A’ya';

  @override
  String get oldestFirst => 'Önce en eski';

  @override
  String get newestFirst => 'Önce en yeni';

  @override
  String get testAlarm => 'Alarmı dene';

  @override
  String get testAlarmHint =>
      'Yukarıdaki ses ve seçeneklerle, tıpkı alarmların gibi bir kez çalar. Kendi alarmların değişmez. Kilit ekranını görmek için telefonu kilitle.';

  @override
  String get testDelay => 'Çalma süresi';

  @override
  String get startTest => 'Denemeyi başlat';

  @override
  String get cancelTest => 'Denemeyi iptal et';

  @override
  String get alarmProblems => 'Alarmı engelleyebilecekler';

  @override
  String get noAlarmProblems => 'Alarmı engelleyecek bir şey bulunamadı.';

  @override
  String get alarmVolumeLow => 'Alarm sesi en düşükte';

  @override
  String get alarmVolumeLowWhy =>
      'Alarmı duymayabilirsin. Telefonun ses ayarlarından yükselt.';

  @override
  String get alarmsSilenced => 'Rahatsız Etmeyin alarmları engelliyor';

  @override
  String get alarmsSilencedWhy =>
      'Bu şekilde açıkken alarmlar sessiz kalır. Ayarlarında alarmlara izin ver.';

  @override
  String get alarmScreenBlocked => 'Alarm bildirimleri kısıtlanmış';

  @override
  String get alarmScreenBlockedWhy =>
      'Çalan alarm kilit ekranında görünmeyebilir.';

  @override
  String get sharedWithMorning => 'Sabah zikirlerinizde de sayılır.';

  @override
  String get compassName => 'Pusula';

  @override
  String metersShort(String number) {
    return '$number m';
  }

  @override
  String kilometersShort(String number) {
    return '$number km';
  }

  @override
  String get qiblaTooClose => 'Kâbe’ye çok yakın: yön bundan belirlenemez.';

  @override
  String fastNext(String date) {
    return 'Sonraki oruç: $date';
  }

  @override
  String get fastNone => 'Planlanmış gün yok';

  @override
  String get repeatYearly => 'Yıllık';

  @override
  String get fastDawud => 'Davud orucu';

  @override
  String get fastDawudHint => 'Bir gün oruç, ertesi gün değil';

  @override
  String get fastWhiteDaysHint => 'Hicri ayın 13, 14 ve 15’i';

  @override
  String get fastShawwal => 'Şevval’in altı günü';

  @override
  String get fastShawwalHint =>
      'Ayın 2’sinden 7’sine kadar planlanır. Aşağıda değiştirebilirsiniz.';

  @override
  String get fastAshura => 'Aşure ve bir gün öncesi';

  @override
  String get fastDayByDay => 'Gün gün';

  @override
  String get fastDayByDayHint =>
      'Planınız işaretli. Eklemek veya çıkarmak için bir güne dokunun.';

  @override
  String get fastUndoDays => 'Tek gün değişikliklerini geri al';

  @override
  String get fastFridayHint =>
      'Cuma, bir önceki veya sonraki günle birlikte tutulur.';

  @override
  String get noFastingDay => 'Bu gün oruç tutulmaz';

  @override
  String get fastBeforeRamadanHint =>
      'Ramazan’dan bir iki gün önce oruç tutulmaz; o gün oruç tutmayı alışkanlık edinen hariç.';

  @override
  String get fastEveryDayHint =>
      'Her gün oruç tutmak hoş görülmez. En faziletli oruç gün aşırı tutulandır.';

  @override
  String get fastArafahHint => 'Hacda olmayanlar için';

  @override
  String get sunset => 'Gün batımı';

  @override
  String get sunHighest => 'Güneş tepedeyken';

  @override
  String get afterFajrPrayer => 'Sabah namazından sonra';

  @override
  String get afterAsrPrayer => 'İkindi namazından sonra';

  @override
  String get forbiddenTimes => 'Kerahat vakitleri';

  @override
  String noVoluntaryUntil(String time) {
    return 'Saat $time olana kadar nafile namaz kılınmaz';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return '$prayer sonrası $time olana kadar nafile yok';
  }

  @override
  String get forbiddenTimesHint =>
      'Bu, nafile namazlar içindir. Âlimlerin çoğuna göre geciken farz namaz bu vakitlerde de kılınır. Tahiyyetü’l-mescid gibi sebebe bağlı namazlarda görüş ayrılığı vardır.';

  @override
  String get forbiddenMinutesHint =>
      'Gün doğumu, öğle ve gün batımı dakikaları tahminîdir.';

  @override
  String get whichPrayersAllowed => 'Hangi namazlar kılınabilir?';

  @override
  String get isAllowed => 'Kılınır';

  @override
  String get isNotAllowed => 'Kılınmaz';

  @override
  String get notAtThreeTimes =>
      'Güneş doğarken, tepedeyken ve batarken kılınmaz';

  @override
  String get allFourSchools => 'Dört mezhep';

  @override
  String get schoolsButHanafi => 'Maliki, Şafii ve Hanbeli mezhepleri';

  @override
  String get schoolHanafi => 'Hanefi mezhebi';

  @override
  String get schoolsButShafii => 'Hanefi, Maliki ve Hanbeli mezhepleri';

  @override
  String get shafiiAndOthers =>
      'Şafii mezhebi; İbn Teymiyye, İbnü’l-Kayyim, İbn Baz ve İbn Useymin de bu görüştedir';

  @override
  String get todaysAsr => 'Bugünün ikindisi, güneş batarken bile';

  @override
  String get todaysAsrNote =>
      'Güneş batmadan bir rekâtına yetişen ikindiye yetişmiştir. O vakte kadar geciktirmeyin.';

  @override
  String get funeralAfterFajrAsr => 'Sabah ve ikindiden sonra cenaze namazı';

  @override
  String get funeralNote =>
      'Güneş doğarken, tepedeyken ve batarken mezhepler farklı görüştedir.';

  @override
  String get missedPrayer => 'Kaçırılmış farz namaz';

  @override
  String get missedPrayerNote => 'Bir namazı unutan, hatırlayınca kılar.';

  @override
  String get prayerWithReason => 'Sebebi olan nafile namaz';

  @override
  String get prayerWithReasonNote =>
      'Camiye girince kılınan iki rekât veya tutulma namazı gibi.';

  @override
  String get otherVoluntary => 'Diğer nafile namazlar';

  @override
  String get otherVoluntaryNote => 'Bu vakitlerden önce veya sonra kılın.';

  @override
  String get forbiddenExceptions => 'İstisnalar';

  @override
  String get middayMaliki =>
      'Maliki mezhebinde güneşin tepede olduğu vakit yasak vakit değildir. Şafii mezhebinde cuma günleri değildir.';

  @override
  String get meccaExceptions =>
      'Mekke’de Şafii mezhebi her vakit namaza izin verir. Hanbeli mezhebi tavaftan sonraki iki rekâta izin verir.';

  @override
  String get whyForbidden => 'Neden bu vakitler?';

  @override
  String get whyForbiddenText =>
      'Güneş doğarken ve batarken ona tapanlar secde eder. Tam tepedeyken Cehennem kızıştırılır. Peygamber ﷺ böyle açıkladı.';

  @override
  String get forbiddenSummaryNote =>
      'Kuveyt Fıkıh Ansiklopedisi (7. cilt) ile dorar.net fıkıh ansiklopedisinin kısa bir özeti. Bu sayfayı hiçbir âlim incelemedi. Mezhebinize uyun veya bilen birine sorun.';

  @override
  String exportedWithout(String names) {
    return 'Yedek kaydedildi. Eklenemeyecek kadar büyük: $names';
  }

  @override
  String get month => 'Ay';

  @override
  String hijriDays(String days, String month) {
    return '$days $month';
  }

  @override
  String get yearDayHint => 'Bu ayda o günün olmadığı yıllar atlanır.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get settingsLostTitle => 'Bazı ayarlar bozulmuştu';

  @override
  String get settingsLostBody =>
      'Okunamadılar ve varsayılan değerlerine döndüler. Alarmlarınıza, yer işaretlerinize ve okuma ilerlemenize dokunulmadı. Lütfen şehrinizi ve hatırlatmalarınızı kontrol edin.';

  @override
  String get damagedAlarms =>
      'Kayıtlı bazı alarmlar bozuk ve çalmayacak. Onları silip yeniden kurun.';

  @override
  String get deleteDamagedAlarms => 'Bozuk alarmları sil';

  @override
  String get alarmsNotLoaded =>
      'Alarmlarınız yüklenemedi. Ascend’i kapatıp yeniden açın.';

  @override
  String get planFailed => 'Hatırlatmalar ve alarmlar güncellenemedi';

  @override
  String get planFailedHint =>
      'Önceden kurulmuş olanlar yine çalar. Tekrar denemek için dokunun.';

  @override
  String get errorLog => 'Hata kaydını paylaş';

  @override
  String get errorLogHint =>
      'Bir sorunu bulmaya yardımcı olur. Siz paylaşana kadar bu telefonda kalır.';

  @override
  String get startFailed => 'Ascend başlatılamadı';

  @override
  String get startFailedHint =>
      'Hiçbir şey silinmedi. Tekrar deneyin veya telefonunuzu yeniden başlatın.';

  @override
  String get exportFailed => 'Yedek kaydedilemedi.';

  @override
  String get soundFailed =>
      'Bu dosya eklenemedi. Başka bir ses dosyası deneyin.';

  @override
  String deleteSound(String name) {
    return '$name silinsin mi?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Onu kullanan hatırlatmalar ve alarmlar bunun yerine “$sound” sesini çalar.';
  }

  @override
  String get deleteLabel => 'Sil';

  @override
  String get remindersAreOff => 'Hatırlatmalar kapalı';

  @override
  String get turnOn => 'Aç';

  @override
  String get bellOneDay =>
      'Yalnızca bu gün için. Sonra ayarların yeniden geçerli olur.';

  @override
  String get restore => 'Geri yükle';

  @override
  String backupFrom(String date) {
    return 'Bu yedeğin tarihi: $date.';
  }

  @override
  String get undoForDays => 'Bunu 7 gün boyunca buradan geri alabilirsin.';

  @override
  String get resetConfirm =>
      'Oruç planın, vakit düzeltmeleri, kamet vakitleri, hatırlatmalar, uygulamanın görünümü ve diğer tüm ayarlar varsayılana döner. Konumun, dilin, alarmların, yer imlerin, okuma ilerlemen ve sayıların kalır.';

  @override
  String get undoReplace => 'Geri yüklemeyi veya sıfırlamayı geri al';

  @override
  String backFrom(String date) {
    return 'Her şey $date tarihindeki hâline döner.';
  }

  @override
  String get undone => 'Her şey eski hâline döndü';

  @override
  String get backupPrivate =>
      'Dosyaya sahip olan herkes onu okuyabilir, konumun da dahil.';

  @override
  String get notSaved => 'Kaydedilmedi';

  @override
  String get keepEditing => 'Düzenlemeye devam et';

  @override
  String get notLoaded => 'Bu yüklenemedi.';

  @override
  String get timeZoneUnknown => 'Listeden bir saat dilimi seç.';

  @override
  String get startAgainHint => 'Bu zikirlerin tüm sayıları sıfırlanır.';

  @override
  String get wrongAnswer => 'Doğru değil. Tekrar dene.';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorOlive => 'Zeytin yeşili';

  @override
  String get ownColor => 'Özel renk';

  @override
  String get ownPicture => 'Özel resim';

  @override
  String get pictureFailed => 'Bu resim açılamadı. Başka bir tane deneyin.';

  @override
  String get accentShades =>
      'Uygulama açık ve koyu tonlarını bu renkten üretir, böylece metin kolay okunur.';

  @override
  String get colorTeal => 'Turkuaz';

  @override
  String get colorPink => 'Pembe';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorBrown => 'Kahverengi';

  @override
  String compassOffBy(String degrees) {
    return 'Yaklaşık yön: $degrees° sapabilir.';
  }

  @override
  String get qiblaAhead => 'Kıble aşağı yukarı önünüzde.';

  @override
  String searchLimited(String count) {
    return 'Yalnızca ilk $count ayet gösteriliyor. Daraltmak için bir kelime ekle.';
  }

  @override
  String get fastDaysUndone => 'Tek günlük değişiklikler kaldırıldı';

  @override
  String get settingsReset => 'Ayarlar varsayılana döndü';

  @override
  String get resetPage => 'Bu sayfayı sıfırla';

  @override
  String get pageReset => 'Bu sayfa varsayılana döndü';

  @override
  String get remindersOnHint =>
      'Namazlar, zikirler, oruç ve diğer vakitler için.';

  @override
  String get remindersOffHint =>
      'Hiçbir hatırlatma gelmez. Alarmlar yine çalar, geri sayım da kalır.';

  @override
  String offsetBefore(String offset) {
    return '$offset önce';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset sonra';
  }

  @override
  String get silentHint => 'Ses ve titreşim olmadan gelir.';

  @override
  String get soundHint =>
      'Telefonunuz sessizdeyken veya Rahatsız Etmeyin açıkken ses çıkarmaz.';

  @override
  String get adhanHint =>
      'Namaz vaktinde kaydınızın tamamını çalar. Bildirimden durdurabilirsiniz.';

  @override
  String get addAdhanHint =>
      'Ezanı duymak için Ses bölümünden kendi kaydınızı ekleyin.';

  @override
  String get ownSoundsHint =>
      'Ezan ve eklediğiniz diğer sesler için. %100, telefonunuzun zil sesi kadar yüksektir.';

  @override
  String get timeLeftHint => 'Kapalıyken yalnızca namaz vakti görünür.';

  @override
  String get expandHint => 'Görmek için bildirimi aşağı kaydırın.';

  @override
  String get removeAfterHint =>
      'Önceden gelen hatırlatmalar vakit girince de kaybolur.';

  @override
  String changeTo(String mode) {
    return 'Şuna değiştir: $mode';
  }

  @override
  String get methodHint =>
      'En çok imsak ve yatsıyı değiştirir. Caminizin kullandığını seçin.';

  @override
  String get madhabHint =>
      'Mezhepler ikindinin başlangıcında farklıdır. Hanefî’de daha geçtir.';

  @override
  String get shortNightsHint =>
      'Ekvatordan uzak yerlerde önemlidir; yazın hava tam kararmayabilir.';

  @override
  String get adjustmentsHint =>
      'Her zaman birkaç dakika erken veya geç olan bir cami için. Hatırlatmalar ve alarmlar da kayar.';

  @override
  String get gpsHint => 'Konumunuz bu telefonda kalır.';

  @override
  String get travelOnHint =>
      'Ascend’i başka bir yerde açtığınızda vakitler kendiliğinden değişir.';

  @override
  String get travelNeedsGps => '“Konumumu kullan”a dokunduktan sonra çalışır.';

  @override
  String zoneOf(String city) {
    return '$city saati';
  }

  @override
  String get coordinatesHint =>
      'Listede olmayan yerler için. Güney ve batı eksi değerdir.';

  @override
  String get alarmDefaultsShared =>
      'Ses düzeyi ve hafif başlangıç tüm alarmlar için geçerlidir.';

  @override
  String get volumeRampHint =>
      'Alarm tam sesle başlamak yerine bu süre içinde yükselir.';

  @override
  String get challengeHint =>
      'Yarı uykuluyken daha zordur. Ertelemek için gerekmez.';

  @override
  String get anchorHint => 'Günden güne bu vakitle birlikte değişir.';

  @override
  String get labelHint => 'Alarm çalarken gösterilir.';

  @override
  String get noSnoozeHint => 'Alarmda erteleme düğmesi olmaz.';

  @override
  String get snoozeLimitHint =>
      '10 dakika boyunca kimsenin durdurmadığı alarm, bu hak bitene kadar kendini erteler.';

  @override
  String get hijriMonthsHint => 'Hicri takvim ayarlarınıza uyar.';

  @override
  String get widgetLook => 'Her iki araç takımının görünümü';

  @override
  String opacityHint(String percent) {
    return '$percent iken duvar kâğıdınız arkadan görünür.';
  }

  @override
  String get morningEndsHint =>
      'Ana sayfa sabah zikirlerini imsaktan o vakte kadar sunar.';

  @override
  String get eveningHint =>
      'Ana sayfa akşam zikirlerini bu vakitler arasında sunar.';

  @override
  String arrivesAfter(String prayer) {
    return '$prayer sonrasında gelir.';
  }

  @override
  String get tapOpensAthkar => 'Dokununca zikirler açılır.';

  @override
  String get athkarSoundHint =>
      'Ses ve titreşim, bildirim ayarlarındaki “Tüm namazlar” ile aynıdır.';

  @override
  String get dailyResetOffHint =>
      'Sayılar siz “Baştan başla”yı seçene kadar kalır. Zikir sayacı yine imsakta sıfırlanır.';

  @override
  String get counterSettings => 'Sayaç ayarları';

  @override
  String get keepAwakeHint => 'Daha çok pil harcar.';

  @override
  String get goToPageOrJuz => 'Bir sayfaya veya cüze git';

  @override
  String get languageHint => 'Uygulama, bildirimler ve araç takımları için.';

  @override
  String showsTime(String time) {
    return '$time olarak gösterir.';
  }

  @override
  String get firstWeekdayHint => 'Takvimler ve gün listeleri için.';

  @override
  String get thicknessHint =>
      'Zikirlerin ve Kur’an’ın çubukları ve halkaları için.';

  @override
  String get animationSpeedHint =>
      'Yüksek değer daha hızlıdır. Telefonunuz hareketi azaltıyorsa animasyon olmaz.';

  @override
  String get calendarSystemHint => 'Aralarında bir iki gün fark olabilir.';

  @override
  String get rescheduleHint =>
      'Bir şey gelmediyse bunu deneyin. Ayarlarınız olduğu gibi kalır.';

  @override
  String get nothingReplaced =>
      'Geri dönüş kaydedilemediği için hiçbir şey değiştirilmedi. Biraz yer açıp yeniden deneyin.';

  @override
  String get undoFailed => 'Bu geri alınamadı.';

  @override
  String get qiblaNeedsPlace => 'Kıbleyi görmek için konumunuzu seçin.';

  @override
  String get satellites => 'Uydular';

  @override
  String get satellitesSearching => 'Aranıyor';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return '$distance içinde · $inView uydudan $used tanesi kullanılıyor';
  }

  @override
  String satellitesWithin(String distance) {
    return '$distance içinde. Bu telefon kaç uydu kullandığını bildirmez.';
  }

  @override
  String satellitesInView(String inView) {
    return 'Görünen: $inView. En iyi dışarıda veya pencere yanında çalışır.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Son konumdan bu yana geçen süre: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Onlar olmadan kıble burada $degrees° kadar sapabilir.';
  }

  @override
  String get satellitesNotAllowed =>
      'Uyduları kullanmak için tam konumunuza izin verin. Bu telefonda kalır.';

  @override
  String get satellitesOff => 'Bu telefonda konum kapalı. Açmak için dokunun.';

  @override
  String get satellitesUnavailable =>
      'Bu telefon uydu sinyali alamıyor. Seçtiğiniz yer kullanılıyor.';

  @override
  String get memorize => 'Ezberle';

  @override
  String get memorizeIntro =>
      'Birkaç ayet ezberleyin; Ascend onları siz unutmadan geri getirir.';

  @override
  String get memorizeTeacher =>
      'Ascend sizi duyamaz. Telaffuzu bir hocadan öğrenin.';

  @override
  String get memorizeChoose => 'Ne ezberleyeceğinizi seçin';

  @override
  String get memorizeNone => 'Kısa bir sureyle başlayın';

  @override
  String ofVerses(String count, String total) {
    return '$total ayetten $count';
  }

  @override
  String get addVerses => 'Ayet ekle';

  @override
  String get someVerses => 'Ayetler';

  @override
  String get fromVerse => 'Başlangıç ayeti';

  @override
  String get toVerse => 'Bitiş ayeti';

  @override
  String get knowAlready => 'Bunları zaten biliyorum';

  @override
  String knowAlreadyHint(int count) {
    return 'Önümüzdeki $count gün içinde tekrar için gelirler.';
  }

  @override
  String get memorizeFromHere => 'Buradan itibaren ezberle';

  @override
  String get alreadyOnList => 'Bu ayetler zaten listenizde.';

  @override
  String versesAdded(String place) {
    return '$place listenizde';
  }

  @override
  String get stopReviewing => 'Tekrarı bırak';

  @override
  String stopReviewingAsk(String place) {
    return '$place tekrarı bırakılsın mı? İlerlemesi silinir.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place artık tekrar edilmiyor';
  }

  @override
  String get learnRead => 'Ayeti birkaç kez okuyun, mümkünse sesli.';

  @override
  String get learnEveryOther =>
      'Her ikinci kelime kapalı. Ayetin tamamını söyleyin.';

  @override
  String get learnFirstWord => 'Yalnızca ilk kelime görünüyor.';

  @override
  String get learnMemory => 'Şimdi ezberden.';

  @override
  String get learnJoined => 'Şimdi önceki ayetle birlikte.';

  @override
  String get nextStep => 'İleri';

  @override
  String get again => 'Tekrar';

  @override
  String get skip => 'Atla';

  @override
  String get sayThenUncover => 'Ayeti söyleyin, sonra açın.';

  @override
  String get showNextWord => 'Sonraki kelimeyi göster';

  @override
  String get showVerse => 'Ayeti göster';

  @override
  String get howDidItGo => 'Nasıl geçti?';

  @override
  String get neededHelp => 'Yardım gerekti';

  @override
  String get hesitated => 'Duraksadım';

  @override
  String get knewIt => 'Biliyordum';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra geri gelir',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Yarın geri gelir';

  @override
  String verseOf(String count, String total) {
    return 'Ayet $count / $total';
  }

  @override
  String get answersSaved => 'Şu ana kadarki yanıtlarınız kaydedildi.';

  @override
  String get coveredWord => 'Kapalı kelime';

  @override
  String coveredVerse(String verse) {
    return 'Ayet $verse, kapalı';
  }

  @override
  String get doneForToday => 'Bugünlük tamam';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayet tekrar edildi',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayet ezberlendi',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sıradaki: $place, $count gün sonra',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'Sıradaki: $place, yarın';
  }

  @override
  String surahFirm(String surah) {
    return '$surah sağlam';
  }

  @override
  String get close => 'Kapat';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayeti tekrar et',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni ayet ezberle',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue =>
      'Bugün tekrar yok. Yeni bir şey ezberleyebilirsiniz.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yarın $count ayet var.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yaklaşık $count dakika',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Başlanmadı';

  @override
  String get hifzLearning => 'Ezberleniyor';

  @override
  String get hifzNeedsReview => 'Tekrar gerekiyor';

  @override
  String get hifzFirm => 'Sağlam';

  @override
  String get hifzFirmMeaning =>
      'Sağlam: her ayet iki hafta boyunca aklınızda kaldı.';

  @override
  String get timePerDay => 'Günlük süre';

  @override
  String get timePerDayHint =>
      'Tekrarlar bu süreyi doldurduğunda yeni ayetler bekler.';

  @override
  String reviewEvery(int count) {
    return 'Her şeyi en az $count günde bir tekrar et';
  }

  @override
  String get helpedBefore =>
      'Altı çizili kelimelerde daha önce yardım gerekti.';

  @override
  String get hadithAscend =>
      'Kur’an ehline şöyle denilecek: “Oku ve yüksel; dünyada ağır ağır okuduğun gibi oku.”';

  @override
  String get hadithAscendSource => 'Tirmizî 2914';

  @override
  String get hadithConstant =>
      'Allah’a en sevimli gelen ameller, az da olsa en devamlı olanlarıdır.';

  @override
  String get hadithConstantSource => 'Buhârî 6464';

  @override
  String get hadithKeepGoing =>
      'Kur’an’ı sürekli tekrar edin. Canım elinde olana yemin ederim ki o, develerin bağlarından kurtulmasından daha hızlı kaçar.';

  @override
  String get hadithKeepGoingSource => 'Buhârî 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'Okuduklarınız, ezberledikleriniz ve zikirleriniz';

  @override
  String get zadMeaning =>
      'Zad, yolculuk azığı demektir. Kur’an, azığın en hayırlısının takva olduğunu söyler (Bakara 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayet oku',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Bir tur zikir veya günlük zikirleriniz';

  @override
  String get carryOn => 'Kaldığınız yerden devam edin.';

  @override
  String progressOf(String count, String total) {
    return '$count / $total';
  }

  @override
  String get yourSurahs => '114 sureniz';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'okunan ayet',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bilinen ayet',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'Son 5 hafta';

  @override
  String get restDayHint =>
      'Haftada bir kaçırılan gün, art arda günlerinizi bozmaz.';

  @override
  String get showZad => 'Zad’ı göster';

  @override
  String get zadHidden => 'Her yerde gizli. İlerlemeniz korunur.';

  @override
  String get dhikrThird => 'Üçüncü adım olarak zikir';

  @override
  String stepsDoneToday(String done, String total) {
    return 'Bugün $total adımdan $done tamamlandı';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Ana sayfada göster';

  @override
  String get showOnHomeHint => 'Bugünkü tamamlanınca satır kaybolur.';

  @override
  String get pause => 'Ara ver';

  @override
  String get pauseHint =>
      'Tekrarlar bekler ve hatırlatma gelmez. Günleriniz kalır.';

  @override
  String get pauseOpen => 'Ben devam edene kadar';

  @override
  String get pauseUntilDate => 'Bir tarihe kadar';

  @override
  String get paused => 'Ara verildi. Günleriniz olduğu gibi kalır.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tekrar hoş geldiniz. Bugün $count ayetle başlıyor.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Kul hastalandığında veya yolculuğa çıktığında, evinde ve sağlıklıyken yaptıklarının benzeri ona yazılır.';

  @override
  String get hadithAwaySource => 'Buhârî 2996';

  @override
  String get remindMe => 'Bana hatırlat';

  @override
  String get remindAfterPrayer => 'Bir namazdan sonra';

  @override
  String get remindAtTime => 'Belirli bir saatte';

  @override
  String get remindOnce => 'Günde en fazla bir kez, bitirdiyseniz hiç gelmez.';

  @override
  String get remindQuiet =>
      'Bu, sessiz saatlerinize denk geliyor, bu yüzden hatırlatma gelmez.';

  @override
  String dueForReview(String place) {
    return '$place için tekrar zamanı';
  }

  @override
  String readyToLearn(String place) {
    return '$place ezberlenmeye hazır';
  }

  @override
  String get narrated => 'Rivayet edilmiş';

  @override
  String get yourOwnGoal => 'Kendi hedefiniz';

  @override
  String get challengeKahf => 'Kehf’ten on ayet';

  @override
  String get challengeKahfTask => 'İlk on ayeti ezberleyin.';

  @override
  String get challengeBaqara => 'Bakara’nın sonu';

  @override
  String get challengeBaqaraTask => 'Son iki ayeti ezberleyin.';

  @override
  String get challengeMulk => 'Mülk';

  @override
  String get challengeMulkTask => '30 ayetini, günde bir ayet ezberleyin.';

  @override
  String get challengeJuzAmma => 'Amme cüzü';

  @override
  String get challengeJuzAmmaTask =>
      '37 suresini dilediğiniz kadar yavaş ezberleyin.';

  @override
  String get challengeMonth => 'Bir ayda Kur’an';

  @override
  String get challengeMonthTask => 'Günde yaklaşık 20 sayfa.';

  @override
  String get challengeRamadan => 'Ramazanda Kur’an';

  @override
  String get challengeRamadanTask => 'Bu ay baştan sona okuyun.';

  @override
  String get challengeSteady => 'Az ama devamlı';

  @override
  String get challengeSteadyTask => '30 gün boyunca bir adım.';

  @override
  String get challengeFirm => 'Yeniden sağlam';

  @override
  String get challengeFirmTask => 'Tekrar isteyen her şeyi tekrar edin.';

  @override
  String get challengeMornings => 'Bir haftalık sabah zikri';

  @override
  String get challengeMorningsTask => '7 gün sabah zikirleriniz.';

  @override
  String get challengeLengthHint =>
      'Gün sayısı bir öneridir. Değiştirebilirsiniz.';

  @override
  String get stopChallenge => 'Hedef görevini bitir';

  @override
  String challengeProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get challengeOver => 'Günler bitti, yaptıklarınız duruyor. Devam mı?';

  @override
  String get carryOnButton => 'Devam et';

  @override
  String get finishHere => 'Burada bitir';

  @override
  String challengeComplete(String name) {
    return 'Hedef görevi tamamlandı: $name';
  }

  @override
  String get inviteToChallenge => 'Birini bu hedef görevine davet edin';

  @override
  String inviteMessage(String name, String link) {
    return '$name, Ascend’de: $link';
  }

  @override
  String get inviteHint => 'Bağlantıda yalnızca hedef görevinin adı bulunur.';

  @override
  String get unknownChallenge =>
      'Bu hedef görevi Ascend sürümünüzde yok. Güncelleme işe yarayabilir.';

  @override
  String get milestones => 'Kilometre taşları';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sure ezberde',
      one: 'Ezberlenen ilk sure',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Amme cüzü ezberde';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cüz ezberde',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Kur’an’ın tamamı ezberde';

  @override
  String get milestoneTeacher => 'Bunu onaylayabilecek bir hocaya okuyun.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kur’an’ı $count kez hatmettiniz',
      one: 'Kur’an’ı hatmettiniz',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'İlki, ilk surenizle gelir.';

  @override
  String get hadithLastTwo =>
      'Kim bir gecede Bakara sûresinin son iki âyetini okursa, bunlar ona yeter.';

  @override
  String get hadithLastTwoSource => 'Buhârî 5009, Müslim 807';

  @override
  String get hadithKahf =>
      'Kim Kehf sûresinin başından on âyet ezberlerse Deccâl’den korunur.';

  @override
  String get hadithKahfSource => 'Müslim 809';

  @override
  String get hadithMulk =>
      'Kur’an’da otuz âyetlik bir sûre, bir adama bağışlanıncaya kadar şefaat etti. O, Mülk sûresidir.';

  @override
  String get hadithMulkSource => 'Tirmizî 2891';

  @override
  String get hadithMonth =>
      'Peygamber ﷺ Abdullah b. Amr’a Kur’an’ı bir ayda okumasını söyledi. O, daha fazlasına gücü yettiğini söyleyince, yedi günde okumasını, daha azına inmemesini söyledi.';

  @override
  String get hadithMonthSource => 'Buhârî 5054';

  @override
  String get hadithRamadan =>
      'Cibrîl, Ramazanın her gecesinde Peygamber ﷺ ile buluşur, onunla Kur’an’ı karşılıklı okurdu.';

  @override
  String get hadithRamadanSource => 'Buhârî 1902, Müslim 2308';

  @override
  String get challengeLength => 'Süre';

  @override
  String get challengeRamadanLater => 'Ramazanda başlatılabilir.';

  @override
  String get challengeNothingToReview => 'Şu anda tekrar isteyen bir şey yok.';

  @override
  String get editAlarm => 'Alarmı düzenle';

  @override
  String get wakeForFajr => 'Sabah namazına uyanmak ister misiniz?';

  @override
  String get wakeForFajrReason =>
      'Alarm, siz durdurana kadar çalar. Ana sayfadaki ziller yalnızca bildirim gönderir.';

  @override
  String get wakeForFajrHint =>
      'Daha sonra “Alarmlar” bölümünden değiştirebilirsiniz.';

  @override
  String get countAnywhere => 'Saymak için herhangi bir yere dokunun.';

  @override
  String get done => 'Bitti';

  @override
  String get showNames => 'Adları göster';

  @override
  String get showStars => 'Yıldızları göster';

  @override
  String get on => 'Açık';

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
  String get onTime => 'Tam vaktinde';

  @override
  String get more => 'Daha fazla';

  @override
  String get chooseDays => 'Gün seç';

  @override
  String get wholeMonth => 'Bütün ay';

  @override
  String get firstTenDays => 'İlk 10 gün';

  @override
  String get lastTenDays => 'Son 10 gün';

  @override
  String firstTenDaysOf(String month) {
    return '$month ayının ilk 10 günü';
  }

  @override
  String lastTenDaysOf(String month) {
    return '$month ayının son 10 günü';
  }

  @override
  String get arrangeHome => 'Ana sayfayı düzenle';

  @override
  String get arrangeHomeHint =>
      'Ana sayfadaki bir kartı taşımak için basılı tutun.';

  @override
  String hideCard(String name) {
    return 'Gizle: $name';
  }

  @override
  String get halfWidth => 'Yarım genişlik';

  @override
  String get fullWidth => 'Tam genişlik';

  @override
  String get hiddenCards => 'Gizli kartlar';
}
