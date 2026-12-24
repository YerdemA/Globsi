import 'package:material_ui/material_ui.dart';

/// Colors of one mode's card and of the banner on its setup page: a flat
/// field, text on it, and the tones its drawing uses. Each section of the
/// home screen has its own family (amber, sea, indigo, coral).
class ModeColors {
  const new({
    required this.field,
    required this.ink,
    required this.inkSoft,
    required this.shape,
    required this.line,
    required this.accent,
    this.shape2,
    this.accent2,
  });

  /// Indigo that follows the theme, as the practice section is large.
  factory practice(Brightness brightness) => brightness == Brightness.dark
      ? const ModeColors(
          field: Color(0xFF29326A),
          ink: Colors.white,
          inkSoft: Color(0xFFC9D0F5),
          shape: Color(0xFF46539B),
          shape2: Color(0xFF3D4989),
          line: Color(0xFF29326A),
          accent: Color(0xFFFFC145),
          accent2: Color(0xFF8E9BE8),
        )
      : const ModeColors(
          field: Color(0xFFD9DFFB),
          ink: Color(0xFF171D4B),
          inkSoft: Color(0xFF414A85),
          shape: Color(0xFFB3BDF0),
          shape2: Color(0xFFBFC8F4),
          line: Color(0xFFD9DFFB),
          accent: Color(0xFFF08A24),
          accent2: Color(0xFF7582DC),
        );

  /// Card background.
  final Color field;

  /// Titles; [inkSoft] is for the line under them.
  final Color ink;
  final Color inkSoft;

  /// Land and other large shapes, with an optional second tone.
  final Color shape;
  final Color? shape2;

  /// Borders and thin lines.
  final Color line;

  /// What the drawing points at (the asked country), and what belongs to
  /// it (its neighbours).
  final Color accent;
  final Color? accent2;

  static const daily = ModeColors(
    field: Color(0xFFFFC145),
    ink: Color(0xFF241A00),
    inkSoft: Color(0xFF4F3B00),
    shape: Color(0xFF241A00),
    line: Color(0xFFC98E12),
    accent: Color(0xFF241A00),
  );

  static const explore = ModeColors(
    field: Color(0xFF0D4F75),
    ink: Colors.white,
    inkSoft: Color(0xFFCBE6F2),
    shape: Color(0xFF7CCBA2),
    shape2: Color(0xFFA5DBB0),
    line: Color(0xFF0D4F75),
    accent: Color(0xFFFFC145),
    accent2: Color(0xFF1C7AA8),
  );

  static const flags = ModeColors(
    field: Color(0xFF35D0C4),
    ink: Color(0xFF042E2B),
    inkSoft: Color(0xFF0A4541),
    shape: Color(0xFF1FA99E),
    line: Color(0xFF042E2B),
    accent: Color(0xFFFFC145),
  );

  static const turkey = ModeColors(
    field: Color(0xFFBFE8D4),
    ink: Color(0xFF07372F),
    inkSoft: Color(0xFF1C5247),
    shape: Color(0xFF6DBB9C),
    shape2: Color(0xFF86CBAF),
    line: Color(0xFFBFE8D4),
    accent: Color(0xFFE4572E),
    accent2: Color(0xFF2F8F87),
  );

  static const team = ModeColors(
    field: Color(0xFFFF7F66),
    ink: Color(0xFF360A00),
    inkSoft: Color(0xFF571607),
    shape: Color(0xFFFFB3A1),
    line: Color(0xFFD9583F),
    accent: Color(0xFF360A00),
  );
}
