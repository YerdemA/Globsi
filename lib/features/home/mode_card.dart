import 'dart:async';

import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/app/theme.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A mode on the home screen: a flat color field with its name at the top
/// left and a drawing that runs off the other edges.
///
/// With a bounded height the card fills it; otherwise ([large] text) it is
/// as tall as its text and leaves the drawing out.
class ModeCard extends StatelessWidget {
  const new({
    required this.title,
    required this.route,
    required this.colors,
    this.subtitle,
    this.showSubtitle = true,
    this.art,
    this.large = false,
    this.big = false,
    super.key,
  });

  final String title;

  /// Always read out; drawn when [showSubtitle] (small cards have no room).
  final String? subtitle;
  final bool showSubtitle;
  final String route;
  final ModeColors colors;
  final Widget? art;

  /// Large text: no drawing, height by content.
  final bool large;

  /// The section's lead card: a bigger title.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = this.subtitle;
    final words = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Flexible(
            child: Text(
              title,
              style: (big ? text.headlineSmall : text.titleLarge)?.copyWith(
                color: colors.ink,
              ),
            ),
          ),
          if (subtitle != null && (showSubtitle || large))
            Flexible(
              child: Text(
                subtitle,
                style: text.bodyMedium?.copyWith(
                  color: colors.inkSoft,
                  fontWeight: FontWeight.w500,
                  height: 1.25,
                ),
              ),
            ),
        ],
      ),
    );
    void open() {
      playSfx(context, Sfx.tap);
      unawaited(context.push(route));
    }

    return Semantics(
      button: true,
      label: subtitle == null ? title : '$title, $subtitle',
      onTap: open,
      excludeSemantics: true,
      child: Material(
        color: colors.field,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: large
              ? SizedBox(width: double.infinity, child: words)
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    ?art,
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: words,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
