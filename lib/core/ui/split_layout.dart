import 'package:flutter/widgets.dart';

/// Question pages on wide screens (landscape phones, tablets, desktop):
/// the picture (globe, flag) on the left, text and buttons on the right.
abstract final class SplitLayout {
  /// Whether [constraints] are wide enough to place them side by side.
  static bool isWide(BoxConstraints constraints) =>
      constraints.maxWidth >= 600 &&
      constraints.maxWidth > constraints.maxHeight;

  /// Width of the text and buttons column.
  static double sideWidth(BoxConstraints constraints) =>
      (constraints.maxWidth * 0.45).clamp(320, 480);

  /// [picture] on the left, [side] (scrolling) on the right.
  static Widget row(
    BoxConstraints constraints, {
    required Widget picture,
    required List<Widget> side,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: picture),
      SizedBox(
        width: sideWidth(constraints),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: side,
          ),
        ),
      ),
    ],
  );
}
