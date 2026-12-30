import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/presentation/alarms_screen.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/athkar_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_screen.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/presentation/home_widget_settings_view.dart';
import 'package:ascend/features/notifications/presentation/reminder_rule_tile.dart';
import 'package:ascend/features/onboarding_permissions/presentation/onboarding_screen.dart';
import 'package:ascend/features/onboarding_permissions/presentation/reliability_screen.dart';
import 'package:ascend/features/prayer_times/presentation/day_screen.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times_screen.dart';
import 'package:ascend/features/prayer_times/presentation/home_screen.dart';
import 'package:ascend/features/prayer_times/presentation/month_screen.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_reader_screen.dart';
import 'package:ascend/features/quran/presentation/quran_screen.dart';
import 'package:ascend/features/settings/presentation/settings_screen.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:ascend/features/zad/presentation/challenge_screen.dart';
import 'package:ascend/features/zad/presentation/hifz_screen.dart';
import 'package:ascend/features/zad/presentation/hifz_session_screen.dart';
import 'package:ascend/features/zad/presentation/milestones_screen.dart';
import 'package:ascend/features/zad/presentation/zad_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter createRouter({required bool Function() onboarded}) {
  // The navigator that covers the navigation bar.
  final root = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: root,
    // A link that leads nowhere opens the prayers.
    onException: (_, _, router) => router.go('/'),
    redirect: (context, state) =>
        onboarded() || state.matchedLocation == '/welcome' ? null : '/welcome',
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Shell(shell: shell),
        branches: [
          _branch('/quran', const QuranScreen()),
          _branch('/athkar', const AthkarScreen(), [
            // Reminders open these, and Back then finds the others below.
            GoRoute(
              path: ':id',
              parentNavigatorKey: root,
              builder: (_, state) => _athkarReader(state),
            ),
          ]),
          _branch('/', const HomeScreen(), [
            // Launcher shortcuts open these, and Back then finds the prayers
            // below them.
            GoRoute(
              path: 'qibla',
              parentNavigatorKey: root,
              builder: (_, _) => const QiblaScreen(),
            ),
            GoRoute(
              path: 'tasbeeh',
              parentNavigatorKey: root,
              builder: (_, _) => const TasbeehScreen(),
            ),
            // Customizing a widget from the home screen leads here.
            GoRoute(
              path: 'widget/:kind',
              parentNavigatorKey: root,
              builder: (_, state) => SettingsSectionScreen(
                section: SettingsSection.widget,
                view: HomeWidgetSettingsView(
                  // Another widget begins anew.
                  key: ValueKey(state.pathParameters['kind']),
                  kind:
                      HomeWidget.values
                          .asNameMap()[state.pathParameters['kind']] ??
                      HomeWidget.next,
                ),
              ),
            ),
          ]),
          _branch('/alarms', const AlarmsScreen()),
          _branch('/settings', const SettingsScreen()),
        ],
      ),
      GoRoute(path: '/calendar', builder: (_, _) => const CalendarScreen()),
      GoRoute(path: '/moon', builder: (_, _) => const MoonScreen()),
      GoRoute(path: '/day', builder: (_, _) => const DayScreen()),
      GoRoute(path: '/month', builder: (_, _) => const MonthScreen()),
      GoRoute(
        path: '/forbidden-times',
        builder: (_, _) => const ForbiddenTimesScreen(),
      ),
      GoRoute(path: '/location', builder: (_, _) => const LocationScreen()),
      GoRoute(
        path: '/reliability',
        builder: (_, _) => const ReliabilityScreen(),
      ),
      GoRoute(
        path: '/section/:name',
        redirect: (_, state) => _section(state) == null ? '/settings' : null,
        builder: (_, state) => SettingsSectionScreen(section: _section(state)!),
      ),
      GoRoute(
        path: '/reminder/:name',
        redirect: (_, state) =>
            reminderRuleNames.contains(state.pathParameters['name'])
            ? null
            : SettingsSection.notifications.path,
        builder: (_, state) =>
            ReminderRuleScreen(state.pathParameters['name']!),
      ),
      GoRoute(
        path: '/tasbeeh/:id',
        redirect: (_, state) =>
            tasbeehList.any((t) => t.id == state.pathParameters['id'])
            ? null
            : '/tasbeeh',
        builder: (_, state) =>
            TasbeehCounterScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/read-athkar/:id',
        builder: (_, state) => _athkarReader(state),
      ),
      GoRoute(path: '/zad', builder: (_, _) => const ZadScreen()),
      GoRoute(path: '/zad/hifz', builder: (_, _) => const HifzScreen()),
      GoRoute(
        path: '/zad/milestones',
        builder: (_, _) => const MilestonesScreen(),
      ),
      GoRoute(
        path: '/zad/challenge/:name',
        builder: (_, state) =>
            ChallengeScreen(name: state.pathParameters['name']!),
      ),
      GoRoute(
        path: '/zad/session',
        builder: (_, _) => const HifzSessionScreen(),
      ),
      GoRoute(path: '/read', builder: (_, _) => const QuranReaderScreen()),
      GoRoute(
        path: '/read/:surah/:ayah',
        redirect: (_, state) =>
            parseAyahRef(state.pathParameters) == null ? '/quran' : null,
        builder: (_, state) =>
            QuranReaderScreen(lookUp: parseAyahRef(state.pathParameters)),
      ),
    ],
  );
}

/// A link may lead from one set to another, which begins at its own place and
/// not at that of the one before.
AthkarReaderScreen _athkarReader(GoRouterState state) {
  final id = state.pathParameters['id']!;
  return AthkarReaderScreen(key: ValueKey(id), categoryId: id);
}

SettingsSection? _section(GoRouterState state) =>
    SettingsSection.values.asNameMap()[state.pathParameters['name']];

/// Null when there is no such verse. No surah is longer than the second.
AyahRef? parseAyahRef(Map<String, String> parameters) {
  final surah = int.tryParse(parameters['surah'] ?? '') ?? 0;
  final ayah = int.tryParse(parameters['ayah'] ?? '') ?? 0;
  return surah < 1 || surah > 114 || ayah < 1 || ayah > 286
      ? null
      : (surah: surah, ayah: ayah);
}

StatefulShellBranch _branch(
  String path,
  Widget screen, [
  List<RouteBase> above = const [],
]) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen, routes: above)],
);

class _Shell extends StatelessWidget {
  const new({required this.shell});
  final StatefulNavigationShell shell;

  /// Prayers sit in the middle, where either thumb reaches.
  static const _home = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = shell.currentIndex;
    // In the order of the branches. The icons keep their style; the marker
    // behind one shows which page is open.
    final pages = [
      (Glyph.book, Hue.green, l10n.navQuran),
      (Glyph.heart, Hue.rose, l10n.navAthkar),
      (Glyph.clock, Hue.teal, l10n.navPrayers),
      (Glyph.alarm, Hue.orange, l10n.navAlarms),
      (Glyph.gear, Hue.violet, l10n.navSettings),
    ];
    final marker = pages[current].$2.of(context).ground;
    void open(int index) =>
        shell.goBranch(index, initialLocation: index == current);
    // Tablets, unfolded phones and landscape: the width has room for the
    // pages beside the content, and the height has none to spare.
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final isLeftToRight = Directionality.of(context) == TextDirection.ltr;
    final body = TabFade(index: current, child: shell);
    return PopScope(
      // Back returns to the prayers before it leaves the app.
      canPop: current == _home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(_home);
      },
      child: isWide
          ? Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    scrollable: true,
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: current,
                    indicatorColor: marker,
                    onDestinationSelected: open,
                    destinations: [
                      for (final (index, (glyph, hue, label)) in pages.indexed)
                        NavigationRailDestination(
                          icon: NavIcon(
                            glyph,
                            hue: hue,
                            selected: index == current,
                          ),
                          label: Text(label),
                        ),
                    ],
                  ),
                  Expanded(
                    // The rail already keeps clear of its side of the screen.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft: isLeftToRight,
                      removeRight: !isLeftToRight,
                      child: body,
                    ),
                  ),
                ],
              ),
            )
          : Scaffold(
              body: body,
              bottomNavigationBar: NavigationBar(
                selectedIndex: current,
                indicatorColor: marker,
                onDestinationSelected: open,
                destinations: [
                  for (final (index, (glyph, hue, label)) in pages.indexed)
                    NavigationDestination(
                      icon: NavIcon(
                        glyph,
                        hue: hue,
                        selected: index == current,
                      ),
                      label: label,
                    ),
                ],
              ),
            ),
    );
  }
}
