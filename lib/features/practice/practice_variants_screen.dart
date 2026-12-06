import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/neighbor_practice_screen.dart';
import 'package:globsi/features/practice/practice_labels.dart';
import 'package:globsi/features/practice/practice_screen.dart';
import 'package:material_ui/material_ui.dart';

/// A practice entry with several question types (e.g. name the flag / pick
/// the flag). Shows the screen of the chosen type; its setup page switches
/// between them. The last choice is remembered.
class PracticeVariantsScreen extends ConsumerStatefulWidget {
  const new({required this.initial, this.random, super.key});

  /// Any mode of the group; the remembered choice wins.
  final PracticeMode initial;
  final Random? random;

  @override
  ConsumerState<PracticeVariantsScreen> createState() =>
      _PracticeVariantsScreenState();
}

class _PracticeVariantsScreenState
    extends ConsumerState<PracticeVariantsScreen> {
  late final List<PracticeMode> _group = widget.initial.variants;
  late final String _prefKey = 'practiceType.${_group.first.name}';

  late PracticeMode _mode = _restore();

  PracticeMode _restore() {
    final saved = ref.read(sharedPreferencesProvider).stringOrNull(_prefKey);
    return _group.where((m) => m.name == saved).firstOrNull ?? widget.initial;
  }

  void _select(PracticeMode mode) {
    setState(() => _mode = mode);
    unawaited(
      ref.read(sharedPreferencesProvider).setString(_prefKey, mode.name),
    );
  }

  @override
  Widget build(BuildContext context) => _mode == PracticeMode.neighbors
      ? NeighborPracticeScreen(
          key: const ValueKey(PracticeMode.neighbors),
          random: widget.random,
          onTypeChanged: _select,
        )
      : PracticeScreen(
          key: ValueKey(_mode),
          mode: _mode,
          random: widget.random,
          onTypeChanged: _select,
        );
}
