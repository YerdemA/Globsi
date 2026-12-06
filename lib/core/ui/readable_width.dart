import 'package:flutter/widgets.dart';

/// Keeps text-heavy pages (menus, lists, forms) at a readable width on
/// tablets and desktop, centered; phones are not affected.
class ReadableWidth extends StatelessWidget {
  const new({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
