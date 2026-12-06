import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/localized_names.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/stats/badges.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// All badges with progress, recomputed when stats or daily results change.
final badgesProvider = Provider<List<BadgeProgress>>(
  (ref) => computeBadges(
    stats: ref.watch(statsProvider),
    daily: ref.watch(dailyProvider),
    countries: ref.watch(countryCatalogProvider).value?.countries ?? const [],
  ),
);

extension BadgeLabels on BadgeProgress {
  String title(AppLocalizations l10n) => switch (kind) {
    BadgeKind.firstRound => l10n.badgeFirstRound,
    BadgeKind.rounds => l10n.badgeRounds(target),
    BadgeKind.correctAnswers => l10n.badgeCorrect(target),
    BadgeKind.perfectRound => l10n.badgePerfect,
    BadgeKind.continentFlags => l10n.badgeContinentFlags(
      continent!.label(l10n),
    ),
    BadgeKind.worldFlags => l10n.badgeWorldFlags,
    BadgeKind.mapCountries => l10n.badgeMap,
    BadgeKind.capitals => l10n.badgeCapitals,
    BadgeKind.neighbors => l10n.badgeNeighbors,
    BadgeKind.dailyStreak => l10n.badgeStreak(target),
  };

  String description(AppLocalizations l10n) => switch (kind) {
    BadgeKind.firstRound => l10n.badgeFirstRoundDesc,
    BadgeKind.rounds => l10n.badgeRoundsDesc(target),
    BadgeKind.correctAnswers => l10n.badgeCorrectDesc(target),
    BadgeKind.perfectRound => l10n.badgePerfectDesc,
    BadgeKind.continentFlags => l10n.badgeContinentFlagsDesc(
      continent!.label(l10n),
    ),
    BadgeKind.worldFlags => l10n.badgeWorldFlagsDesc,
    BadgeKind.mapCountries => l10n.badgeMapDesc(target),
    BadgeKind.capitals => l10n.badgeCapitalsDesc(target),
    BadgeKind.neighbors => l10n.badgeNeighborsDesc(target),
    BadgeKind.dailyStreak => l10n.badgeStreakDesc(target),
  };

  IconData get icon => switch (kind) {
    BadgeKind.firstRound => Icons.play_circle_outline,
    BadgeKind.rounds => Icons.repeat,
    BadgeKind.correctAnswers => Icons.check_circle_outline,
    BadgeKind.perfectRound => Icons.star_outline,
    BadgeKind.continentFlags => Icons.flag_outlined,
    BadgeKind.worldFlags => Icons.public,
    BadgeKind.mapCountries => Icons.travel_explore,
    BadgeKind.capitals => Icons.location_city,
    BadgeKind.neighbors => Icons.hub_outlined,
    BadgeKind.dailyStreak => Icons.local_fire_department,
  };
}

/// A badge: icon in a circle (filled once earned, a lock otherwise), name
/// and progress. The description is read out and shown on long press.
class BadgeTile extends StatelessWidget {
  const new({required this.badge, super.key});

  final BadgeProgress badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final earned = badge.earned;
    final progress = l10n.badgeProgress(badge.current, badge.target);
    return Tooltip(
      message: badge.description(l10n),
      triggerMode: TooltipTriggerMode.tap,
      child: Semantics(
        label:
            '${badge.title(l10n)}. ${badge.description(l10n)}. '
            '${earned ? '' : progress}',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            spacing: 4,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: earned
                        ? scheme.tertiaryContainer
                        : scheme.surfaceContainerHighest,
                    child: Icon(
                      badge.icon,
                      size: 28,
                      color: earned
                          ? scheme.onTertiaryContainer
                          : scheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  if (earned)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Icon(
                        Icons.check_circle,
                        size: 20,
                        color: scheme.tertiary,
                      ),
                    )
                  else
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Icon(
                        Icons.lock,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              Text(
                badge.title(l10n),
                style: theme.textTheme.labelMedium,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (!earned)
                Text(
                  progress,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
