import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/search_field.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final citySearchProvider = FutureProvider.autoDispose
    .family<List<Place>, String>(
      (ref, query) => ref.watch(servicesProvider).cities.search(query),
    );

/// `Algiers time` for `Africa/Algiers`.
String zoneLabel(AppLocalizations l10n, String zoneId) =>
    l10n.zoneOf(zoneId.split('/').last.replaceAll('_', ' '));

class LocationScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final place = settings.place;
    return ScrollPage(
      title: l10n.location,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (place != null)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: const IconBadge(
                    Icons.place_outlined,
                    highlighted: true,
                  ),
                  title: Text(place.nameFor(settings.display.language.code)),
                  subtitle: Text(
                    '${zoneLabel(l10n, place.zoneId)}\n'
                    // Latitude first, whichever way the language runs.
                    '\u2066${place.point.latitude.toStringAsFixed(3)}, '
                    '${place.point.longitude.toStringAsFixed(3)}\u2069',
                  ),
                ),
              ),
            SettingsColumn(
              children: [
                Text(l10n.gpsHint),
                LocationPicker(
                  onPicked: (place) async {
                    final entersNewCountry =
                        place.countryCode != settings.place?.countryCode;
                    await ref
                        .read(settingsProvider.notifier)
                        .setPlace(place, suggestMethod: settings.place == null);
                    if (entersNewCountry &&
                        settings.place != null &&
                        context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.checkMethod),
                          persist: false,
                          action: SnackBarAction(
                            label: l10n.open,
                            onPressed: () =>
                                unawaited(context.push('/section/calculation')),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            SettingsColumn(
              children: [
                SettingSwitch(
                  title: l10n.autoUpdateLocation,
                  subtitle: place?.source != LocationSource.gps
                      ? l10n.travelNeedsGps
                      : settings.autoUpdateLocation
                      ? l10n.travelOnHint
                      : l10n.autoUpdateLocationHint,
                  value: settings.autoUpdateLocation,
                  onChanged: (v) =>
                      ref.change((s) => s.copyWith(autoUpdateLocation: v)),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// GPS, offline city search and manual coordinates. Shared with onboarding.
class LocationPicker extends ConsumerStatefulWidget {
  const new({required this.onPicked, super.key});
  final Future<void> Function(Place place) onPicked;

  @override
  ConsumerState<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends ConsumerState<LocationPicker> {
  final _search = TextEditingController();
  String _query = '';
  bool _locating = false;
  Failure? _failure;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    setState(() {
      _locating = true;
      _failure = null;
    });
    final services = ref.read(servicesProvider);
    final result = await PlaceDetector(
      services.locator,
      services.cities,
    ).detect();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _failure = result.failureOrNull;
    });
    if (result case Ok(:final value)) await widget.onPicked(value);
  }

  String _message(Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      LocationPermissionDenied() => l10n.locationDenied,
      LocationServiceDisabled() => l10n.locationOff,
      _ => l10n.locationFailed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final query = _query.trim();
    final found = query.length < 2
        ? const AsyncData(<Place>[])
        : ref.watch(citySearchProvider(query));
    final cities = found.value;
    final hasPlace = ref.watch(settingsProvider.select((s) => s.place != null));
    final onGps = _locating ? null : () => unawaited(_useGps());
    const gpsIcon = Icon(Icons.my_location_outlined);
    final gpsLabel = Text(_locating ? l10n.locating : l10n.useGps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        // The step to take only until there is a place.
        if (hasPlace)
          FilledButton.tonalIcon(
            onPressed: onGps,
            icon: gpsIcon,
            label: gpsLabel,
          )
        else
          FilledButton.icon(onPressed: onGps, icon: gpsIcon, label: gpsLabel),
        if (_failure case final failure?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _message(failure),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        if (_failure case LocationPermissionDenied(permanently: true))
          TextButton(
            onPressed: () => unawaited(
              ref
                  .read(servicesProvider)
                  .device
                  .openSettings(SystemSettingsTarget.app),
            ),
            child: Text(l10n.openSettings),
          ),
        const SizedBox(height: 16),
        SearchField(
          hint: l10n.searchCity,
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
        ),
        if (cities == null)
          Unread.row(
            hasFailed: found.hasError,
            onRetry: () => ref.invalidate(citySearchProvider(query)),
          )
        else
          for (final city in cities)
            ListTile(
              title: Text(city.nameFor(language)),
              subtitle: Text(
                // Tells apart cities that share a name.
                [?city.countryCode, zoneLabel(l10n, city.zoneId)].join(' · '),
              ),
              onTap: () async {
                FocusScope.of(context).unfocus();
                _search.clear();
                setState(() => _query = '');
                await widget.onPicked(city);
              },
            ),
        if (query.length >= 2 && cities != null && cities.isEmpty)
          const EmptyState.search(),
        const SizedBox(height: 8),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          title: Text(l10n.enterCoordinates),
          subtitle: HintText(l10n.coordinatesHint),
          children: [_ManualForm(onPicked: widget.onPicked)],
        ),
      ],
    );
  }
}

class _ManualForm extends ConsumerStatefulWidget {
  const new({required this.onPicked});
  final Future<void> Function(Place place) onPicked;

  @override
  ConsumerState<_ManualForm> createState() => _ManualFormState();
}

class _ManualFormState extends ConsumerState<_ManualForm> {
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  String _zone = 'UTC';

  /// What the field of the time zone says, chosen or typed.
  late String _typedZone = _zone;
  bool _invalid = false;
  bool _isZoneUnknown = false;

  @override
  void initState() {
    super.initState();
    final place = ref.read(settingsProvider).place;
    if (place != null) {
      _latitude.text = '${place.point.latitude}';
      _longitude.text = '${place.point.longitude}';
      _zone = _typedZone = place.zoneId;
    } else {
      unawaited(_readDeviceZone());
    }
  }

  Future<void> _readDeviceZone() async {
    final zone = await ref.read(servicesProvider).locator.deviceZoneId();
    if (mounted) setState(() => _zone = _typedZone = zone);
  }

  @override
  void dispose() {
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    double parse(TextEditingController c) =>
        double.tryParse(c.text.trim().replaceAll(',', '.')) ?? double.nan;
    final point = GeoPoint.tryCreate(parse(_latitude), parse(_longitude));
    final AppServices(:zones, :cities) = ref.read(servicesProvider);
    final typed = _asZone(_typedZone);
    final zone = [
      _zone,
      ...zones.zoneIds,
    ].where((z) => z.toLowerCase() == typed).firstOrNull;
    setState(() {
      _invalid = point is Err;
      _isZoneUnknown = zone == null;
    });
    if (point case Ok(:final value) when zone != null) {
      final near = await cities.nearest(value);
      await widget.onPicked(
        Place(
          point: value,
          zoneId: zone,
          name:
              near?.name ??
              '${value.latitude.toStringAsFixed(2)}, '
                  '${value.longitude.toStringAsFixed(2)}',
          arabicName: near?.arabicName,
          countryCode: near?.countryCode,
          source: LocationSource.manual,
        ),
      );
    }
  }

  static String _asZone(String text) =>
      text.trim().toLowerCase().replaceAll(' ', '_');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const keyboard = TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    );
    InputDecoration decoration(String label) =>
        InputDecoration(labelText: label);
    final zones = ref.watch(servicesProvider).zones.zoneIds;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _latitude,
            keyboardType: keyboard,
            textDirection: TextDirection.ltr,
            decoration: decoration(l10n.latitude),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _longitude,
            keyboardType: keyboard,
            textDirection: TextDirection.ltr,
            decoration: decoration(l10n.longitude),
          ),
          const SizedBox(height: 12),
          Autocomplete<String>(
            key: ValueKey(_zone),
            initialValue: TextEditingValue(text: _zone),
            optionsBuilder: (value) => zones.where(
              (z) => z.toLowerCase().contains(_asZone(value.text)),
            ),
            onSelected: (zone) => setState(() {
              _zone = _typedZone = zone;
              _isZoneUnknown = false;
            }),
            fieldViewBuilder: (_, controller, focus, _) => TextField(
              controller: controller,
              focusNode: focus,
              textDirection: TextDirection.ltr,
              onChanged: (text) => _typedZone = text,
              decoration: decoration(l10n.timeZone).copyWith(
                errorText: _isZoneUnknown ? l10n.timeZoneUnknown : null,
              ),
            ),
          ),
          if (_invalid)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.invalidCoordinates,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: () => unawaited(_save()),
            child: Text(l10n.useCoordinates),
          ),
        ],
      ),
    );
  }
}
