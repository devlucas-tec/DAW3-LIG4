import 'package:shared_preferences/shared_preferences.dart';

/// Placar de vitórias, salvo no aparelho para não se perder ao fechar o app.
class Scoreboard {
  Scoreboard({this.humanWins = 0, this.cpuWins = 0, this.draws = 0});

  int humanWins;
  int cpuWins;
  int draws;

  static const _kHuman = 'placar_humano';
  static const _kCpu = 'placar_cpu';
  static const _kDraws = 'placar_empates';

  static Future<Scoreboard> load() async {
    final prefs = await SharedPreferences.getInstance();
    return Scoreboard(
      humanWins: prefs.getInt(_kHuman) ?? 0,
      cpuWins: prefs.getInt(_kCpu) ?? 0,
      draws: prefs.getInt(_kDraws) ?? 0,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kHuman, humanWins);
    await prefs.setInt(_kCpu, cpuWins);
    await prefs.setInt(_kDraws, draws);
  }

  void reset() {
    humanWins = 0;
    cpuWins = 0;
    draws = 0;
  }
}
