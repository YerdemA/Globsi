import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/app/theme.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Today's questions as a tear-off calendar page: the date, whether it is
/// done, and the last seven days.
class DailyCard extends ConsumerWidget {
  const new({this.large = false, super.key});

  /// Large text: the date and the week go above and below the words.
  final bool large;

  static const ModeColors _colors = ModeColors.daily;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final history = ref.watch(dailyProvider);
    final now = ref.read(todayProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final score = history.scoreOn(today);
    final streak = history.streak(today);
    final title = score == null
        ? l10n.menuDailyCard
        : l10n.menuDailyCardDone(score, DailyChallenge.modeMix.length);
    final hint = score == null
        ? l10n.menuDailyCardHint
        : l10n.menuDailyCardTomorrow;

    final date = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat.MMMM(l10n.localeName).format(today),
          style: text.titleSmall?.copyWith(color: _colors.field),
        ),
        Text(
          '${today.day}',
          style: text.displayMedium?.copyWith(color: _colors.field, height: 1),
        ),
        Text(
          DateFormat.EEEE(l10n.localeName).format(today),
          style: text.bodySmall?.copyWith(color: _colors.field),
        ),
      ],
    );
    final leaf = DecoratedBox(
      decoration: BoxDecoration(
        color: _colors.ink,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 96),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: date,
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: text.headlineSmall?.copyWith(color: _colors.ink)),
        const SizedBox(height: 4),
        Text(
          hint,
          style: text.bodyMedium?.copyWith(
            color: _colors.inkSoft,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        _Week(today: today, history: history),
        if (streak > 0) ...[
          const SizedBox(height: 6),
          Text(
            l10n.dailyStreak(streak),
            style: text.labelLarge?.copyWith(color: _colors.ink),
          ),
        ],
      ],
    );
    void open() {
      playSfx(context, Sfx.tap);
      unawaited(context.push(Routes.daily));
    }

    return Semantics(
      button: true,
      label: '${l10n.menuDaily}, $title, ${l10n.dailyStreak(streak)}',
      onTap: open,
      excludeSemantics: true,
      child: Material(
        color: _colors.field,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [leaf, words],
                  )
                : Row(
                    spacing: 16,
                    children: [
                      leaf,
                      Expanded(child: words),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The last seven days, today last: filled when completed.
class _Week extends StatelessWidget {
  const new({required this.today, required this.history});

  final DateTime today;
  final DailyHistory history;

  @override
  Widget build(BuildContext context) {
    const colors = ModeColors.daily;
    return Row(
      spacing: 5,
      children: [
        for (var back = 6; back >= 0; back--)
          Expanded(
            child: Container(
              height: 10,
              constraints: const BoxConstraints(maxWidth: 34),
              decoration: BoxDecoration(
                color:
                    history.isDone(
                      DateTime(today.year, today.month, today.day - back),
                    )
                    ? colors.ink
                    : null,
                border: Border.all(
                  color: back == 0 ? colors.ink : colors.line,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
      ],
    );
  }
}
