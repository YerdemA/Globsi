import 'package:material_ui/material_ui.dart';

enum OptionFeedback { none, correct, wrong, dimmed }

/// Answer colors that read well in light and dark themes.
abstract final class AnswerColors {
  static Color correct(Brightness b) =>
      b == Brightness.dark ? const Color(0xFF81C784) : const Color(0xFF2E7D32);

  static Color wrong(ColorScheme scheme) => scheme.error;
}

/// A full-width answer choice, lettered A–D like an exam paper. After
/// answering, the letter turns into ✓ or ✗ and the colors change, so it does
/// not rely on color alone.
class OptionButton extends StatelessWidget {
  const new({
    required this.label,
    required this.feedback,
    required this.onPressed,
    this.index,
    super.key,
  });

  final String label;

  /// Position among the options, for the letter.
  final int? index;
  final OptionFeedback feedback;

  /// `null` once the question is answered.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color? accent, IconData? icon) = switch (feedback) {
      OptionFeedback.correct => (
        AnswerColors.correct(theme.brightness),
        Icons.check,
      ),
      OptionFeedback.wrong => (AnswerColors.wrong(scheme), Icons.close),
      OptionFeedback.none || OptionFeedback.dimmed => (null, null),
    };
    final dimmed = feedback == OptionFeedback.dimmed;
    final ink = dimmed
        ? scheme.onSurface.withValues(alpha: 0.6)
        : scheme.onSurface;
    final index = this.index;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
        backgroundColor: scheme.surfaceContainerHigh,
        foregroundColor: scheme.onSurface,
        disabledBackgroundColor: accent == null
            ? scheme.surfaceContainerLow
            : Color.alphaBlend(
                accent.withValues(alpha: 0.16),
                scheme.surfaceContainerLow,
              ),
        side: accent == null ? null : BorderSide(color: accent, width: 2),
      ),
      child: Row(
        spacing: 12,
        children: [
          if (index != null || icon != null)
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent ?? (dimmed ? null : scheme.surface),
                borderRadius: BorderRadius.circular(9),
              ),
              child: icon != null
                  ? Icon(icon, size: 22, color: scheme.surface)
                  : ExcludeSemantics(
                      child: Text(
                        String.fromCharCode(65 + index!),
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
            ),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
