import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keyboard play (web and desktop): 1–4 pick an option, Enter confirms or
/// moves on. Space is left to the focused button or chip.
class QuestionKeys extends StatelessWidget {
  const new({
    required this.child,
    this.options = const [],
    this.onEnter,
    super.key,
  });

  /// Actions for keys 1, 2, … in order; `null` entries do nothing.
  final List<VoidCallback?> options;
  final VoidCallback? onEnter;
  final Widget child;

  static const List<LogicalKeyboardKey> _digits = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ];
  static const List<LogicalKeyboardKey> _numpad = [
    LogicalKeyboardKey.numpad1,
    LogicalKeyboardKey.numpad2,
    LogicalKeyboardKey.numpad3,
    LogicalKeyboardKey.numpad4,
    LogicalKeyboardKey.numpad5,
    LogicalKeyboardKey.numpad6,
    LogicalKeyboardKey.numpad7,
    LogicalKeyboardKey.numpad8,
    LogicalKeyboardKey.numpad9,
  ];

  @override
  Widget build(BuildContext context) {
    // A bare Focus, not CallbackShortcuts: that one adds a semantics node
    // which merges the page's texts into one label for screen readers.
    return Focus(
      autofocus: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final key = event.logicalKey;
        var index = _digits.indexOf(key);
        if (index < 0) index = _numpad.indexOf(key);
        if (index >= 0 && index < options.length) {
          final action = options[index];
          if (action == null) return KeyEventResult.ignored;
          action();
          return KeyEventResult.handled;
        }
        final enter = onEnter;
        if (enter != null &&
            (key == LogicalKeyboardKey.enter ||
                key == LogicalKeyboardKey.numpadEnter)) {
          enter();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
