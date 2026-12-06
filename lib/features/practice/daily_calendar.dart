import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A month grid; completed days are filled and carry a check mark (not
/// color alone), today is outlined.
class DailyCalendar extends StatelessWidget {
  const new({
    required this.month,
    required this.today,
    required this.history,
    super.key,
  });

  /// Any day of the month to show.
  final DateTime month;
  final DateTime today;
  final DailyHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = l10n.localeName;

    final first = DateTime(month.year, month.month);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    // Blank cells before day 1, starting the week on the locale's first day.
    final firstWeekday = material.firstDayOfWeekIndex; // 0 = Sunday
    final leading = (first.weekday % 7 - firstWeekday) % 7;
    final weekdays = [
      for (var i = 0; i < 7; i++)
        material.narrowWeekdays[(firstWeekday + i) % 7],
    ];

    Widget cell(int day) {
      final date = DateTime(month.year, month.month, day);
      final done = history.isDone(date);
      final isToday = DateUtils.isSameDay(date, today);
      final label = dailyDayLabel(
        l10n,
        DateFormat.yMMMMd(locale).format(date),
        history,
        date,
      );
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? scheme.primary : null,
            border: isToday
                ? Border.all(color: scheme.tertiary, width: 2)
                : null,
          ),
          alignment: Alignment.center,
          child: done
              ? Icon(Icons.check, size: 18, color: scheme.onPrimary)
              : Text(
                  '$day',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: date.isAfter(today)
                        ? scheme.onSurface.withValues(alpha: 0.4)
                        : null,
                  ),
                ),
        ),
      );
    }

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              DateFormat.yMMMM(locale).format(first),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final w in weekdays)
                  ExcludeSemantics(
                    child: Center(
                      child: Text(
                        w,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                for (var i = 0; i < leading; i++) const SizedBox.shrink(),
                for (var d = 1; d <= days; d++) cell(d),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The text of a calendar cell for screen readers.
String dailyDayLabel(
  AppLocalizations l10n,
  String date,
  DailyHistory history,
  DateTime day,
) {
  final score = history.scoreOn(day);
  return score == null
      ? l10n.dailyDayOpen(date)
      : l10n.dailyDayDone(date, score, DailyChallenge.modeMix.length);
}
