import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/surfaces.dart';
import 'package:ascend/features/notifications/presentation/widget_preview.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Settings of the Android home screen widgets.
class WidgetSettingsView extends ConsumerStatefulWidget {
  const new({this.kind = HomeWidget.next, super.key});

  /// The widget to begin with.
  final HomeWidget kind;

  @override
  ConsumerState<WidgetSettingsView> createState() => _WidgetSettingsViewState();
}

class _WidgetSettingsViewState extends ConsumerState<WidgetSettingsView> {
  late var _kind = widget.kind;

  Future<void> _add() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.addWidgetFailed;
    final added = await ref.read(servicesProvider).device.addWidget(_kind);
    if (!added) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final look = ref.watch(settingsProvider.select((s) => s.widget));
    void set(WidgetSettings value) =>
        ref.change((s) => s.copyWith(widget: value));
    return SettingsColumn(
      children: [
        SegmentedButton<HomeWidget>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: HomeWidget.next,
              label: Text(l10n.iconPrayer, textAlign: TextAlign.center),
            ),
            ButtonSegment(
              value: HomeWidget.day,
              label: Text(l10n.widgetDay, textAlign: TextAlign.center),
            ),
          ],
          selected: {_kind},
          onSelectionChanged: (picked) => setState(() => _kind = picked.first),
        ),
        WidgetPreview(kind: _kind),
        Text(switch (_kind) {
          HomeWidget.next => l10n.widgetNextHint,
          HomeWidget.day => l10n.widgetDayHint,
        }),
        FilledButton.tonalIcon(
          onPressed: _add,
          icon: const Icon(Icons.add_to_home_screen_outlined),
          label: Text(l10n.addWidget),
        ),
        SettingsHeading(l10n.appearance),
        ChoiceTile<WidgetTheme>(
          label: l10n.background,
          value: look.theme,
          options: {
            WidgetTheme.system: l10n.themeSystem,
            WidgetTheme.dark: l10n.themeDark,
            WidgetTheme.light: l10n.themeLight,
            WidgetTheme.accent: l10n.accentColor,
          },
          onChanged: (v) => set(look.copyWith(theme: v)),
        ),
        SliderTile(
          label: l10n.opacity,
          value: look.opacity.toDouble(),
          format: (v) => format.percent(v / 100),
          min: 0,
          max: 100,
          defaultValue: WidgetSettings.defaultOpacity.toDouble(),
          onChanged: (v) => set(look.copyWith(opacity: v.round())),
        ),
        SliderTile(
          label: l10n.textSize,
          value: look.textSize.toDouble(),
          format: (v) => format.digits(v.round()),
          min: WidgetSettings.minTextSize.toDouble(),
          max: WidgetSettings.maxTextSize.toDouble(),
          defaultValue: WidgetSettings.defaultTextSize.toDouble(),
          onChanged: (v) => set(look.copyWith(textSize: v.round())),
        ),
        SettingsHeading(l10n.shownDetails),
        SettingSwitch(
          title: l10n.showCountdown,
          value: look.showCountdown,
          onChanged: (v) => set(look.copyWith(showCountdown: v)),
        ),
        SettingSwitch(
          title: l10n.showHijriDate,
          value: look.showHijri,
          onChanged: (v) => set(look.copyWith(showHijri: v)),
        ),
        SettingSwitch(
          title: l10n.showCity,
          value: look.showPlace,
          onChanged: (v) => set(look.copyWith(showPlace: v)),
        ),
        // The other widget is about them.
        if (_kind == HomeWidget.next)
          SettingSwitch(
            title: l10n.showPrayerList,
            subtitle: l10n.showPrayerListHint,
            value: look.showPrayers,
            onChanged: (v) => set(look.copyWith(showPrayers: v)),
          ),
      ],
    );
  }
}
