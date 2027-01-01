import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:ascend/router.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AscendApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AscendApp> createState() => _AscendAppState();
}

class _AscendAppState extends ConsumerState<AscendApp> {
  late final AppLifecycleListener _lifecycle;
  late final GoRouter _router = createRouter(
    onboarded: () => ref.read(settingsProvider).onboarded,
  );
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onOpen);
    _router.routerDelegate.addListener(_showStatusBar);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onOpen();
      unawaited(_updatePlaceName());
      unawaited(_showLostSettings());
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.routerDelegate.removeListener(_showStatusBar);
    _router.dispose();
    super.dispose();
  }

  /// A page that just opened has not been scrolled yet.
  void _showStatusBar() => ref.read(statusBarProvider.notifier).show();

  /// Every app open refills the notification window and checks for travel.
  void _onOpen() {
    _showStatusBar();
    unawaited(ref.read(phoneClockProvider.notifier).refresh());
    ref.read(replanProvider.notifier).request();
    _countDay();
    unawaited(_checkTravel());
  }

  /// For the question about support, which waits until the app is in use.
  void _countDay() {
    final AppSettings(:support, :onboarded) = ref.read(settingsProvider);
    final counted = support.openedOn(ref.read(todayProvider));
    if (!onboarded || identical(counted, support)) return;
    ref.change((s) => s.copyWith(support: counted));
  }

  bool _isLocating = false;

  Future<void> _checkTravel() async {
    final settings = ref.read(settingsProvider);
    final old = settings.place;
    if (_isLocating ||
        !settings.onboarded ||
        old?.source != LocationSource.gps) {
      return;
    }
    final services = ref.read(servicesProvider);
    final detector = PlaceDetector(services.locator, services.cities);
    _isLocating = true;
    // A question would come back at every opening, and closing it is one too.
    final found = await detector
        .detect(exact: false, mayAsk: false)
        .whenComplete(() => _isLocating = false);
    final place = found.valueOrNull;
    if (!mounted || place == null || !_hasMoved(old!, place)) return;
    // The user may have chosen another place meanwhile.
    if (ref.read(settingsProvider).place != old) return;
    final controller = ref.read(settingsProvider.notifier);
    final l10n = lookupAppLocalizations(Locale(settings.display.language.code));
    if (settings.autoUpdateLocation) {
      await controller.setPlace(place);
      if (place.countryCode != old.countryCode) {
        _messenger.currentState?.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 10),
            persist: false,
            content: Text(l10n.checkMethod),
            action: SnackBarAction(
              label: l10n.open,
              onPressed: () => unawaited(_router.push('/section/calculation')),
            ),
          ),
        );
      }
      return;
    }
    _messenger.currentState?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        persist: false,
        content: Text(
          l10n.movedTo(place.nameFor(settings.display.language.code)),
        ),
        action: SnackBarAction(
          label: l10n.update,
          onPressed: () => unawaited(controller.setPlace(place)),
        ),
      ),
    );
  }

  /// A place keeps the Arabic name it was saved with. A new version of the app
  /// may know a better one.
  Future<void> _updatePlaceName() async {
    final place = ref.read(settingsProvider).place;
    if (place == null) return;
    final AppServices(:cities, :log) = ref.read(servicesProvider);
    try {
      final city = await cities.nearest(place.point);
      if (!mounted ||
          city == null ||
          city.name != place.name ||
          city.arabicName == place.arabicName ||
          ref.read(settingsProvider).place != place) {
        return;
      }
      await ref
          .read(settingsProvider.notifier)
          .setPlace(place.withArabicName(city.arabicName));
    } on Object catch (error, stack) {
      // The name can wait. The place itself is fine.
      log.add(error, stack);
    }
  }

  /// Says so once when saved settings could not be read.
  Future<void> _showLostSettings() async {
    final AppServices(settings: repository, :log) = ref.read(servicesProvider);
    final lost = await repository.lostParts();
    final page = _router.routerDelegate.navigatorKey.currentContext;
    if (!mounted || page == null || !page.mounted) return;
    final hasPlace = ref.read(settingsProvider).place != null;
    if (lost.every((part) => part == AppSettings.placePart && hasPlace)) return;
    log.add('Settings that could not be read: ${lost.join(', ')}');
    await showDialog<void>(
      context: page,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.settingsLostTitle),
        content: Text(context.l10n.settingsLostBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.continueLabel),
          ),
        ],
      ),
    );
    if (!mounted) return;
    // From here on the saved settings are whole again.
    await ref.read(settingsProvider.notifier).change((s) => s);
    await repository.acknowledgeLoss();
  }

  /// About 20 km, or any change of time zone.
  static bool _hasMoved(Place a, Place b) =>
      a.zoneId != b.zoneId ||
      (a.point.latitude - b.point.latitude).abs() > 0.2 ||
      (a.point.longitude - b.point.longitude).abs() > 0.2;

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final language = ref.watch(
      settingsProvider.select((s) => s.display.language),
    );
    return DynamicColorBuilder(
      builder: (light, dark) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messenger,
        routerConfig: _router,
        locale: Locale(language.code),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (_, child) => SteadyInsets(
          child: MotionSpeed(percent: appearance.animationSpeed, child: child!),
        ),
        theme: AscendTheme.light(
          appearance,
          dynamic: light,
          language: language,
        ),
        darkTheme: AscendTheme.dark(
          appearance,
          dynamic: dark,
          language: language,
        ),
        themeMode: switch (appearance.themeMode) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
        },
      ),
    );
  }
}
