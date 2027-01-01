import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/alarms/presentation/alarms_screen.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/presentation/home_widget_settings_view.dart';
import 'package:ascend/features/notifications/presentation/prayer_screen.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:ascend/features/onboarding_permissions/presentation/onboarding_screen.dart';
import 'package:ascend/features/onboarding_permissions/presentation/reliability_screen.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times_screen.dart';
import 'package:ascend/features/prayer_times/presentation/home_screen.dart';
import 'package:ascend/features/prayer_times/presentation/month_screen.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/settings/presentation/settings_screen.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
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
          _branch('/', const HomeScreen(), [
            // Launcher shortcuts open these, and Back then finds the prayers
            // below them.
            GoRoute(
              path: 'qibla',
              parentNavigatorKey: root,
              builder: (_, _) => const QiblaScreen(),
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
        path: '/prayer/:name',
        redirect: (_, state) =>
            reminderSubjectNames.contains(state.pathParameters['name'])
            ? null
            : SettingsSection.notifications.path,
        builder: (_, state) => PrayerScreen(state.pathParameters['name']!),
      ),
    ],
  );
}

SettingsSection? _section(GoRouterState state) =>
    SettingsSection.values.asNameMap()[state.pathParameters['name']];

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

  static const _home = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = shell.currentIndex;
    // In the order of the branches. The icons keep their style; the marker
    // behind one shows which page is open.
    final pages = [
      (Glyph.clock, l10n.navPrayers),
      (Glyph.alarm, l10n.navAlarms),
      (Glyph.gear, l10n.navSettings),
    ];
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
                    onDestinationSelected: open,
                    destinations: [
                      for (final (index, (glyph, label)) in pages.indexed)
                        NavigationRailDestination(
                          icon: NavIcon(glyph, selected: index == current),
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
              extendBody: true,
              body: Builder(
                builder: (context) {
                  final media = MediaQuery.of(context);
                  return MediaQuery(
                    // Buttons that float look at this one, and would end up
                    // below the bar.
                    data: media.copyWith(
                      viewPadding: media.viewPadding.copyWith(
                        bottom: media.padding.bottom,
                      ),
                    ),
                    child: body,
                  );
                },
              ),
              bottomNavigationBar: _FloatingBar(
                child: NavigationBar(
                  height: 64,
                  backgroundColor: Colors.transparent,
                  selectedIndex: current,
                  onDestinationSelected: open,
                  destinations: [
                    for (final (index, (glyph, label)) in pages.indexed)
                      NavigationDestination(
                        icon: NavIcon(glyph, selected: index == current),
                        label: label,
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Lifts the bar off the edge of the screen, and lets the page show around it.
class _FloatingBar extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.only(bottom: Space.md),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            // The only thing that lies above the page, and not on it.
            elevation: 3,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            // Three words have to fit between the round ends.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
