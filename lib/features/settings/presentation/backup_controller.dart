import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/presentation/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

final backupProvider = Provider<BackupController>(BackupController.new);

/// When the user last restored a backup or reset the settings, while that can
/// still be undone.
final replacedAtProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final services = ref.watch(servicesProvider);
  final before = await services.files.readBefore();
  if (before == null) return null;
  final at = UserBackup.summaryOf(before)?.savedAt;
  final isRecent =
      at != null &&
      services.clock.nowUtc().difference(at) < BackupController.undoTime;
  if (isRecent) return at;
  // It holds the user's place, so it does not stay longer than it is of use.
  await services.files.forgetBefore();
  return null;
});

/// Writes everything the user made into a file, and brings it back.
class BackupController {
  const new(this._ref);

  final Ref _ref;

  /// How long a restore or a reset can be undone.
  static const undoTime = Duration(days: 7);

  /// Saves a backup where the user wants it. Returns the names of the sounds
  /// and fonts that were too large for it, or null if the user chose no place.
  Future<List<String?>?> export() async {
    final services = _ref.read(servicesProvider);
    final settings = _ref.read(settingsProvider);
    final AppSettings(:customSounds, :customFonts) = settings;
    final sounds = await services.files.sounds.read(customSounds.keys);
    final fonts = await services.files.fonts.read(customFonts.keys);
    final icon = await services.device.appIcon();
    final saved = await services.files.export(
      services.backup.write(
        settings,
        sounds: sounds.files,
        fonts: fonts.files,
        appIcon: icon?.name,
        savedAt: services.clock.nowUtc(),
      ),
    );
    return saved
        ? [
            for (final id in sounds.tooLarge) customSounds[id],
            for (final id in fonts.tooLarge) customFonts[id],
          ]
        : null;
  }

  /// Brings back the backup in [text] and keeps what it replaces for [undo].
  /// Returns false, with nothing changed, if it is not a backup.
  Future<bool> restore(String text) async {
    if (UserBackup.summaryOf(text) == null) return false;
    await _keepBefore();
    try {
      return await _apply(text);
    } on Object {
      // The alarms were replaced, and then the settings could not be saved.
      try {
        await undo();
      } on Object catch (error, stack) {
        // The alarms come back first, and the settings were never replaced.
        _ref.read(servicesProvider).log.add(error, stack);
      }
      rethrow;
    }
  }

  /// Puts the settings back to their defaults, apart from the place, the
  /// language, the added files and the answer about support, and keeps the old
  /// ones for [undo].
  Future<void> reset() async {
    await _keepBefore();
    await _ref
        .read(settingsProvider.notifier)
        .change(
          (s) => AppSettings(
            onboarded: true,
            place: s.place,
            display: DisplaySettings(language: s.display.language),
            calculation: CalculationSettings.suggestedFor(s.place?.countryCode),
            customSounds: s.customSounds,
            customFonts: s.customFonts,
            support: s.support,
          ),
        );
  }

  /// Takes back the last [restore] or [reset].
  Future<bool> undo() async {
    final files = _ref.read(servicesProvider).files;
    final before = await files.readBefore();
    if (before == null || !await _apply(before)) return false;
    await files.forgetBefore();
    _ref.invalidate(replacedAtProvider);
    return true;
  }

  /// Without the sounds and fonts, because a restore never deletes one.
  Future<void> _keepBefore() async {
    final services = _ref.read(servicesProvider);
    final icon = await services.device.appIcon();
    await services.files.keepBefore(
      services.backup.write(
        _ref.read(settingsProvider),
        appIcon: icon?.name,
        savedAt: services.clock.nowUtc(),
      ),
    );
    _ref.invalidate(replacedAtProvider);
  }

  Future<bool> _apply(String text) async {
    final services = _ref.read(servicesProvider);
    final restored = services.backup.restore(text);
    if (restored == null) return false;
    final (:settings, :sounds, :fonts, :appIcon) = restored;
    _readAgain.forEach(_ref.invalidate);
    final saved = await services.files.sounds.write(sounds);
    final savedFonts = await services.files.fonts.write(fonts);
    if (settings.appearance.font case final font?) {
      await services.files.loadFont(font);
    }
    await _ref
        .read(settingsProvider.notifier)
        .change(
          (s) => settings.copyWith(
            onboarded: true,
            place: settings.place ?? s.place,
            // Whoever has answered is not asked again.
            support: s.support.isAnswered ? s.support : null,
            customSounds: {
              ...s.customSounds,
              for (final id in saved) id: ?settings.customSounds[id],
            },
            customFonts: {
              ...s.customFonts,
              for (final id in savedFonts) id: ?settings.customFonts[id],
            },
          ),
        );
    if (AppIcon.named(appIcon) case final icon?
        when icon != await services.device.appIcon()) {
      await _ref.read(appIconProvider.notifier).choose(icon);
    }
    return true;
  }

  /// Everything that was read from the database before it was replaced.
  static final _readAgain = <ProviderOrFamily>[alarmsProvider];
}
