// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Ascend';

  @override
  String get navPrayers => 'Orações';

  @override
  String get navQuran => 'Alcorão';

  @override
  String get navAthkar => 'Adhkar';

  @override
  String get navAlarms => 'Alarmes';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Nascer do sol';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get jumuah => 'Jumu’ah';

  @override
  String get midnight => 'Meia-noite';

  @override
  String get lastThird => 'Último terço da noite';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String hours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '$count hora',
    );
    return '$_temp0';
  }

  @override
  String seconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '$count segundo',
    );
    return '$_temp0';
  }

  @override
  String get nextLabel => 'Próxima:';

  @override
  String nextPrayerSpoken(String prayer, String duration, String time) {
    return '$prayer em $duration, às $time';
  }

  @override
  String atTimeOf(String name) {
    return 'Na hora: $name';
  }

  @override
  String beforeTime(String offset, String name) {
    return '$offset antes de $name';
  }

  @override
  String afterTime(String offset, String name) {
    return '$offset depois de $name';
  }

  @override
  String prayerNow(String prayer) {
    return 'É hora de $prayer';
  }

  @override
  String hijriDate(int day, String month, int year) {
    return '$day de $month de $year H';
  }

  @override
  String get hijriMonth1 => 'Muharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabi al-Awwal';

  @override
  String get hijriMonth4 => 'Rabi al-Thani';

  @override
  String get hijriMonth5 => 'Jumada al-Ula';

  @override
  String get hijriMonth6 => 'Jumada al-Akhirah';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Shaban';

  @override
  String get hijriMonth9 => 'Ramadã';

  @override
  String get hijriMonth10 => 'Shawwal';

  @override
  String get hijriMonth11 => 'Dhul-Qadah';

  @override
  String get hijriMonth12 => 'Dhul-Hijjah';

  @override
  String get eventNewYear => 'Ano Novo islâmico';

  @override
  String get eventAshura => 'Dia de Ashura';

  @override
  String get eventRamadan => 'Início do Ramadã';

  @override
  String get eventArafah => 'Dia de Arafah';

  @override
  String get eventEidFitr => 'Eid al-Fitr';

  @override
  String get eventEidAdha => 'Eid al-Adha';

  @override
  String get eventWhiteDay => 'Dia Branco';

  @override
  String get today => 'Hoje';

  @override
  String get day => 'Dia';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Próximo dia';

  @override
  String get previousMonth => 'Mês anterior';

  @override
  String get nextMonth => 'Próximo mês';

  @override
  String get monthTable => 'Ver o mês inteiro';

  @override
  String get wholeDay => 'Ver o dia inteiro';

  @override
  String get onlyPrayers => 'Só as orações';

  @override
  String get otherTimesHint =>
      'Nascer do sol, Duha, meia-noite e o último terço da noite, na página do dia inteiro.';

  @override
  String get allTimesInSky => 'Todos os horários no céu';

  @override
  String get allTimesInSkyHint =>
      'Nascer do sol, Duha, meia-noite e último terço no percurso do sol, no topo do início.';

  @override
  String get remindersStay => 'Os lembretes deles continuam a chegar';

  @override
  String get doneToday => 'Concluído hoje';

  @override
  String get calendar => 'Calendário';

  @override
  String get chooseLocation => 'Escolher localização';

  @override
  String get locationNeeded =>
      'Escolha sua localização para ver os horários de oração.';

  @override
  String get timesUnavailable =>
      'Não é possível calcular os horários deste dia aqui.';

  @override
  String untilTime(String time) {
    return 'Até $time';
  }

  @override
  String iqamaAt(String time) {
    return 'Iqama $time';
  }

  @override
  String movedTo(String place) {
    return 'Parece que você está em $place.';
  }

  @override
  String get update => 'Usar este lugar';

  @override
  String get qibla => 'Qibla';

  @override
  String degreesFromNorth(int degrees) {
    return '$degrees° a partir do norte';
  }

  @override
  String get noCompass =>
      'Este celular não tem leitura de bússola. Use o ângulo a partir do norte.';

  @override
  String get facingQibla => 'Você está voltado para a Qibla.';

  @override
  String get compassHint =>
      'Segure o celular na horizontal, longe de metais e ímãs.';

  @override
  String get newAlarm => 'Novo alarme';

  @override
  String get noAlarms =>
      'Defina um alarme em torno de uma oração, como 30 minutos antes de Fajr. Ele acompanha o horário da oração a cada dia.';

  @override
  String get alarmDeleted => 'Alarme excluído';

  @override
  String get undo => 'Desfazer';

  @override
  String get once => 'Uma vez';

  @override
  String get everyDay => 'Todos os dias';

  @override
  String get ringsOnce => 'Nenhum dia escolhido, então toca uma vez.';

  @override
  String nextRings(String date, String time) {
    return 'Próximos toques: $date, $time';
  }

  @override
  String get noNextRing => 'Escolha sua localização para ver quando toca.';

  @override
  String get anchor => 'Quando';

  @override
  String get before => 'Antes';

  @override
  String get after => 'Depois';

  @override
  String get offset => 'Quanto tempo';

  @override
  String get repeat => 'Repetir';

  @override
  String get label => 'Nome';

  @override
  String get vibrate => 'Vibrar';

  @override
  String get snooze => 'Soneca';

  @override
  String get dismiss => 'Dispensar';

  @override
  String get stop => 'Parar';

  @override
  String get snoozeLength => 'Duração da soneca';

  @override
  String get snoozeLimit => 'Sonecas permitidas';

  @override
  String get challenge => 'Desafio';

  @override
  String get challengeNone => 'Tocar em um botão';

  @override
  String get challengeShake => 'Agitar o celular';

  @override
  String get challengeMath => 'Resolver uma conta';

  @override
  String get challengeAndroidOnly =>
      'Os alarmes do iPhone sempre mostram o botão de parar do sistema, então isto vale só no Android.';

  @override
  String get shakeToDismiss => 'Agite o celular para dispensar';

  @override
  String get solveToDismiss => 'Resolva isto para dispensar';

  @override
  String get missedAlarm => 'Alarme perdido';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get choose => 'Usar este som';

  @override
  String get sound => 'Som';

  @override
  String get soundChime => 'Sino';

  @override
  String get soundSoft => 'Suave';

  @override
  String get soundDawn => 'Alvorada';

  @override
  String get pickAudio => 'Adicionar áudio deste aparelho';

  @override
  String get iosSoundLimit =>
      'O iPhone toca sons de notificação de até 30 segundos.';

  @override
  String increase(String label) {
    return 'Aumentar $label';
  }

  @override
  String decrease(String label) {
    return 'Diminuir $label';
  }

  @override
  String get morningAthkar => 'Adhkar da manhã';

  @override
  String get eveningAthkar => 'Adhkar da tarde';

  @override
  String get afterPrayerAthkar => 'Adhkar após a oração';

  @override
  String get athkarReminderBody => 'Toque para abrir o Ascend e ler.';

  @override
  String get searchAthkar => 'Buscar adhkar';

  @override
  String get allAthkar => 'Todos os adhkar';

  @override
  String get timeForThis => 'Agora é a hora destes';

  @override
  String get noResults => 'Nada encontrado';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get startAgain => 'Recomeçar';

  @override
  String get progress => 'Progresso';

  @override
  String get sessionDone => 'Tudo concluído. Que Allah aceite.';

  @override
  String get countRepetition => 'Contar uma repetição';

  @override
  String get searchQuran => 'Buscar suras e versículos';

  @override
  String get surahs => 'Suras';

  @override
  String get juz => 'Juz';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get meccan => 'Mequense';

  @override
  String get medinan => 'Medinense';

  @override
  String ayahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos',
      one: '$count versículo',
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
    return 'Página $number';
  }

  @override
  String get noBookmarks =>
      'Toque em um versículo durante a leitura para marcá-lo.';

  @override
  String get addBookmark => 'Adicionar marcador';

  @override
  String get removeBookmark => 'Remover marcador';

  @override
  String get searchSettings => 'Buscar ajustes';

  @override
  String get location => 'Localização';

  @override
  String get useGps => 'Usar minha localização';

  @override
  String get locating => 'Encontrando sua localização…';

  @override
  String get searchCity => 'Buscar uma cidade';

  @override
  String get coordinates => 'Coordenadas';

  @override
  String get enterCoordinates => 'Inserir coordenadas';

  @override
  String get useCoordinates => 'Usar estas coordenadas';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get timeZone => 'Fuso horário';

  @override
  String get invalidCoordinates =>
      'A latitude deve estar entre −90 e 90, e a longitude entre −180 e 180.';

  @override
  String get locationDenied =>
      'O Ascend está sem acesso à localização. Busque sua cidade ou permita o acesso nos ajustes.';

  @override
  String get locationOff =>
      'A localização está desligada neste celular. Ligue-a ou busque sua cidade.';

  @override
  String get locationFailed =>
      'Não foi possível encontrar sua localização. Tente ao ar livre ou busque sua cidade.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get autoUpdateLocation => 'Atualizar quando eu viajar';

  @override
  String get autoUpdateLocationHint =>
      'Quando você abre o Ascend em outro lugar, ele pergunta antes.';

  @override
  String get checkMethod =>
      'Você mudou de país. Confira o método de cálculo nos ajustes.';

  @override
  String get calculation => 'Método dos horários';

  @override
  String get method => 'Método';

  @override
  String get ownAngles => 'Ângulos próprios';

  @override
  String get ownAnglesHint =>
      'Quanto o sol está abaixo do horizonte. A sua mesquita pode dizer os ângulos dela.';

  @override
  String get fajrAngle => 'Ângulo do Fajr';

  @override
  String get ishaAngle => 'Ângulo do Isha';

  @override
  String get madhab => 'Horário de Asr';

  @override
  String get madhabShafi => 'Padrão (shafi’i, maliki, hanbali)';

  @override
  String get madhabHanafi => 'Hanafi (mais tarde)';

  @override
  String get highLatitude => 'Fajr e Isha em noites curtas';

  @override
  String get automatic => 'Automático (recomendado)';

  @override
  String get middleOfNight => 'Até a metade da noite';

  @override
  String get seventhOfNight => 'No primeiro e no último sétimo da noite';

  @override
  String get twilightAngle => 'Pelo ângulo do método';

  @override
  String get useSuggested => 'Usar o método habitual do meu país';

  @override
  String get adjustments => 'Ajustar horários (minutos)';

  @override
  String get iqama => 'Iqama';

  @override
  String get iqamaHint =>
      'Mostra a iqama da sua mesquita abaixo de cada oração na tela inicial, contada a partir do adhan. Não envia lembrete.';

  @override
  String sermonAt(String time) {
    return 'Sermão $time';
  }

  @override
  String get hasJumuah => 'Jumu’ah às sextas';

  @override
  String get hasJumuahHint =>
      'Às sextas, Jumu’ah toma o lugar de Dhuhr, com lembretes próprios. Desative se você reza Dhuhr em casa.';

  @override
  String get sermonFixed => 'Sermão em horário fixo';

  @override
  String get dhuhrFixed => 'Iqama de Dhuhr em horário fixo';

  @override
  String get fixedTime => 'Horário fixo';

  @override
  String get fixedTimeHint =>
      'Os lembretes de antes e depois contam a partir dele. O da hora da oração continua vindo quando Dhuhr começa.';

  @override
  String get dhuhrFixedHint =>
      'Não é usado nos dias em que Dhuhr começa mais tarde.';

  @override
  String get off => 'Desligado';

  @override
  String get display => 'Idioma e exibição';

  @override
  String get language => 'Idioma';

  @override
  String get clockFormat => 'Formato da hora';

  @override
  String get use12Hour => 'Relógio de 12 horas (AM/PM)';

  @override
  String get use24Hour => 'Relógio de 24 horas';

  @override
  String get arabicDigits => 'Algarismos arábico-índicos';

  @override
  String get firstWeekday => 'Primeiro dia da semana';

  @override
  String get appearance => 'Aparência';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Igual ao celular';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get pureBlack => 'Preto puro';

  @override
  String get pureBlackHint =>
      'Para o modo escuro. Pode economizar bateria em telas OLED.';

  @override
  String get dynamicColor => 'Cores do papel de parede';

  @override
  String get dynamicColorHint =>
      'Usa as cores do seu papel de parede em vez da cor de destaque abaixo.';

  @override
  String get accentColor => 'Cor de destaque';

  @override
  String get notifications => 'Notificações';

  @override
  String get allowReminders => 'Lembretes';

  @override
  String get persistentNotification => 'Notificação da contagem';

  @override
  String get persistentAndroidHint =>
      'Uma notificação discreta que fica com a próxima oração. Se você a remover, ela volta enquanto isto estiver ligado.';

  @override
  String get persistentIosHint =>
      'O iPhone não permite notificação permanente. O Ascend usa uma Atividade ao Vivo. O iOS a encerra após cerca de 8 horas e ela volta ao abrir o Ascend. Os widgets estão sempre atualizados.';

  @override
  String get showPersistent => 'Mostrar a próxima oração';

  @override
  String get showLiveActivity => 'Mostrar uma Atividade ao Vivo';

  @override
  String get showAllPrayers => 'Listar todas as orações ao expandir';

  @override
  String get showOnLockScreen => 'Mostrar na tela de bloqueio';

  @override
  String get reminders => 'Lembretes';

  @override
  String get defaultForAll => 'Todas as orações';

  @override
  String usesRuleOf(String name) {
    return 'Igual a “$name”';
  }

  @override
  String useRuleOf(String name) {
    return 'Usar as configurações de “$name”';
  }

  @override
  String get enabled => 'Lembrar-me';

  @override
  String get atTime => 'Na hora da oração';

  @override
  String get delivery => 'Como avisa';

  @override
  String get deliverySilent => 'Silencioso';

  @override
  String get deliveryStandard => 'Som';

  @override
  String get deliveryAdhan => 'Adhan completo';

  @override
  String get adhanPlaceholderHint =>
      'Escolha sua gravação em Som. Até lá, toca um som curto.';

  @override
  String get quietHours => 'Horas de silêncio';

  @override
  String get quietHoursHint =>
      'Nestas horas os lembretes chegam sem som nem vibração, inclusive Fajr se cair nelas. Os alarmes continuam tocando.';

  @override
  String get from => 'De';

  @override
  String get to => 'Até';

  @override
  String get silenceAdhan => 'Silenciar o adhan';

  @override
  String get silenceAdhanHint =>
      'Sua gravação não toca. O lembrete chega sem som.';

  @override
  String get alarmDefaultsHint => 'Novos alarmes começam com estas opções.';

  @override
  String get volumeRamp => 'Começar suave';

  @override
  String get morningEnds => 'A manhã termina em';

  @override
  String get eveningStarts => 'A tarde começa em';

  @override
  String get eveningEnds => 'A tarde termina em';

  @override
  String get counter => 'Contador';

  @override
  String get haptics => 'Vibrar ao contar';

  @override
  String get dailyReset => 'Recomeçar a cada dia';

  @override
  String get dailyResetHint =>
      'As contagens de todos os adhkar zeram em Fajr. As de depois da oração zeram a cada oração.';

  @override
  String get font => 'Fonte';

  @override
  String get keepAwake => 'Manter a tela ligada durante a leitura';

  @override
  String get hijriCalendar => 'Calendário hijri';

  @override
  String get maghribRule =>
      'O dia hijri começa em Maghrib, e é quando a data muda.';

  @override
  String get calendarSystem => 'Calendário';

  @override
  String get ummAlQura => 'Umm al-Qura (Arábia Saudita)';

  @override
  String get tabular => 'Padrão fixo';

  @override
  String get dayAdjustment => 'Ajustar em dias';

  @override
  String get dayAdjustmentHint =>
      'Use se o mês começou em outro dia onde você mora. Ramadã, Dias Brancos e alarmes Hijri acompanham.';

  @override
  String get reliability => 'Garantir que os alarmes toquem';

  @override
  String get reliabilityAndroid =>
      'Alguns celulares seguram lembretes e alarmes para economizar energia. Permita tudo aqui para que cheguem na hora.';

  @override
  String get reliabilityIos =>
      'O iPhone guarda até 64 notificações futuras. O Ascend as repõe quando você o abre e quando o iOS permite atualizar em segundo plano, então abra o app a cada poucos dias.';

  @override
  String get permissions => 'Permissões';

  @override
  String get permissionNotifications => 'Notificações';

  @override
  String get permissionNotificationsWhy =>
      'Sem isto, nenhum lembrete, contagem ou tela de alarme pode aparecer.';

  @override
  String get permissionExact => 'Alarmes exatos';

  @override
  String get permissionExactWhy =>
      'Sem isto, lembretes e alarmes podem chegar atrasados.';

  @override
  String get permissionFullScreen => 'Alarmes em tela cheia';

  @override
  String get permissionFullScreenWhy =>
      'Mostra o alarme sobre a tela de bloqueio.';

  @override
  String get permissionSystemAlarms => 'Alarmes do sistema';

  @override
  String get permissionSystemAlarmsWhy =>
      'No iOS 26 e posteriores, os alarmes tocam até no modo silencioso. Versões anteriores enviam alertas repetidos.';

  @override
  String get battery => 'Bateria sem restrição';

  @override
  String get batteryWhy =>
      'Impede o celular de atrasar lembretes para economizar energia.';

  @override
  String get backgroundRefresh => 'Atualização em segundo plano';

  @override
  String get backgroundRefreshWhy =>
      'Permite que o iOS reponha os próximos lembretes.';

  @override
  String makerSettings(String maker) {
    return 'Ajustes de segundo plano da $maker';
  }

  @override
  String get makerSettingsWhy =>
      'Este celular pode encerrar apps em segundo plano. Permita que o Ascend inicie sozinho.';

  @override
  String get allow => 'Permitir';

  @override
  String get allowed => 'Permitido';

  @override
  String get open => 'Abrir';

  @override
  String get rescheduleNow => 'Definir tudo de novo';

  @override
  String rescheduled(int reminders, int alarms) {
    return 'Lembretes definidos: $reminders, alarmes: $alarms';
  }

  @override
  String get diagnostics => 'A seguir';

  @override
  String scheduledCount(int count) {
    return '$count neste celular';
  }

  @override
  String get fastingToday => 'Jejuando hoje?';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get fasting => 'Em jejum';

  @override
  String get changeAnswer => 'Mudar resposta';

  @override
  String get northShort => 'N';

  @override
  String get preview => 'Prévia';

  @override
  String get notificationTextHint =>
      'O texto das notificações segue o tamanho de fonte da tela do seu celular.';

  @override
  String get notificationIcon => 'Ícone da notificação';

  @override
  String get iconMoon => 'A lua desta noite';

  @override
  String get iconPrayer => 'Próxima oração';

  @override
  String get iconSymbol => 'Símbolo do Ascend';

  @override
  String get appIcon => 'Ícone do app';

  @override
  String get iconGraphite => 'Grafite';

  @override
  String get iconCobalt => 'Cobalto';

  @override
  String get iconNavy => 'Marinho';

  @override
  String get iconWhite => 'Branco';

  @override
  String get iconBlack => 'Preto';

  @override
  String get iconEmerald => 'Esmeralda';

  @override
  String get iconDome => 'Cúpula';

  @override
  String get iconCrescent => 'Lua crescente';

  @override
  String get iconGateway => 'Portal';

  @override
  String get iconStar => 'Estrela';

  @override
  String get appIconHint => 'O novo ícone aparece pouco depois de sair do app.';

  @override
  String get notificationColor => 'Cor da notificação';

  @override
  String get iftarCountdown => 'Contagem para o iftar';

  @override
  String get iftarCountdownHint =>
      'Nos dias em que você jejua, de Fajr a Maghrib.';

  @override
  String get showMoon => 'Lua ao lado da data';

  @override
  String get reminderLook => 'O que os lembretes mostram';

  @override
  String get reminderCountdownHint =>
      'Em lembretes antecipados, o tempo que falta para a oração.';

  @override
  String get popUp => 'Aparecer na tela';

  @override
  String get popUpHint =>
      'Se desligado, os lembretes vão direto para o painel. O adhan completo e os alarmes sempre aparecem, para você poder pará-los.';

  @override
  String get removeAfter => 'Remover após';

  @override
  String get keepUntilDismissed => 'Até ser dispensada';

  @override
  String get colorAmber => 'Âmbar';

  @override
  String get colorNeutral => 'Neutro';

  @override
  String get tryNotification => 'Testar uma notificação';

  @override
  String get notificationsBlocked =>
      'As notificações do Ascend estão desligadas. Ligue-as nos ajustes do celular.';

  @override
  String get phoneNotificationSettings => 'Ajustes de notificação do celular';

  @override
  String get phoneNotificationSettingsHint =>
      'Seu celular também pode silenciar ou ocultar cada tipo de notificação.';

  @override
  String get shownDetails => 'O que os widgets mostram';

  @override
  String get showHijriDate => 'Data hijri';

  @override
  String get showCity => 'Cidade';

  @override
  String get showSunrise => 'Incluir o nascer do sol na lista';

  @override
  String get showCountdown => 'Tempo restante';

  @override
  String get showPrayerList => 'Todos os horários de oração';

  @override
  String get showPrayerListHint =>
      'Precisa de um widget largo, de cerca de 4 colunas.';

  @override
  String get homeWidget => 'Widget da tela inicial';

  @override
  String get addWidget => 'Adicionar à tela inicial';

  @override
  String get addWidgetFailed =>
      'Sua tela inicial não permite adicionar daqui. Toque e segure nela e escolha Widgets.';

  @override
  String get background => 'Fundo';

  @override
  String get opacity => 'Opacidade do fundo';

  @override
  String get askOnHome => 'Perguntar se estou jejuando';

  @override
  String get askOnHomeHint =>
      'Nos dias fora do seu plano, a tela inicial pergunta. Depois de um sim, ela faz a contagem até o iftar.';

  @override
  String get fastingRemindersHint =>
      'Chegam nos dias do seu plano. Os do iftar chegam também quando você diz na tela inicial que está jejuando.';

  @override
  String get suhoorReminder => 'Antes do fim do suhur';

  @override
  String get iftarReminder => 'Antes do iftar';

  @override
  String get iftarNowReminder => 'Na hora do iftar';

  @override
  String get fastingDays => 'Plano de jejum';

  @override
  String get fastingDaysHint =>
      'Nesses dias, o Ascend considera que você jejua, a menos que responda não na tela inicial. O Eid e os dias de Tashriq nunca são incluídos.';

  @override
  String get fastMondayThursday => 'Segundas e quintas';

  @override
  String get fastWhiteDays => 'Dias Brancos';

  @override
  String get suhoor => 'Suhur';

  @override
  String get iftar => 'Iftar';

  @override
  String suhoorEndsIn(String time) {
    return 'O suhur termina em $time';
  }

  @override
  String iftarIn(String time) {
    return 'Iftar em $time';
  }

  @override
  String dayEndsIn(String time) {
    return 'O dia termina em $time';
  }

  @override
  String nightEndsIn(String time) {
    return 'A noite termina em $time';
  }

  @override
  String get breakFast => 'Hora de quebrar o jejum';

  @override
  String get remindersOff =>
      'Os lembretes estão desligados nas configurações de notificação, então estes não chegarão.';

  @override
  String get fastCompleted => 'Jejum concluído';

  @override
  String get notFasting => 'Sem jejum';

  @override
  String get nextHolidays => 'Próximas datas';

  @override
  String get holidaysHint =>
      'As datas são calculadas. A observação local da lua pode mudá-las em um ou dois dias.';

  @override
  String inDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Em $days dias',
      one: 'Amanhã',
      zero: 'Hoje',
    );
    return '$_temp0';
  }

  @override
  String get countdownMoves => 'A contagem passa para a próxima oração';

  @override
  String get nothingScheduled => 'Nada definido.';

  @override
  String get data => 'Seus dados';

  @override
  String get exportSettings => 'Fazer backup';

  @override
  String get exportHint =>
      'Salva tudo o que é seu em um arquivo: ajustes, localização, alarmes, plano de jejum, marcadores, progresso de leitura, contagens, os sons adicionados e o ícone do app.';

  @override
  String get exported => 'Backup salvo';

  @override
  String get importSettings => 'Restaurar um backup';

  @override
  String get imported => 'Backup restaurado';

  @override
  String get importFailed =>
      'Este arquivo não pode ser restaurado. Escolha um feito com “Fazer backup”. Se veio de um Ascend mais novo, atualize primeiro.';

  @override
  String get resetSettings => 'Redefinir ajustes';

  @override
  String get resetHint =>
      'Apaga seu plano de jejum, as correções de horário, os lembretes e todas as outras configurações. Localização, idioma, alarmes e marcadores ficam.';

  @override
  String get about => 'Sobre';

  @override
  String get support => 'Apoiar o desenvolvimento';

  @override
  String get supportHint => 'Contribuição voluntária · abre patreon.com';

  @override
  String get supportMission =>
      'O Ascend é gratuito para todos, sem anúncios e sem conta. Se ele ajuda você, você pode contribuir para o custo do desenvolvimento.';

  @override
  String get supportFree =>
      'Todos os recursos são gratuitos. A contribuição é voluntária e não desbloqueia nada no aplicativo.';

  @override
  String get openPatreon => 'Abrir o Patreon';

  @override
  String get supportThanks => 'Que bom que ajudou hoje';

  @override
  String get supportAsk =>
      'O Ascend é gratuito para todos. Se quiser, você pode ajudar a mantê-lo assim.';

  @override
  String get maybeLater => 'Talvez depois';

  @override
  String get supportLater =>
      'Não perguntaremos de novo. Você sempre o encontra nos Ajustes.';

  @override
  String get version => 'Versão';

  @override
  String get licenses => 'Licenças';

  @override
  String get credits => 'Créditos';

  @override
  String get offlinePromise =>
      'O Ascend funciona inteiramente no seu celular. Ele nunca se conecta à internet.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicyHint => 'Em inglês · abre no navegador';

  @override
  String get welcome => 'Boas-vindas ao Ascend';

  @override
  String get whereAreYou => 'Onde você está?';

  @override
  String get locationReason =>
      'Os horários dependem da sua posição. Ela fica neste celular.';

  @override
  String get howCalculated => 'Como os horários são calculados?';

  @override
  String get methodReason =>
      'Este é o método usual da sua região. Compare com sua mesquita e mude se for preciso.';

  @override
  String get stayOnTime => 'Sempre na hora';

  @override
  String get permissionsReason =>
      'Permita isto para que lembretes e alarmes nunca atrasem. Você pode mudar depois nos ajustes.';

  @override
  String get back => 'Voltar';

  @override
  String get start => 'Começar';

  @override
  String get channelReminders => 'Lembretes';

  @override
  String get channelSilent => 'Lembretes silenciosos';

  @override
  String get channelAdhan => 'Adhan completo';

  @override
  String get repeatWeekly => 'Semanal';

  @override
  String get repeatInterval => 'A cada alguns dias';

  @override
  String get repeatMonthly => 'Mensal';

  @override
  String get repeatDates => 'Datas escolhidas';

  @override
  String everyNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count semanas',
      one: 'Toda semana',
    );
    return '$_temp0';
  }

  @override
  String everyNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A cada $count dias',
      one: 'Todo dia',
    );
    return '$_temp0';
  }

  @override
  String get howOften => 'Com que frequência';

  @override
  String get startingOn => 'A partir de';

  @override
  String monthlyOn(String days) {
    return 'Todo mês: $days';
  }

  @override
  String hijriMonthlyOn(String days) {
    return 'Todo mês hijri: $days';
  }

  @override
  String get hijriMonths => 'Usar meses hijri';

  @override
  String get monthDayHint => 'Meses sem o dia escolhido são ignorados.';

  @override
  String get addDate => 'Adicionar uma data';

  @override
  String get removeDate => 'Remover esta data';

  @override
  String datesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datas',
      one: '$count data',
    );
    return '$_temp0';
  }

  @override
  String get differentTimes => 'Horário diferente para cada dia';

  @override
  String get noUpcoming => 'Nenhum dia próximo. Escolha pelo menos um.';

  @override
  String get clockTime => 'Hora do relógio';

  @override
  String get ringAt => 'Toca às';

  @override
  String get duha => 'Duha';

  @override
  String get fajrEnded => 'O tempo de Fajr terminou';

  @override
  String get otherTimes => 'Outros horários';

  @override
  String get duhaHint =>
      'Duha começa cerca de 15 minutos após o nascer do sol e termina cerca de 10 minutos antes de o sol passar do ponto mais alto.';

  @override
  String get monochrome => 'Monocromático';

  @override
  String get tasbeeh => 'Contador de dhikr';

  @override
  String get tasbeehHint => 'Conte o dhikr, com a fonte';

  @override
  String get beforeSleep => 'Antes de dormir';

  @override
  String get goal => 'Minha meta';

  @override
  String get noGoal => 'Sem meta';

  @override
  String get noNarratedCount =>
      'Nenhum número é narrado para isto, então a meta é escolha sua.';

  @override
  String roundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rodadas concluídas',
      one: '$count rodada concluída',
      zero: 'Nenhuma rodada ainda',
    );
    return '$_temp0';
  }

  @override
  String todayCount(String count) {
    return 'Hoje: $count';
  }

  @override
  String get undoCount => 'Desfazer um';

  @override
  String get moon => 'Lua';

  @override
  String get moonNew => 'Lua nova';

  @override
  String get moonWaxingCrescent => 'Crescente';

  @override
  String get moonFirstQuarter => 'Quarto crescente';

  @override
  String get moonWaxingGibbous => 'Gibosa crescente';

  @override
  String get moonFull => 'Lua cheia';

  @override
  String get moonWaningGibbous => 'Gibosa minguante';

  @override
  String get moonLastQuarter => 'Quarto minguante';

  @override
  String get moonWaningCrescent => 'Minguante';

  @override
  String moonLit(String percent) {
    return '$percent iluminada';
  }

  @override
  String get nextPhases => 'Próximas fases';

  @override
  String get moonHint =>
      'Calculado para o seu fuso horário. O mês hijri começa com o novo crescente, um dia ou mais após a lua nova, então as datas diferem um pouco.';

  @override
  String get chooseDhikr => 'Escolher outro dhikr';

  @override
  String get hapticStrength => 'Força da vibração';

  @override
  String get hapticMilestones => 'Só ao completar uma contagem';

  @override
  String get hapticMilestonesHint =>
      'Vibra ao fim de uma frase ou rodada, e não a cada contagem.';

  @override
  String get hapticHint => 'No modo silencioso não há vibração.';

  @override
  String get hapticUnsupported => 'Este aparelho não vibra.';

  @override
  String resetToDefault(String label) {
    return 'Voltar $label ao padrão';
  }

  @override
  String get motionAndProgress => 'Animação e progresso';

  @override
  String get animationSpeed => 'Velocidade da animação';

  @override
  String get progressThickness => 'Espessura da barra de progresso';

  @override
  String get tapToTry => 'Toque no número para testar';

  @override
  String get alarmVolume => 'Volume do alarme';

  @override
  String get adhanVolume => 'Volume dos seus próprios sons';

  @override
  String get volumeHint =>
      '100% é tão alto quanto o volume de alarme do celular.';

  @override
  String get listen => 'Ouvir';

  @override
  String get custom => 'Personalizado';

  @override
  String numberRange(String min, String max) {
    return 'De $min a $max';
  }

  @override
  String get arabicFont => 'Fonte árabe';

  @override
  String get interfaceFont => 'Fonte do app';

  @override
  String get phoneFont => 'Fonte do celular';

  @override
  String get defaultLabel => 'Padrão';

  @override
  String get fontSample => 'As melhores palavras são a lembrança de Allah.';

  @override
  String get interfaceFontHint =>
      'Para menus, títulos e traduções. Fontes sem letras árabes usam a do celular para o árabe.';

  @override
  String get quranFontHint =>
      'Só aparecem fontes com todos os sinais do texto uthmani.';

  @override
  String get minutesUnit => 'minutos';

  @override
  String get hapticFollow => 'Seguir a vibração ao toque do celular';

  @override
  String get hapticFollowHint =>
      'Se a vibração ao toque estiver desligada no celular, a contagem também não vibra.';

  @override
  String get deliveryVibrate => 'Só vibrar';

  @override
  String get vibration => 'Vibração';

  @override
  String get vibrationBrief => 'Curta';

  @override
  String get vibrationNormal => 'Normal';

  @override
  String get vibrationLong => 'Longa';

  @override
  String get vibrationPulsing => 'Pulsante';

  @override
  String get dnd => 'Silêncio durante a oração';

  @override
  String get dndSwitch => 'Silenciar o celular durante a oração';

  @override
  String get dndHint =>
      'Liga o Não perturbe em cada oração e depois desliga. Se você mesmo o ligou, ele continua ligado.';

  @override
  String get dndPrayers => 'Orações';

  @override
  String get dndStart => 'Começa após o adhan';

  @override
  String get dndLength => 'Dura';

  @override
  String dndFromAdhan(String length) {
    return 'A partir do adhan, $length';
  }

  @override
  String dndAfterAdhan(String minutes, String length) {
    return '$minutes após o adhan, $length';
  }

  @override
  String dndFromIqama(String length) {
    return 'A partir da iqama, $length';
  }

  @override
  String dndFromSermon(String length) {
    return 'A partir do sermão, $length';
  }

  @override
  String get dndTarawih => 'Isha com Tarawih dura';

  @override
  String get dndTarawihHint => 'Só no Ramadã. Desligado: como nos outros dias.';

  @override
  String get dndTimesHint =>
      'Com um horário de iqama, começa nele. Toque em uma oração para dar a ela tempos próprios.';

  @override
  String get dndAllows => 'O que ainda toca';

  @override
  String get dndPriority => 'O que meu celular permite';

  @override
  String get dndAlarmsOnly => 'Só alarmes';

  @override
  String get dndAllowsHint =>
      'Escolha pessoas e apps nos ajustes de Não perturbe do celular. Os lembretes do Ascend ficam em silêncio nesse período.';

  @override
  String get permissionDnd => 'Acesso ao Não perturbe';

  @override
  String get permissionDndWhy =>
      'Permite que o Ascend ligue e desligue o Não perturbe.';

  @override
  String get dndTurnsOn => 'Não perturbe liga';

  @override
  String get dndTurnsOff => 'Não perturbe desliga';

  @override
  String get readingLayout => 'Layout';

  @override
  String get layoutFlowing => 'Texto contínuo';

  @override
  String get pageColor => 'Cor da página';

  @override
  String get pageApp => 'Igual ao app';

  @override
  String get pageSepia => 'Sépia';

  @override
  String get pageNight => 'Escuro quente';

  @override
  String get goTo => 'Ir para';

  @override
  String get page => 'Página';

  @override
  String get textAndPage => 'Texto e página';

  @override
  String get copyVerse => 'Copiar versículo';

  @override
  String get copied => 'Copiado';

  @override
  String get highLatitudeHint => 'Outra opção para noites curtas pode ajudar.';

  @override
  String get openCalculation => 'Abrir o método dos horários';

  @override
  String hoursShort(int count) {
    return '$count h';
  }

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String secondsShort(int count) {
    return '$count s';
  }

  @override
  String get firstReading => 'Minha leitura';

  @override
  String get readings => 'Leituras';

  @override
  String get readingsHint =>
      'Abrir o Alcorão a partir do início guarda o seu lugar e conta para a sua meta. Abrir uma sura, um marcador ou um resultado de pesquisa não muda nada.';

  @override
  String get newReading => 'Nova leitura';

  @override
  String get editReading => 'Editar leitura';

  @override
  String get readingName => 'Nome';

  @override
  String get readingNameHint => 'Por exemplo, Memorização';

  @override
  String get startsAt => 'Começa em';

  @override
  String get lastVerseRead => 'Último versículo lido';

  @override
  String get surah => 'Sura';

  @override
  String get verse => 'Versículo';

  @override
  String get deleteReading => 'Excluir leitura';

  @override
  String get deleteReadingHint =>
      'O lugar e o progresso dela serão excluídos. A sua meta e a sua sequência permanecem.';

  @override
  String yourPlace(String place) {
    return 'Seu lugar: $place';
  }

  @override
  String get continueLabel => 'Continuar';

  @override
  String get startReading => 'Começar a ler';

  @override
  String quartersOf(String juz) {
    return 'Quartos de $juz';
  }

  @override
  String get bookmarkRemoved => 'Marcador removido';

  @override
  String get accuracyHigh => 'Precisão alta';

  @override
  String get accuracyMedium => 'Precisão média';

  @override
  String get accuracyLow => 'Precisão baixa';

  @override
  String get accuracyUnknown => 'Este celular não informa a precisão';

  @override
  String accuracyWithin(String degrees) {
    return 'Margem de cerca de $degrees°';
  }

  @override
  String get calibrateHint =>
      'Mova o celular em forma de oito algumas vezes até melhorar.';

  @override
  String get magnetNearby =>
      'Pode haver algo magnético por perto. Afaste-se de metais e alto-falantes e tire a capa magnética. Depois mova o celular em forma de oito.';

  @override
  String get compassUnreliable => 'Ainda não confie na bússola.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String ringsIn(String duration) {
    return 'Toca em $duration';
  }

  @override
  String get vibrateOnlyHint =>
      'Os lembretes vibram em vez de tocar um som ou o adhan. Os alarmes continuam tocando.';

  @override
  String get layoutVerses => 'Lista de versículos';

  @override
  String get layoutAyah => 'Versículo por versículo';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String get dailyGoalHint =>
      'Contam os versículos lidos ao abrir o Alcorão a partir do início, cada um uma vez por dia. Só você vê isto.';

  @override
  String versesToday(String count, String goal) {
    return '$count de $goal versículos hoje';
  }

  @override
  String daysInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '$count dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Meta de hoje concluída';

  @override
  String surahFinished(String surah) {
    return '$surah concluída';
  }

  @override
  String get quranFinished => 'Você concluiu todo o Alcorão';

  @override
  String get quranFinishedDetail => 'Sua próxima leitura começa agora.';

  @override
  String get toYourRight => 'à sua direita';

  @override
  String get toYourLeft => 'à sua esquerda';

  @override
  String get backToTop => 'Voltar ao topo';

  @override
  String get returnToVerse => 'Voltar';

  @override
  String get gregorian => 'Gregoriano';

  @override
  String get hijri => 'Hijri';

  @override
  String get monthTitle => 'Horários do mês';

  @override
  String get downloadTimes => 'Baixar os horários de oração';

  @override
  String get ownPeriod => 'Outro período';

  @override
  String get filePdf => 'PDF para imprimir';

  @override
  String get fileCalendar => 'App de calendário';

  @override
  String get fileCalendarHint =>
      'Adiciona cada oração ao seu calendário. As entradas não mudam se você mudar o lugar ou o método aqui.';

  @override
  String get importHint =>
      'Substitui seus ajustes, alarmes, marcadores e progresso neste celular.';

  @override
  String get prayerTimes => 'Horários de oração';

  @override
  String get saveAthkar => 'Salvar estes adhkar';

  @override
  String get saved => 'Salvos';

  @override
  String get share => 'Compartilhar';

  @override
  String get asImage => 'Compartilhar ou salvar como imagem';

  @override
  String get imageSquare => 'Quadrado';

  @override
  String get imagePortrait => 'Retrato';

  @override
  String get imageStory => 'Story';

  @override
  String get translation => 'Tradução';

  @override
  String get translationHint =>
      'Em inglês, sob o árabe do Alcorão, dos adhkar e do contador.';

  @override
  String get translationByTap =>
      'No texto contínuo, toque num versículo para a ler.';

  @override
  String get transliteration => 'Transliteração';

  @override
  String get reward => 'Recompensa';

  @override
  String get transliterationHint =>
      'O som do árabe em letras latinas, para o contador e os adhkar da manhã, da tarde e após a oração.';

  @override
  String get belowArabic => 'Abaixo do texto árabe';

  @override
  String get sizeBelowArabic => 'Tamanho abaixo do texto árabe';

  @override
  String get rewardHint => 'O que o hadith promete, ou uma nota sobre ele.';

  @override
  String get meaningAndTafsir => 'Significado e tafsir';

  @override
  String get textColor => 'Cor do texto';

  @override
  String get alignLeft => 'Alinhar à esquerda';

  @override
  String get alignCenter => 'Centralizar';

  @override
  String get alignRight => 'Alinhar à direita';

  @override
  String get fileFailed => 'Não deu certo. O telefone pode estar cheio.';

  @override
  String get gradeSahih => 'Sahih (autêntico)';

  @override
  String get gradeHasan => 'Hasan (bom)';

  @override
  String get companionWords => 'Palavras de um companheiro do Profeta';

  @override
  String get openSource => 'Abrir a fonte no navegador';

  @override
  String get noBrowser =>
      'Nenhum aplicativo deste telefone consegue abrir o link.';

  @override
  String get narratedIn => 'Onde é narrado';

  @override
  String get suggestions => 'Sugestões';

  @override
  String get topicDaily => 'Dia a dia';

  @override
  String get topicFood => 'Comida e jejum';

  @override
  String get topicHajj => 'Hajj e sacrifício';

  @override
  String get topicHardship => 'Aflição e proteção';

  @override
  String get topicIllness => 'Doença e morte';

  @override
  String get topicPeople => 'Pessoas e encontros';

  @override
  String get topicPraise => 'Perdão e louvor';

  @override
  String get topicPrayer => 'Oração e mesquita';

  @override
  String get topicSleep => 'Dormir e acordar';

  @override
  String get topicTravel => 'Viagem';

  @override
  String get topicWeather => 'Clima e lua nova';

  @override
  String get unsaveAthkar => 'Remover dos salvos';

  @override
  String untilNext(String prayer) {
    return 'até $prayer';
  }

  @override
  String get widgetNextHint => 'A próxima oração, o horário e quanto falta.';

  @override
  String get widgetDay => 'Orações de hoje';

  @override
  String get widgetDayHint => 'As cinco orações, com a próxima em destaque.';

  @override
  String get timesNeedUpdate => 'É preciso atualizar os horários';

  @override
  String get tapToOpen => 'Toque para abrir o Ascend';

  @override
  String get chooseCity => 'Escolha sua cidade';

  @override
  String get deleteAlarm => 'Excluir alarme';

  @override
  String get sortAlarms => 'Ordenar alarmes';

  @override
  String get sortNextRing => 'Próximo a tocar';

  @override
  String get sortTimeOfDay => 'Hora do dia';

  @override
  String get sortName => 'Nome';

  @override
  String get sortAdded => 'Data de criação';

  @override
  String get soonestFirst => 'O mais próximo primeiro';

  @override
  String get latestFirst => 'O mais tarde primeiro';

  @override
  String get earliestFirst => 'O mais cedo primeiro';

  @override
  String get nameUp => 'De A a Z';

  @override
  String get nameDown => 'De Z a A';

  @override
  String get oldestFirst => 'O mais antigo primeiro';

  @override
  String get newestFirst => 'O mais novo primeiro';

  @override
  String get testAlarm => 'Testar alarme';

  @override
  String get testAlarmHint =>
      'Toca uma vez, tal como os seus alarmes, com o som e as opções acima. Os seus alarmes não mudam. Bloqueie o telefone para ver a tela de bloqueio.';

  @override
  String get testDelay => 'Toca após';

  @override
  String get startTest => 'Iniciar teste';

  @override
  String get cancelTest => 'Cancelar teste';

  @override
  String get alarmProblems => 'O que pode impedir um alarme';

  @override
  String get noAlarmProblems => 'Nada encontrado que impeça um alarme.';

  @override
  String get alarmVolumeLow => 'O volume do alarme está no mínimo';

  @override
  String get alarmVolumeLowWhy =>
      'Talvez não ouça um alarme. Aumente-o nas configurações de som do telefone.';

  @override
  String get alarmsSilenced => 'Não perturbe bloqueia os alarmes';

  @override
  String get alarmsSilencedWhy =>
      'Os alarmes ficam em silêncio enquanto estiver ativado assim. Permita-os nas configurações dele.';

  @override
  String get alarmScreenBlocked => 'As notificações de alarme estão reduzidas';

  @override
  String get alarmScreenBlockedWhy =>
      'O alarme pode não aparecer sobre a tela de bloqueio.';

  @override
  String get sharedWithMorning => 'Também conta nos seus adhkar da manhã.';

  @override
  String get compassName => 'Bússola';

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
      'Perto demais da Kaaba para saber a direção com isto.';

  @override
  String fastNext(String date) {
    return 'Próximo jejum: $date';
  }

  @override
  String get fastNone => 'Nenhum dia planejado';

  @override
  String get repeatYearly => 'Anual';

  @override
  String get fastDawud => 'Jejum de Dawud';

  @override
  String get fastDawudHint => 'Um dia de jejum, o seguinte não';

  @override
  String get fastWhiteDaysHint => 'Dias 13, 14 e 15 do mês hijri';

  @override
  String get fastShawwal => 'Seis dias de Shawwal';

  @override
  String get fastShawwalHint =>
      'Planejados do dia 2 ao 7. Você pode mudá-los abaixo.';

  @override
  String get fastAshura => 'Ashura e o dia anterior';

  @override
  String get fastDayByDay => 'Dia a dia';

  @override
  String get fastDayByDayHint =>
      'Seu plano está marcado. Toque em um dia para adicioná-lo ou tirá-lo.';

  @override
  String get fastUndoDays => 'Desfazer mudanças em dias avulsos';

  @override
  String get fastFridayHint =>
      'A sexta-feira é jejuada com o dia anterior ou o seguinte.';

  @override
  String get noFastingDay => 'Neste dia não se jejua';

  @override
  String get fastBeforeRamadanHint =>
      'Não se jejua um ou dois dias antes do Ramadã, exceto quem costuma jejuar nesse dia.';

  @override
  String get fastEveryDayHint =>
      'Jejuar todos os dias é desaconselhado. O melhor jejum é dia sim, dia não.';

  @override
  String get fastArafahHint => 'Para quem não está no Hajj';

  @override
  String get sunset => 'Pôr do sol';

  @override
  String get sunHighest => 'Sol no ponto mais alto';

  @override
  String get afterFajrPrayer => 'Depois da oração do Fajr';

  @override
  String get afterAsrPrayer => 'Depois da oração do Asr';

  @override
  String get forbiddenTimes => 'Horários em que não se ora';

  @override
  String noVoluntaryUntil(String time) {
    return 'Sem orações voluntárias até $time';
  }

  @override
  String noVoluntaryAfter(String prayer, String time) {
    return 'Após $prayer: sem oração voluntária até $time';
  }

  @override
  String get forbiddenTimesHint =>
      'Refere-se às orações voluntárias. Para a maioria dos sábios, uma oração obrigatória atrasada é feita mesmo assim. Eles divergem sobre as orações com um motivo, como a saudação à mesquita.';

  @override
  String get forbiddenMinutesHint =>
      'Os minutos do nascer do sol, do meio-dia e do pôr do sol são estimativas.';

  @override
  String get whichPrayersAllowed => 'Quais orações são permitidas?';

  @override
  String get isAllowed => 'Permitida';

  @override
  String get isNotAllowed => 'Não permitida';

  @override
  String get notAtThreeTimes =>
      'Não ao nascer do sol, ao meio-dia e ao pôr do sol';

  @override
  String get allFourSchools => 'As quatro escolas';

  @override
  String get schoolsButHanafi => 'Escolas maliquita, xafiita e hambalita';

  @override
  String get schoolHanafi => 'Escola hanafita';

  @override
  String get schoolsButShafii => 'Escolas hanafita, maliquita e hambalita';

  @override
  String get shafiiAndOthers =>
      'Escola xafiita, e também Ibn Taymiyya, Ibn al-Qayyim, Ibn Baz e Ibn Uthaymin';

  @override
  String get todaysAsr => 'O Asr de hoje, mesmo ao pôr do sol';

  @override
  String get todaysAsrNote =>
      'Quem reza um rak’a antes do pôr do sol a alcançou. Não a deixe para essa hora.';

  @override
  String get funeralAfterFajrAsr => 'A oração fúnebre depois do Fajr e do Asr';

  @override
  String get funeralNote =>
      'Ao nascer do sol, ao meio-dia e ao pôr do sol, as escolas divergem.';

  @override
  String get missedPrayer => 'Uma oração obrigatória perdida';

  @override
  String get missedPrayerNote =>
      'Quem esquece uma oração a faz quando se lembra.';

  @override
  String get prayerWithReason => 'Uma oração voluntária com motivo';

  @override
  String get prayerWithReasonNote =>
      'Como dois rak’as ao entrar numa mesquita, ou a oração do eclipse.';

  @override
  String get otherVoluntary => 'Qualquer outra oração voluntária';

  @override
  String get otherVoluntaryNote => 'Faça-a antes ou depois desses horários.';

  @override
  String get forbiddenExceptions => 'Exceções';

  @override
  String get middayMaliki =>
      'O meio-dia não é horário proibido na escola maliquita. Na xafiita, não o é às sextas-feiras.';

  @override
  String get meccaExceptions =>
      'Em Meca, a escola xafiita permite rezar a qualquer hora. A hambalita permite os dois rak’as após circundar a Caaba.';

  @override
  String get whyForbidden => 'Por que esses horários?';

  @override
  String get whyForbiddenText =>
      'Quando o sol nasce e se põe, quem o adora se prostra diante dele. Ao meio-dia, o Inferno é atiçado. Assim explicou o Profeta ﷺ.';

  @override
  String get forbiddenSummaryNote =>
      'Um breve resumo da Enciclopédia Kuwaitiana de Fiqh (volume 7) e da enciclopédia de fiqh de dorar.net. Nenhum sábio revisou esta página. Siga sua escola ou pergunte a alguém com conhecimento.';

  @override
  String exportedWithout(String names) {
    return 'Backup salvo. Grandes demais para incluir: $names';
  }

  @override
  String get month => 'Mês';

  @override
  String hijriDays(String days, String month) {
    return '$days de $month';
  }

  @override
  String get yearDayHint =>
      'Anos em que este mês não tem esse dia são ignorados.';

  @override
  String get tryAgain => 'Tentar novamente';

  @override
  String get settingsLostTitle => 'Alguns ajustes estavam danificados';

  @override
  String get settingsLostBody =>
      'Não foi possível lê-los e eles voltaram ao padrão. Seus alarmes, marcadores e progresso de leitura não foram alterados. Verifique sua cidade e seus lembretes.';

  @override
  String get damagedAlarms =>
      'Alguns alarmes salvos estão danificados e não vão tocar. Exclua-os e crie-os novamente.';

  @override
  String get deleteDamagedAlarms => 'Excluir alarmes danificados';

  @override
  String get alarmsNotLoaded =>
      'Não foi possível carregar seus alarmes. Feche o Ascend e abra-o novamente.';

  @override
  String get planFailed => 'Não foi possível atualizar os lembretes e alarmes';

  @override
  String get planFailedHint =>
      'Os que já estavam definidos ainda tocam. Toque para tentar novamente.';

  @override
  String get errorLog => 'Compartilhar registro de erros';

  @override
  String get errorLogHint =>
      'Ajuda a encontrar um problema. Fica neste aparelho até você compartilhá-lo.';

  @override
  String get startFailed => 'Não foi possível iniciar o Ascend';

  @override
  String get startFailedHint =>
      'Nada foi apagado. Tente novamente ou reinicie o aparelho.';

  @override
  String get exportFailed => 'Não foi possível salvar o backup.';

  @override
  String get soundFailed =>
      'Não foi possível adicionar este arquivo. Tente outro arquivo de áudio.';

  @override
  String deleteSound(String name) {
    return 'Excluir $name?';
  }

  @override
  String deleteSoundHint(String sound) {
    return 'Os lembretes e alarmes que o usam tocarão “$sound” no lugar.';
  }

  @override
  String get deleteLabel => 'Excluir';

  @override
  String get remindersAreOff => 'Os lembretes estão desativados';

  @override
  String get turnOn => 'Ativar';

  @override
  String get bellOneDay => 'Só neste dia. Depois, seus ajustes voltam a valer.';

  @override
  String get restore => 'Restaurar';

  @override
  String backupFrom(String date) {
    return 'Este backup é de $date.';
  }

  @override
  String get undoForDays => 'Você pode desfazer aqui por 7 dias.';

  @override
  String get resetConfirm =>
      'Seu plano de jejum, as correções de horários, os horários de iqama, os lembretes, a aparência do app e todos os outros ajustes voltam ao padrão. Sua localização, idioma, alarmes, marcadores, progresso de leitura e contagens ficam.';

  @override
  String get undoReplace => 'Desfazer restauração ou redefinição';

  @override
  String backFrom(String date) {
    return 'Tudo volta a como estava em $date.';
  }

  @override
  String get undone => 'Tudo voltou a ser como antes';

  @override
  String get backupPrivate =>
      'Quem tiver o arquivo pode lê-lo, inclusive sua localização.';

  @override
  String get notSaved => 'Não salvo';

  @override
  String get keepEditing => 'Continuar editando';

  @override
  String get notLoaded => 'Não foi possível carregar.';

  @override
  String get timeZoneUnknown => 'Escolha um fuso horário da lista.';

  @override
  String get startAgainHint => 'Todas as contagens destes adhkar são zeradas.';

  @override
  String get wrongAnswer => 'Não está certo. Tente de novo.';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorPurple => 'Roxo';

  @override
  String get colorRed => 'Vermelho';

  @override
  String get colorOrange => 'Laranja';

  @override
  String get colorOlive => 'Oliva';

  @override
  String get ownColor => 'Cor personalizada';

  @override
  String get ownPicture => 'Imagem personalizada';

  @override
  String get pictureFailed =>
      'Não foi possível abrir esta imagem. Tente outra.';

  @override
  String get accentShades =>
      'O app cria a partir dela os tons claros e escuros, para que o texto continue fácil de ler.';

  @override
  String get colorTeal => 'Turquesa';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorYellow => 'Amarelo';

  @override
  String get colorBrown => 'Marrom';

  @override
  String compassOffBy(String degrees) {
    return 'Direção aproximada: pode ter um desvio de $degrees°.';
  }

  @override
  String get qiblaAhead => 'A Qibla está mais ou menos à sua frente.';

  @override
  String searchLimited(String count) {
    return 'Só os primeiros $count versículos aparecem. Adicione uma palavra para refinar.';
  }

  @override
  String get fastDaysUndone => 'As mudanças de dias avulsos foram removidas';

  @override
  String get settingsReset => 'Ajustes redefinidos';

  @override
  String get resetPage => 'Redefinir esta página';

  @override
  String get pageReset => 'Página redefinida';

  @override
  String get remindersOnHint =>
      'Para as orações, os adhkar, o jejum e outros horários.';

  @override
  String get remindersOffHint =>
      'Nenhum lembrete chega. Os alarmes continuam tocando e a contagem permanece.';

  @override
  String offsetBefore(String offset) {
    return '$offset antes';
  }

  @override
  String offsetAfter(String offset) {
    return '$offset depois';
  }

  @override
  String get silentHint => 'Chega sem som nem vibração.';

  @override
  String get soundHint =>
      'Não toca enquanto o celular está no silencioso ou em Não perturbe.';

  @override
  String get adhanHint =>
      'Toca sua gravação inteira na hora da oração. Você pode pará-la pela notificação.';

  @override
  String get addAdhanHint =>
      'Para ouvir o adhan, adicione sua própria gravação em Som.';

  @override
  String get ownSoundsHint =>
      'Para o adhan e outros sons que você adicionou. 100% é tão alto quanto o toque do celular.';

  @override
  String get timeLeftHint => 'Se desligado, só aparece a hora da oração.';

  @override
  String get expandHint => 'Deslize a notificação para baixo para vê-las.';

  @override
  String get removeAfterHint =>
      'Os lembretes antecipados também somem quando chega a hora.';

  @override
  String changeTo(String mode) {
    return 'Mudar para: $mode';
  }

  @override
  String get methodHint =>
      'Muda principalmente Fajr e Isha. Escolha o que sua mesquita usa.';

  @override
  String get madhabHint =>
      'As escolas divergem sobre quando Asr começa. Na hanafi é mais tarde.';

  @override
  String get shortNightsHint =>
      'Importa longe do equador, onde no verão pode não escurecer por completo.';

  @override
  String get adjustmentsHint =>
      'Para uma mesquita que está sempre alguns minutos adiantada ou atrasada. Lembretes e alarmes acompanham.';

  @override
  String get gpsHint => 'Sua posição fica neste celular.';

  @override
  String get travelOnHint =>
      'Quando você abre o Ascend em outro lugar, os horários se ajustam sozinhos.';

  @override
  String get travelNeedsGps =>
      'Funciona depois que você toca em “Usar minha localização”.';

  @override
  String zoneOf(String city) {
    return 'horário de $city';
  }

  @override
  String get coordinatesHint =>
      'Para lugares que não estão na lista. Sul e oeste são negativos.';

  @override
  String get alarmDefaultsShared =>
      'O volume e o início suave valem para todos os alarmes.';

  @override
  String get volumeRampHint =>
      'O alarme aumenta durante este tempo em vez de começar no volume máximo.';

  @override
  String get challengeHint =>
      'Mais difícil de fazer meio dormindo. A soneca não exige isso.';

  @override
  String get anchorHint => 'Acompanha este horário de um dia para o outro.';

  @override
  String get labelHint => 'Aparece enquanto toca.';

  @override
  String get noSnoozeHint => 'O alarme não tem botão de soneca.';

  @override
  String get snoozeLimitHint =>
      'Um alarme que ninguém para em 10 minutos entra em soneca sozinho, até estas acabarem.';

  @override
  String get hijriMonthsHint => 'Segue suas configurações do calendário Hijri.';

  @override
  String get widgetLook => 'Aparência dos dois widgets';

  @override
  String opacityHint(String percent) {
    return 'Com $percent, seu papel de parede aparece por trás.';
  }

  @override
  String get morningEndsHint =>
      'A tela inicial oferece os adhkar da manhã de Fajr até então.';

  @override
  String get eveningHint =>
      'A tela inicial oferece os adhkar da tarde entre estes horários.';

  @override
  String arrivesAfter(String prayer) {
    return 'Chega depois de $prayer.';
  }

  @override
  String get tapOpensAthkar => 'Toque nele para abrir os adhkar.';

  @override
  String get athkarSoundHint =>
      'O som e a vibração são os de “Todas as orações” nas configurações de notificação.';

  @override
  String get dailyResetOffHint =>
      'As contagens ficam até você escolher “Recomeçar”. O contador de dhikr ainda zera em Fajr.';

  @override
  String get counterSettings => 'Configurações do contador';

  @override
  String get keepAwakeHint => 'Gasta mais bateria.';

  @override
  String get goToPageOrJuz => 'Ir para uma página ou um juz';

  @override
  String get languageHint => 'Para o app, as notificações e os widgets.';

  @override
  String showsTime(String time) {
    return 'Mostra $time.';
  }

  @override
  String get firstWeekdayHint => 'Para calendários e listas de dias.';

  @override
  String get thicknessHint => 'Para as barras e anéis dos adhkar e do Alcorão.';

  @override
  String get animationSpeedHint =>
      'Quanto maior, mais rápido. Não há animação enquanto o celular reduz os movimentos.';

  @override
  String get calendarSystemHint => 'Podem diferir em um ou dois dias.';

  @override
  String get rescheduleHint =>
      'Tente isto se algo não chegou. Suas configurações ficam como estão.';

  @override
  String get nothingReplaced =>
      'Nada foi alterado, porque não foi possível guardar o caminho de volta. Libere espaço e tente de novo.';

  @override
  String get undoFailed => 'Não foi possível desfazer.';

  @override
  String get qiblaNeedsPlace => 'Escolha sua localização para ver a Qibla.';

  @override
  String get satellites => 'Satélites';

  @override
  String get satellitesSearching => 'Procurando';

  @override
  String satellitesFound(String distance, String used, String inView) {
    return 'Margem de $distance · $used de $inView em uso';
  }

  @override
  String satellitesWithin(String distance) {
    return 'Margem de $distance. Este telefone não informa quantos satélites usa.';
  }

  @override
  String satellitesInView(String inView) {
    return 'À vista: $inView. Funciona melhor ao ar livre ou perto de uma janela.';
  }

  @override
  String satellitesLastPosition(String time) {
    return 'Tempo desde a última posição: $time';
  }

  @override
  String satellitesWithout(String degrees) {
    return 'Sem eles, a Qibla pode ter um desvio de até $degrees° aqui.';
  }

  @override
  String get satellitesNotAllowed =>
      'Permita sua localização exata para usar os satélites. Ela fica neste telefone.';

  @override
  String get satellitesOff =>
      'A localização está desativada neste telefone. Toque para ativar.';

  @override
  String get satellitesUnavailable =>
      'Este telefone não recebe satélites. É usado o lugar que você escolheu.';

  @override
  String get memorize => 'Memorizar';

  @override
  String get memorizeIntro =>
      'Aprenda alguns versículos, e o Ascend os traz de volta antes que você os esqueça.';

  @override
  String get memorizeTeacher =>
      'O Ascend não pode ouvir você. Aprenda a pronúncia com um professor.';

  @override
  String get memorizeChoose => 'Escolher o que aprender';

  @override
  String get memorizeNone => 'Comece com uma sura curta';

  @override
  String ofVerses(String count, String total) {
    return '$count de $total versículos';
  }

  @override
  String get addVerses => 'Adicionar versículos';

  @override
  String get someVerses => 'Versículos';

  @override
  String get fromVerse => 'Do versículo';

  @override
  String get toVerse => 'Até o versículo';

  @override
  String get knowAlready => 'Já sei estes';

  @override
  String knowAlreadyHint(int count) {
    return 'Eles aparecem para revisão ao longo dos próximos $count dias.';
  }

  @override
  String get memorizeFromHere => 'Memorizar a partir daqui';

  @override
  String get alreadyOnList => 'Estes versículos já estão na sua lista.';

  @override
  String versesAdded(String place) {
    return '$place está na sua lista';
  }

  @override
  String get stopReviewing => 'Parar de revisar';

  @override
  String stopReviewingAsk(String place) {
    return 'Parar de revisar $place? O progresso será excluído.';
  }

  @override
  String stoppedReviewing(String place) {
    return '$place não é mais revisada';
  }

  @override
  String get learnRead =>
      'Leia o versículo algumas vezes, em voz alta se puder.';

  @override
  String get learnEveryOther =>
      'Uma palavra sim, outra não, está coberta. Diga o versículo inteiro.';

  @override
  String get learnFirstWord => 'Só a primeira palavra aparece.';

  @override
  String get learnMemory => 'Agora de memória.';

  @override
  String get learnJoined => 'Agora junto com o versículo anterior.';

  @override
  String get nextStep => 'Avançar';

  @override
  String get again => 'De novo';

  @override
  String get skip => 'Pular';

  @override
  String get sayThenUncover => 'Diga o versículo e depois descubra-o.';

  @override
  String get showNextWord => 'Mostrar a próxima palavra';

  @override
  String get showVerse => 'Mostrar o versículo';

  @override
  String get howDidItGo => 'Como foi?';

  @override
  String get neededHelp => 'Precisei de ajuda';

  @override
  String get hesitated => 'Hesitei';

  @override
  String get knewIt => 'Sabia';

  @override
  String comesBackIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Volta em $count dias',
    );
    return '$_temp0';
  }

  @override
  String get comesBackTomorrow => 'Volta amanhã';

  @override
  String verseOf(String count, String total) {
    return 'Versículo $count de $total';
  }

  @override
  String get answersSaved => 'Suas respostas até aqui estão salvas.';

  @override
  String get coveredWord => 'Palavra coberta';

  @override
  String coveredVerse(String verse) {
    return 'Versículo $verse, coberto';
  }

  @override
  String get doneForToday => 'Pronto por hoje';

  @override
  String versesReviewed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos revisados',
      one: '$count versículo revisado',
    );
    return '$_temp0';
  }

  @override
  String versesLearned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos aprendidos',
      one: '$count versículo aprendido',
    );
    return '$_temp0';
  }

  @override
  String nextDue(String place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A seguir: $place, em $count dias',
    );
    return '$_temp0';
  }

  @override
  String nextTomorrow(String place) {
    return 'A seguir: $place, amanhã';
  }

  @override
  String surahFirm(String surah) {
    return '$surah está firme';
  }

  @override
  String get close => 'Fechar';

  @override
  String reviewVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar $count versículos',
      one: 'Revisar $count versículo',
    );
    return '$_temp0';
  }

  @override
  String learnVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aprender $count versículos novos',
      one: 'Aprender $count versículo novo',
    );
    return '$_temp0';
  }

  @override
  String get nothingDue => 'Nada para hoje. Você pode aprender algo novo.';

  @override
  String dueTomorrow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versículos para amanhã.',
      one: '$count versículo para amanhã.',
    );
    return '$_temp0';
  }

  @override
  String aboutMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cerca de $count minutos',
      one: 'Cerca de $count minuto',
    );
    return '$_temp0';
  }

  @override
  String get hifzNotStarted => 'Não iniciada';

  @override
  String get hifzLearning => 'Aprendendo';

  @override
  String get hifzNeedsReview => 'Precisa de revisão';

  @override
  String get hifzFirm => 'Firme';

  @override
  String get hifzFirmMeaning =>
      'Firme: cada versículo ficou com você por duas semanas.';

  @override
  String get timePerDay => 'Tempo por dia';

  @override
  String get timePerDayHint =>
      'Quando as revisões ocupam este tempo, os versículos novos esperam.';

  @override
  String reviewEvery(int count) {
    return 'Revisar tudo pelo menos a cada $count dias';
  }

  @override
  String get helpedBefore => 'As palavras sublinhadas já precisaram de ajuda.';

  @override
  String get hadithAscend =>
      'Ao companheiro do Alcorão será dito: “Recita e ascende, e recita com calma como fazias no mundo.”';

  @override
  String get hadithAscendSource => 'at-Tirmidhi 2914';

  @override
  String get hadithConstant =>
      'As obras mais amadas por Allah são as mais constantes, mesmo que sejam poucas.';

  @override
  String get hadithConstantSource => 'al-Bukhari 6464';

  @override
  String get hadithKeepGoing =>
      'Revisai sempre o Alcorão. Por Aquele em cuja mão está a minha alma, ele escapa mais depressa do que os camelos das suas cordas.';

  @override
  String get hadithKeepGoingSource => 'al-Bukhari 5033';

  @override
  String get zad => 'Zad';

  @override
  String get zadLine => 'O que você lê, aprende e diz';

  @override
  String get zadMeaning =>
      'Zad significa provisões para uma viagem. O Alcorão diz que a melhor provisão é a taqwa (al-Baqara 197).';

  @override
  String readVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ler $count versículos',
      one: 'Ler $count versículo',
    );
    return '$_temp0';
  }

  @override
  String get dhikrStep => 'Uma rodada de dhikr ou seus adhkar';

  @override
  String get carryOn => 'Continue de onde parou.';

  @override
  String progressOf(String count, String total) {
    return '$count de $total';
  }

  @override
  String get yourSurahs => 'Suas 114 suras';

  @override
  String versesReadLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versículos lidos',
      one: 'versículo lido',
    );
    return '$_temp0';
  }

  @override
  String versesKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'versículos sabidos',
      one: 'versículo sabido',
    );
    return '$_temp0';
  }

  @override
  String get lastFiveWeeks => 'Últimas 5 semanas';

  @override
  String get restDayHint =>
      'Um dia perdido por semana não interrompe seus dias seguidos.';

  @override
  String get showZad => 'Mostrar Zad';

  @override
  String get zadHidden =>
      'Oculto em todos os lugares. Seu progresso é mantido.';

  @override
  String get dhikrThird => 'O dhikr como terceiro passo';

  @override
  String stepsDoneToday(String done, String total) {
    return '$done de $total passos feitos hoje';
  }

  @override
  String surahState(String surah, String state, String verses) {
    return '$surah, $state, $verses';
  }

  @override
  String get showOnHome => 'Mostrar no início';

  @override
  String get showOnHomeHint => 'A linha some quando o dia está feito.';

  @override
  String get pause => 'Pausa';

  @override
  String get pauseHint =>
      'As revisões esperam e nenhum lembrete chega. Seus dias ficam.';

  @override
  String get pauseOpen => 'Até eu continuar';

  @override
  String get pauseUntilDate => 'Até uma data';

  @override
  String get paused => 'Em pausa. Seus dias ficam como estão.';

  @override
  String welcomeBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Que bom ter você de volta. Hoje começa com $count versículos.',
      one: 'Que bom ter você de volta. Hoje começa com 1 versículo.',
    );
    return '$_temp0';
  }

  @override
  String get hadithAway =>
      'Quando o servo adoece ou viaja, é registrado para ele o que costumava fazer em casa e com saúde.';

  @override
  String get hadithAwaySource => 'al-Bukhari 2996';

  @override
  String get remindMe => 'Lembrar-me';

  @override
  String get remindAfterPrayer => 'Depois de uma oração';

  @override
  String get remindAtTime => 'A uma hora fixa';

  @override
  String get remindOnce =>
      'No máximo uma vez por dia, e não quando você já terminou.';

  @override
  String get remindQuiet =>
      'Isso cai nas suas horas de silêncio, então nenhum lembrete chega.';

  @override
  String dueForReview(String place) {
    return 'Está na hora de revisar $place';
  }

  @override
  String readyToLearn(String place) {
    return '$place está pronto para aprender';
  }

  @override
  String get narrated => 'Narrado';

  @override
  String get yourOwnGoal => 'Sua própria meta';

  @override
  String get challengeKahf => 'Dez versículos de al-Kahf';

  @override
  String get challengeKahfTask => 'Aprenda os dez primeiros.';

  @override
  String get challengeBaqara => 'O final de al-Baqara';

  @override
  String get challengeBaqaraTask => 'Aprenda os dois últimos versículos.';

  @override
  String get challengeMulk => 'Al-Mulk';

  @override
  String get challengeMulkTask => 'Aprenda seus 30 versículos, um por dia.';

  @override
  String get challengeJuzAmma => 'Juz Amma';

  @override
  String get challengeJuzAmmaTask =>
      'Aprenda suas 37 suratas, no ritmo que quiser.';

  @override
  String get challengeMonth => 'O Alcorão em um mês';

  @override
  String get challengeMonthTask => 'Cerca de 20 páginas por dia.';

  @override
  String get challengeRamadan => 'O Alcorão no Ramadã';

  @override
  String get challengeRamadanTask => 'Leia-o por inteiro neste mês.';

  @override
  String get challengeSteady => 'Pouco e constante';

  @override
  String get challengeSteadyTask => 'Um passo em 30 dias.';

  @override
  String get challengeFirm => 'Firme de novo';

  @override
  String get challengeFirmTask => 'Revise tudo o que precisa.';

  @override
  String get challengeMornings => 'Uma semana de manhãs';

  @override
  String get challengeMorningsTask => 'Seus adhkar da manhã em 7 dias.';

  @override
  String get challengeLengthHint =>
      'O número de dias é uma sugestão. Você pode mudá-lo.';

  @override
  String get stopChallenge => 'Encerrar o desafio';

  @override
  String challengeProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get challengeOver =>
      'Os dias acabaram, e o que você fez fica. Continuar?';

  @override
  String get carryOnButton => 'Continuar';

  @override
  String get finishHere => 'Terminar aqui';

  @override
  String challengeComplete(String name) {
    return 'Desafio concluído: $name';
  }

  @override
  String get inviteToChallenge => 'Convide alguém para este desafio';

  @override
  String inviteMessage(String name, String link) {
    return '$name, no Ascend: $link';
  }

  @override
  String get inviteHint => 'O link leva apenas o nome do desafio.';

  @override
  String get unknownChallenge =>
      'Este desafio não está no seu Ascend. Uma atualização pode ajudar.';

  @override
  String get milestones => 'Marcos';

  @override
  String milestoneSurahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suratas de cor',
      one: 'Primeira surata de cor',
    );
    return '$_temp0';
  }

  @override
  String get milestoneJuzAmma => 'Juz Amma de cor';

  @override
  String milestoneJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count juz de cor',
      one: '1 juz de cor',
    );
    return '$_temp0';
  }

  @override
  String get milestoneWholeQuran => 'Todo o Alcorão de cor';

  @override
  String get milestoneTeacher => 'Recite-o a um professor que possa confirmar.';

  @override
  String milestoneReading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você leu todo o Alcorão $count vezes',
      one: 'Você leu todo o Alcorão',
    );
    return '$_temp0';
  }

  @override
  String get noMilestones => 'O primeiro chega com sua primeira surata.';

  @override
  String get hadithLastTwo =>
      'Quem recitar os dois últimos versículos de al-Baqara numa noite, eles lhe bastam.';

  @override
  String get hadithLastTwoSource => 'al-Bukhari 5009, Muslim 807';

  @override
  String get hadithKahf =>
      'Quem memorizar dez versículos do início de al-Kahf será protegido do Dajjal.';

  @override
  String get hadithKahfSource => 'Muslim 809';

  @override
  String get hadithMulk =>
      'Uma surata de trinta versículos do Alcorão intercedeu por um homem até ele ser perdoado. É al-Mulk.';

  @override
  String get hadithMulkSource => 'at-Tirmidhi 2891';

  @override
  String get hadithMonth =>
      'O Profeta ﷺ disse a Abdullah ibn Amr que recitasse o Alcorão em um mês. Quando ele disse que podia mais, respondeu: em sete dias, e não menos.';

  @override
  String get hadithMonthSource => 'al-Bukhari 5054';

  @override
  String get hadithRamadan =>
      'Jibril encontrava o Profeta ﷺ todas as noites do Ramadã e estudava o Alcorão com ele.';

  @override
  String get hadithRamadanSource => 'al-Bukhari 1902, Muslim 2308';

  @override
  String get challengeLength => 'Duração';

  @override
  String get challengeRamadanLater => 'Pode ser iniciado no Ramadã.';

  @override
  String get challengeNothingToReview => 'Nada precisa de revisão agora.';

  @override
  String get editAlarm => 'Editar alarme';

  @override
  String get wakeForFajr => 'Quer acordar para Fajr?';

  @override
  String get wakeForFajrReason =>
      'Um alarme toca até você pará-lo. Os sinos da tela inicial só enviam uma notificação.';

  @override
  String get wakeForFajrHint => 'Você pode mudá-lo depois em “Alarmes”.';

  @override
  String get countAnywhere => 'Toque em qualquer lugar para contar.';

  @override
  String get done => 'Concluído';

  @override
  String get showNames => 'Mostrar nomes';

  @override
  String get showStars => 'Mostrar estrelas';

  @override
  String get on => 'Ligado';

  @override
  String athkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adhkar',
      one: '$count dhikr',
    );
    return '$_temp0';
  }

  @override
  String get onTime => 'Na hora';

  @override
  String get more => 'Mais';

  @override
  String get chooseDays => 'Escolher dias';

  @override
  String get wholeMonth => 'O mês todo';

  @override
  String get firstTenDays => 'Primeiros 10 dias';

  @override
  String get lastTenDays => 'Últimos 10 dias';

  @override
  String firstTenDaysOf(String month) {
    return 'Primeiros 10 dias de $month';
  }

  @override
  String lastTenDaysOf(String month) {
    return 'Últimos 10 dias de $month';
  }

  @override
  String get arrangeHome => 'Organizar o início';

  @override
  String get arrangeHomeHint =>
      'Mantenha pressionado um cartão do início para movê-lo para outro lugar.';

  @override
  String hideCard(String name) {
    return 'Ocultar $name';
  }

  @override
  String get halfWidth => 'Meia largura';

  @override
  String get fullWidth => 'Largura total';

  @override
  String get hiddenCards => 'Cartões ocultos';
}
