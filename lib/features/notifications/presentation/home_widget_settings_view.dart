import 'package:ascend/core/controls/connected_buttons.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/presentation/home_widget_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Settings of the Android home screen widgets.
class HomeWidgetSettingsView extends ConsumerStatefulWidget {
  const new({this.kind = HomeWidget.next, super.key});

  /// The widget to begin with.
  final HomeWidget kind;

  @override
  ConsumerState<HomeWidgetSettingsView> createState() =>
      _HomeWidgetSettingsViewState();
}

class _HomeWidgetSettingsViewState
    extends ConsumerState<HomeWidgetSettingsView> {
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
    void set(HomeWidgetSettings value) =>
        ref.change((s) => s.copyWith(widget: value));
    return SettingsColumn(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            ConnectedButtons(
              options: [
                (HomeWidget.next, l10n.iconPrayer),
                (HomeWidget.day, l10n.widgetDay),
              ],
              value: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            HomeWidgetPreview(kind: _kind),
            HintText(switch (_kind) {
              HomeWidget.next => l10n.widgetNextHint,
              HomeWidget.day => l10n.widgetDayHint,
            }),
            FilledButton.tonalIcon(
              onPressed: _add,
              icon: const Icon(Icons.add_to_home_screen_outlined),
              label: Text(l10n.addWidget),
            ),
            const SizedBox(height: Space.xs),
          ],
        ),
        SettingsHeading(l10n.appearance),
        ChoiceTile<HomeWidgetStyle>(
          label: l10n.widgetStyle,
          value: look.styleOf(_kind),
          options: {
            HomeWidgetStyle.tiles: l10n.styleTiles,
            HomeWidgetStyle.shape: l10n.styleShape,
          },
          onChanged: (v) => set(switch (_kind) {
            HomeWidget.next => look.copyWith(nextStyle: v),
            HomeWidget.day => look.copyWith(dayStyle: v),
          }),
        ),
        ChoiceTile<HomeWidgetTheme>(
          label: l10n.background,
          value: look.theme,
          options: {
            HomeWidgetTheme.system: l10n.themeSystem,
            HomeWidgetTheme.dark: l10n.themeDark,
            HomeWidgetTheme.light: l10n.themeLight,
            HomeWidgetTheme.accent: l10n.accentColor,
          },
          onChanged: (v) => set(look.copyWith(theme: v)),
        ),
        SliderTile(
          label: l10n.opacity,
          hint: l10n.opacityHint(format.percent(0)),
          value: look.opacity.toDouble(),
          format: (v) => format.percent(v / 100),
          min: 0,
          max: 100,
          defaultValue: HomeWidgetSettings.defaultOpacity.toDouble(),
          onChanged: (v) => set(look.copyWith(opacity: v.round())),
        ),
        SliderTile(
          label: l10n.textSize,
          value: look.textSize.toDouble(),
          format: (v) => format.digits(v.round()),
          min: HomeWidgetSettings.minTextSize.toDouble(),
          max: HomeWidgetSettings.maxTextSize.toDouble(),
          defaultValue: HomeWidgetSettings.defaultTextSize.toDouble(),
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
