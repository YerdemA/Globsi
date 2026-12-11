import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/features/flags_learn/flags_learn_screen.dart';
import 'package:globsi/features/globe/globe_screen.dart';
import 'package:globsi/features/home/home_screen.dart';
import 'package:globsi/features/party/party_screen.dart';
import 'package:globsi/features/practice/daily_screen.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/flag_practice_screen.dart';
import 'package:globsi/features/practice/map_practice_screen.dart';
import 'package:globsi/features/practice/practice_screen.dart';
import 'package:globsi/features/practice/practice_variants_screen.dart';
import 'package:globsi/features/settings/privacy_policy_screen.dart';
import 'package:globsi/features/settings/settings_screen.dart';
import 'package:globsi/features/stats/stats_screen.dart';
import 'package:globsi/features/turkey/exam_screen.dart';
import 'package:globsi/features/turkey/turkey_explore_screen.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const home = '/';
  static const explore = '/explore';
  static const flagsLearn = '/flags';
  static const mapPractice = '/practice/map';
  static const flagPractice = '/practice/flags';
  static const neighborPractice = '/practice/neighbors';
  static const capitalPractice = '/practice/capitals';
  static const findPractice = '/practice/find';
  static const daily = '/daily';
  static const footballPractice = '/practice/football';
  static const party = '/party';
  static const turkeyMap = '/turkey';
  static const exam = '/exam';
  static const settings = '/settings';
  static const stats = '/stats';
  static const privacy = '/settings/privacy';

  /// Explore, focused on country [id].
  static String exploreCountry(String id) =>
      Uri(path: explore, queryParameters: {'focus': id}).toString();
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'explore',
            builder: (context, state) =>
                GlobeScreen(focusId: state.uri.queryParameters['focus']),
          ),
          GoRoute(
            path: 'flags',
            builder: (context, state) => const FlagsLearnScreen(),
          ),
          GoRoute(
            path: 'practice/map',
            builder: (context, state) => const MapPracticeScreen(),
          ),
          GoRoute(
            path: 'practice/flags',
            builder: (context, state) => const FlagPracticeScreen(),
          ),
          GoRoute(
            path: 'practice/football',
            builder: (context, state) =>
                const PracticeScreen(mode: PracticeMode.football),
          ),
          GoRoute(
            path: 'practice/find',
            builder: (context, state) =>
                const PracticeScreen(mode: PracticeMode.find),
          ),
          GoRoute(
            path: 'practice/capitals',
            builder: (context, state) =>
                const PracticeScreen(mode: PracticeMode.capital),
          ),
          GoRoute(
            path: 'practice/neighbors',
            builder: (context, state) =>
                const PracticeVariantsScreen(initial: PracticeMode.neighbors),
          ),
          GoRoute(
            path: 'daily',
            builder: (context, state) => const DailyScreen(),
          ),
          GoRoute(
            path: 'party',
            builder: (context, state) => const PartyScreen(),
          ),
          GoRoute(
            path: 'turkey',
            builder: (context, state) => const TurkeyExploreScreen(),
          ),
          GoRoute(
            path: 'exam',
            builder: (context, state) => const ExamScreen(),
          ),
          GoRoute(
            path: 'stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'privacy',
                builder: (context, state) => const PrivacyPolicyScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
