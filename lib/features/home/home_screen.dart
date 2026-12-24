import 'dart:async';

import 'package:globsi/app/mode_art.dart';
import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/ui/globsi_wordmark.dart';
import 'package:globsi/features/home/daily_card.dart';
import 'package:globsi/features/home/mode_card.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Four sections, each with its own colors: today's questions, learning,
/// practice and team mode. Cards of different sizes interlock; with large
/// text or on a very narrow screen they become a plain list.
class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      bottomNavigationBar: const AdBanner(),
      appBar: AppBar(
        title: const GlobsiWordmark(fontSize: 30),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: l10n.statsTitle,
            onPressed: () => unawaited(context.push(Routes.stats)),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settings,
            onPressed: () => unawaited(context.push(Routes.settings)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final large = scale > 1.3 || constraints.maxWidth < 320;
            final sections = _Sections(l10n, large: large, scale: scale);
            final brightness = Theme.of(context).brightness;
            // Tablets and desktop: practice on the right, the rest on the
            // left.
            final wide = constraints.maxWidth >= 840;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1100 : 620),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 28,
                          children: [
                            Expanded(
                              child: _column([
                                sections.daily,
                                sections.learn,
                                sections.team,
                              ]),
                            ),
                            Expanded(
                              child: sections.practice(
                                brightness,
                                stretch: 1.29,
                              ),
                            ),
                          ],
                        )
                      : _column([
                          sections.daily,
                          sections.learn,
                          sections.practice(brightness),
                          sections.team,
                        ]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _column(List<Widget> sections) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 28,
    children: sections,
  );
}

class _Sections {
  const new(this.l10n, {required this.large, required this.scale});

  final AppLocalizations l10n;
  final bool large;
  final double scale;

  static const double _gap = 10;

  /// Card height at the current text size.
  double _h(double height) => height * scale.clamp(1, 1.3);

  Widget get daily => _Section(
    title: l10n.menuDaily,
    children: [DailyCard(large: large)],
  );

  Widget get learn {
    final explore = ModeCard(
      title: l10n.menuExplore,
      subtitle: l10n.menuExploreSubtitle,
      route: Routes.explore,
      colors: ModeColors.explore,
      large: large,
      big: true,
      art: MapArt(
        colors: ModeColors.explore,
        camera: const GlobeCamera(centerLat: 24, centerLon: 28),
        ocean: ModeColors.explore.accent2,
        selectedId: 'TR',
        // A globe rising from the lower corner.
        viewport: (size) {
          final d = size.width * 1.5;
          return Rect.fromLTWH(size.width * -0.12, 78 - d * 0.05, d, d);
        },
      ),
    );
    final flags = ModeCard(
      title: l10n.menuFlagsLearn,
      subtitle: l10n.menuFlagsLearnSubtitle,
      showSubtitle: false,
      route: Routes.flagsLearn,
      colors: ModeColors.flags,
      large: large,
      art: const FlagsArt(['TR', 'KE', 'KR', 'CA', 'BT', 'MX'], flagWidth: 80),
    );
    final turkey = ModeCard(
      title: l10n.menuTurkeyMap,
      subtitle: l10n.menuTurkeyMapSubtitle,
      showSubtitle: false,
      route: Routes.turkeyMap,
      colors: ModeColors.turkey,
      large: large,
      art: MapArt(
        colors: ModeColors.turkey,
        turkey: true,
        camera: const GlobeCamera(centerLat: 39, centerLon: 35.3, zoom: 7.2),
        viewport: (size) => Rect.fromLTWH(
          size.width * 0.02,
          size.height - size.width * 0.72,
          size.width,
          size.width,
        ),
      ),
    );
    return _Section(
      title: l10n.menuSectionLearn,
      children: large
          ? [explore, flags, turkey]
          : [
              SizedBox(
                height: _h(276),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    Expanded(flex: 11, child: explore),
                    Expanded(
                      flex: 9,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: _gap,
                        children: [
                          Expanded(flex: 11, child: flags),
                          Expanded(flex: 10, child: turkey),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
    );
  }

  /// [stretch] makes the cards taller (beside the other sections).
  Widget practice(Brightness brightness, {double stretch = 1}) {
    final colors = ModeColors.practice(brightness);
    ModeCard card(
      PracticeMode mode,
      String title,
      String subtitle,
      String route, {
      bool showSubtitle = false,
    }) => ModeCard(
      title: title,
      subtitle: subtitle,
      showSubtitle: showSubtitle,
      route: route,
      colors: colors,
      large: large,
      art: PracticeArt(mode),
    );
    final map = card(
      PracticeMode.map,
      l10n.menuMapPractice,
      l10n.menuMapPracticeSubtitle,
      Routes.mapPractice,
    );
    final flag = card(
      PracticeMode.flag,
      l10n.menuFlagPractice,
      l10n.menuFlagPracticeSubtitle,
      Routes.flagPractice,
    );
    final capital = card(
      PracticeMode.capital,
      l10n.menuCapitalPractice,
      l10n.menuCapitalPracticeSubtitle,
      Routes.capitalPractice,
    );
    final football = card(
      PracticeMode.football,
      l10n.menuFootball,
      l10n.menuFootballSubtitle,
      Routes.footballPractice,
    );
    final neighbors = card(
      PracticeMode.neighbors,
      l10n.menuNeighborPractice,
      l10n.menuNeighborPracticeSubtitle,
      Routes.neighborPractice,
      showSubtitle: true,
    );
    final find = card(
      PracticeMode.find,
      l10n.menuFindPractice,
      l10n.menuFindPracticeSubtitle,
      Routes.findPractice,
    );
    final exam = ModeCard(
      title: l10n.menuExam,
      subtitle: l10n.menuExamSubtitle,
      route: Routes.exam,
      colors: colors,
      large: large,
      art: ExamArt(colors: colors),
    );
    Widget row(double height, int leftFlex, Widget left, Widget right) =>
        SizedBox(
          height: _h(height * stretch),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              Expanded(flex: leftFlex, child: left),
              Expanded(flex: 20 - leftFlex, child: right),
            ],
          ),
        );
    return _Section(
      title: l10n.menuSectionPractice,
      children: large
          ? [map, flag, capital, neighbors, football, find, exam]
          : [
              row(148, 12, map, flag),
              row(
                236,
                8,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    Expanded(child: capital),
                    Expanded(child: football),
                  ],
                ),
                neighbors,
              ),
              row(156, 12, exam, find),
            ],
    );
  }

  Widget get team {
    final card = ModeCard(
      title: l10n.menuTeamCard,
      subtitle: l10n.menuTeamCardHint,
      route: Routes.party,
      colors: ModeColors.team,
      large: large,
      big: true,
      art: const TeamArt(),
    );
    return _Section(
      title: l10n.menuParty,
      children: [if (large) card else SizedBox(height: _h(164), child: card)],
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _Sections._gap,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      ...children,
    ],
  );
}
