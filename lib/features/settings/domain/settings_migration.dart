/// Brings settings saved by an earlier version up to the current schema, so
/// every choice the user made is kept. Throws on malformed input.
Map<String, Object?> migrateSettings(Map<String, Object?> json) =>
    switch (json['schema']) {
      1 => _toVersion7(
        _toVersion6(_toVersion5(_toVersion4(_toVersion3(_toVersion2(json))))),
      ),
      2 => _toVersion7(
        _toVersion6(_toVersion5(_toVersion4(_toVersion3(json)))),
      ),
      3 => _toVersion7(_toVersion6(_toVersion5(_toVersion4(json)))),
      4 => _toVersion7(_toVersion6(_toVersion5(json))),
      5 => _toVersion7(_toVersion6(json)),
      6 => _toVersion7(json),
      _ => json,
    };

/// Version 7 begins the week on Friday. Saturday was the default before and was
/// saved for everyone. The other times show again, because the button that hid
/// them is gone.
Map<String, Object?> _toVersion7(Map<String, Object?> json) {
  final display = {...json['display']! as Map<String, Object?>};
  return {
    ...json,
    'schema': 7,
    'display': {
      ...display,
      if (display['firstWeekday'] == DateTime.saturday)
        'firstWeekday': DateTime.friday,
      'showsOtherTimes': true,
    },
  };
}

/// Version 6 had one more choice of the accent, which is gone again. Settings
/// that still name it are read without it.
Map<String, Object?> _toVersion6(Map<String, Object?> json) => {
  ...json,
  'schema': 6,
};

/// Version 5 follows the clock of the phone. Before, 24 hours were the default,
/// so only whoever had turned them off had made a choice.
Map<String, Object?> _toVersion5(Map<String, Object?> json) {
  final display = {...json['display']! as Map<String, Object?>};
  final had12Hours = display.remove('use24Hour') == false;
  return {
    ...json,
    'schema': 5,
    'display': {...display, 'clock': had12Hours ? 'twelveHours' : 'system'},
  };
}

/// Version 4 puts the city beside the date in the countdown notification. It
/// was off unless the user had found the option.
Map<String, Object?> _toVersion4(Map<String, Object?> json) {
  final notifications = json['notifications']! as Map<String, Object?>;
  return {
    ...json,
    'schema': 4,
    'notifications': {
      ...notifications,
      'persistent': {
        ...notifications['persistent']! as Map<String, Object?>,
        'place': true,
      },
    },
  };
}

/// Version 3 made monochrome one of the accent colours. It was a switch that
/// overrode the accent and the wallpaper.
Map<String, Object?> _toVersion3(Map<String, Object?> json) {
  final appearance = {...json['appearance']! as Map<String, Object?>};
  final wasMonochrome = appearance.remove('monochrome') == true;
  return {
    ...json,
    'schema': 3,
    'appearance': {
      ...appearance,
      if (wasMonochrome) ...{'dynamicColor': false, 'seedColor': 0xFF000000},
    },
  };
}

/// Version 2 replaced the small, medium and large text presets with sizes and
/// added volumes and the animation speed.
Map<String, Object?> _toVersion2(Map<String, Object?> json) {
  Map<String, Object?> section(String key) => {
    ...json[key]! as Map<String, Object?>,
  };

  // Notifications have the system's own text size since then.
  final notifications = section('notifications')..remove('textSize');
  return {
    ...json,
    'schema': 2,
    'appearance': {...section('appearance'), 'animationSpeed': 100},
    'notifications': {...notifications, 'adhanVolume': 100},
    'alarmDefaults': {...section('alarmDefaults'), 'volume': 100},
    if (json.containsKey('widget'))
      'widget': {
        ...section('widget'),
        'textSize': switch (section('widget')['textSize']) {
          'small' => 14,
          'large' => 19,
          _ => 16,
        },
      },
  };
}
