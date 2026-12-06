import 'dart:math';

import 'package:flutter/widgets.dart';

/// A page that normally fills the screen (a picture or globe takes what
/// the fixed parts leave) but scrolls when space is short: large text or a
/// small screen. [builder] gets `scrolls`: when `true`, the column is in a
/// scroll view and must not use Expanded; give the picture `pictureHeight`
/// instead.
class FillOrScroll extends StatelessWidget {
  const new({required this.builder, this.minHeight = 560, super.key});

  /// Height the page needs at normal text size; scaled with the text.
  final double minHeight;
  final Widget Function(
    BuildContext context,
    bool scrolls,
    double pictureHeight,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scrolls = constraints.maxHeight < minHeight * scale;
        final picture = max(200, constraints.maxHeight * 0.45).toDouble();
        final page = builder(context, scrolls, picture);
        return scrolls ? SingleChildScrollView(child: page) : page;
      },
    );
  }
}
