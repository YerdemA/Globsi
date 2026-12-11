import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/globsi_wordmark.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      bottomNavigationBar: const AdBanner(),
      appBar: AppBar(
        title: const GlobsiWordmark(fontSize: 30),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: l10n.statsTitle,
            onPressed: () => context.push(Routes.stats),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sections = _sections(l10n, colors, _dailySubtitle(ref, l10n));
            final scale = MediaQuery.textScalerOf(context).scale(1);
            // Tablets and desktop: Practice on the right, the other two
            // sections on the left; cards keep their height.
            if (constraints.maxWidth >= 840) {
              final [learn, practice, exam, friends] = sections;
              final menu = Padding(
                padding: const EdgeInsets.all(16),
                child: _MenuLayout(
                  fill: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 20,
                          children: [learn, exam, friends],
                        ),
                      ),
                      Expanded(child: practice),
                    ],
                  ),
                ),
              );
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: SingleChildScrollView(child: menu),
                ),
              );
            }
            // Cards share the height; on short screens (or with large text)
            // they get a fixed height and the menu scrolls instead.
            // Cards and the 8 dp gap above each, section headers, the gaps
            // between sections and the padding.
            final needed =
                _cardCount * (_MenuCard.minHeight * scale + 8) +
                _sectionCount * 24 * scale +
                (_sectionCount - 1) * 20 +
                32;
            final fill = constraints.maxHeight >= needed;
            final menu = Padding(
              padding: const EdgeInsets.all(16),
              child: _MenuLayout(
                fill: fill,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: sections,
                ),
              ),
            );
            return ReadableWidth(
              child: fill ? menu : SingleChildScrollView(child: menu),
            );
          },
        ),
      ),
    );
  }

  static const _sectionCount = 4;
  static const _cardCount = 12;

  /// "Today's 10 questions", or today's score once played.
  static String _dailySubtitle(WidgetRef ref, AppLocalizations l10n) {
    final score = ref.watch(dailyProvider).scoreOn(ref.read(todayProvider)());
    return score == null
        ? l10n.menuDailySubtitle
        : l10n.menuDailyDone(score, DailyChallenge.modeMix.length);
  }

  List<Widget> _sections(
    AppLocalizations l10n,
    ColorScheme colors,
    String dailySubtitle,
  ) => [
    _MenuSection(
      label: l10n.menuSectionLearn,
      color: colors.primary,
      cards: [
        _MenuCard(
          icon: Icons.public,
          iconColor: colors.primary,
          title: l10n.menuExplore,
          subtitle: l10n.menuExploreSubtitle,
          route: Routes.explore,
        ),
        _MenuCard(
          icon: Icons.flag_outlined,
          iconColor: colors.primary,
          title: l10n.menuFlagsLearn,
          subtitle: l10n.menuFlagsLearnSubtitle,
          route: Routes.flagsLearn,
        ),
      ],
    ),
    _MenuSection(
      label: l10n.menuSectionPractice,
      color: colors.tertiary,
      cards: [
        _MenuCard(
          icon: Icons.today,
          iconColor: colors.tertiary,
          title: l10n.menuDaily,
          subtitle: dailySubtitle,
          route: Routes.daily,
        ),
        _MenuCard(
          icon: Icons.travel_explore,
          iconColor: colors.tertiary,
          title: l10n.menuMapPractice,
          subtitle: l10n.menuMapPracticeSubtitle,
          route: Routes.mapPractice,
        ),
        _MenuCard(
          icon: Icons.touch_app_outlined,
          iconColor: colors.tertiary,
          title: l10n.menuFindPractice,
          subtitle: l10n.menuFindPracticeSubtitle,
          route: Routes.findPractice,
        ),
        _MenuCard(
          icon: Icons.quiz_outlined,
          iconColor: colors.tertiary,
          title: l10n.menuFlagPractice,
          subtitle: l10n.menuFlagPracticeSubtitle,
          route: Routes.flagPractice,
        ),
        _MenuCard(
          icon: Icons.location_city,
          iconColor: colors.tertiary,
          title: l10n.menuCapitalPractice,
          subtitle: l10n.menuCapitalPracticeSubtitle,
          route: Routes.capitalPractice,
        ),
        _MenuCard(
          icon: Icons.hub_outlined,
          iconColor: colors.tertiary,
          title: l10n.menuNeighborPractice,
          subtitle: l10n.menuNeighborPracticeSubtitle,
          route: Routes.neighborPractice,
        ),
        _MenuCard(
          icon: Icons.sports_soccer,
          iconColor: colors.tertiary,
          title: l10n.menuFootball,
          subtitle: l10n.menuFootballSubtitle,
          route: Routes.footballPractice,
        ),
      ],
    ),
    _MenuSection(
      label: l10n.menuSectionExam,
      color: colors.error,
      cards: [
        _MenuCard(
          icon: Icons.map_outlined,
          iconColor: colors.error,
          title: l10n.menuTurkeyMap,
          subtitle: l10n.menuTurkeyMapSubtitle,
          route: Routes.turkeyMap,
        ),
        _MenuCard(
          icon: Icons.school_outlined,
          iconColor: colors.error,
          title: l10n.menuExam,
          subtitle: l10n.menuExamSubtitle,
          route: Routes.exam,
        ),
      ],
    ),
    _MenuSection(
      label: l10n.menuSectionFriends,
      color: colors.secondary,
      cards: [
        _MenuCard(
          icon: Icons.groups_outlined,
          iconColor: colors.secondary,
          title: l10n.menuParty,
          subtitle: l10n.menuPartySubtitle,
          route: Routes.party,
        ),
      ],
    ),
  ];
}

/// Tells the menu whether cards fill the screen or keep a fixed height.
class _MenuLayout extends InheritedWidget {
  const new({required this.fill, required super.child});

  final bool fill;

  static bool fillOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MenuLayout>()?.fill ?? true;

  @override
  bool updateShouldNotify(_MenuLayout old) => old.fill != fill;
}

class _MenuSection extends StatelessWidget {
  const new({required this.label, required this.color, required this.cards});

  final String label;
  final Color color;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: color),
            ),
          ),
        ),
        ...cards,
      ],
    );
    // Sections grow with their number of cards, so all cards match.
    return _MenuLayout.fillOf(context)
        ? Expanded(flex: cards.length * 10 + 3, child: column)
        : column;
  }
}

class _MenuCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String route;

  /// Height of a card when the menu scrolls (and the least it needs).
  static const double minHeight = 76;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card.filled(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          playSfx(context, Sfx.tap);
          unawaited(context.push(route));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            spacing: 20,
            children: [
              Icon(icon, size: 40, color: iconColor),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return _MenuLayout.fillOf(context)
        ? Expanded(child: card)
        : SizedBox(
            height: minHeight * MediaQuery.textScalerOf(context).scale(1),
            child: card,
          );
  }
}
