import 'package:material_ui/material_ui.dart';

import '../game/board.dart';

abstract final class Palette {
  static const red = Color(0xFFE53935);
  static const redDark = Color(0xFFB71C1C);
  static const blue = Color(0xFF1E88E5);
  static const blueDark = Color(0xFF0D47A1);
  static const board = Color(0xFF263238);
  static const hole = Color(0xFFECEFF1);

  static Color of(int disc) => disc == Disc.red ? red : blue;
  static Color darkOf(int disc) => disc == Disc.red ? redDark : blueDark;
}
