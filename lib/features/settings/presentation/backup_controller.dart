import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/athkar_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/presentation/app_icon_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

final backupProvider = Provider<BackupController>(BackupController.new);

/// Writes everything the user made into a file, and brings it back.
class BackupController {
  const new(this._ref);

  final Ref _ref;

  /// Saves a backup where the user wants it. Returns the names of the sounds
  /// that were too large for it, or null if the user chose no place.
  Future<List<String?>?> export() async {
    final services = _ref.read(servicesProvider);
    final settings = _ref.read(settingsProvider);
    final read = await services.files.readSounds(settings.customSounds.keys);
    final icon = await services.device.appIcon();
    final saved = await services.files.export(
      services.backup.write(settings, sounds: read.sounds, appIcon: icon?.name),
    );
    return saved
        ? [for (final id in read.tooLarge) settings.customSounds[id]]
        : null;
  }

  /// Brings back the backup in [text]. Returns false, with nothing changed, if
  /// it is not one.
  Future<bool> restore(String text) async {
    final services = _ref.read(servicesProvider);
    final restored = services.backup.restore(text);
    if (restored == null) return false;
    final (:settings, :sounds, :appIcon) = restored;
    _readAgain.forEach(_ref.invalidate);
    final saved = await services.files.writeSounds(sounds);
    await _ref
        .read(settingsProvider.notifier)
        .change(
          (s) => settings.copyWith(
            onboarded: true,
            place: settings.place ?? s.place,
            customSounds: {
              ...s.customSounds,
              for (final id in saved) id: ?settings.customSounds[id],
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
  static final _readAgain = <ProviderOrFamily>[
    alarmsProvider,
    bookmarksProvider,
    readingsProvider,
    readingProgressProvider,
    tasbeehProvider,
    fastingProvider,
    savedAthkarProvider,
    athkarProgressProvider,
  ];
}
