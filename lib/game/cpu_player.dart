import 'dart:math';

import 'board.dart';

/// Nível de dificuldade da CPU: quantas jogadas à frente ela analisa.
enum Difficulty {
  easy('Fácil', depth: 2, randomChance: 0.35),
  medium('Médio', depth: 4, randomChance: 0),
  hard('Difícil', depth: 6, randomChance: 0);

  const Difficulty(this.label, {required this.depth, required this.randomChance});

  final String label;
  final int depth;

  /// Chance de a CPU fazer uma jogada aleatória (deixa o nível fácil "errar").
  final double randomChance;
}

/// Jogador controlado pelo computador (sempre azul).
///
/// Usa o algoritmo minimax na forma negamax com poda alfa-beta: simula as
/// próximas jogadas dos dois lados e escolhe a coluna com o melhor resultado
/// garantido. Quando a busca chega ao limite de profundidade, o tabuleiro é
/// avaliado por uma heurística que conta sequências abertas de 2 e 3 fichas.
class CpuPlayer {
  CpuPlayer({this.difficulty = Difficulty.medium, Random? random})
      : _random = random ?? Random();

  Difficulty difficulty;
  final Random _random;

  static const int _winScore = 1000000;

  /// Colunas do centro primeiro: são as mais valiosas e aceleram a poda.
  static const List<int> _columnOrder = [3, 2, 4, 1, 5, 0, 6];

  int chooseColumn(Board board, {int disc = Disc.blue}) {
    final playable = board.playableColumns;
    if (playable.isEmpty) {
      throw StateError('Não há colunas livres.');
    }

    final work = board.copy();
    final opponent = Disc.opponent(disc);

    // Ganhar agora vem antes de tudo, inclusive no nível fácil.
    for (final col in playable) {
      final row = work.drop(col, disc)!;
      final wins = work.connectsFrom(row, col);
      work.undo(col);
      if (wins) return col;
    }

    if (_random.nextDouble() < difficulty.randomChance) {
      // Mesmo jogando ao acaso, bloqueia uma vitória imediata do adversário.
      for (final col in playable) {
        final row = work.drop(col, opponent)!;
        final threat = work.connectsFrom(row, col);
        work.undo(col);
        if (threat) return col;
      }
      return playable[_random.nextInt(playable.length)];
    }

    var bestCol = playable.first;
    var bestScore = -_winScore * 10;
    var alpha = -_winScore * 10;
    const beta = _winScore * 10;

    for (final col in _columnOrder) {
      if (!work.canPlay(col)) continue;
      work.drop(col, disc);
      final score =
          -_negamax(work, difficulty.depth - 1, -beta, -alpha, opponent);
      work.undo(col);
      if (score > bestScore) {
        bestScore = score;
        bestCol = col;
      }
      if (score > alpha) alpha = score;
    }
    return bestCol;
  }

  /// Valor da posição do ponto de vista de [disc], que é quem joga agora.
  int _negamax(Board board, int depth, int alpha, int beta, int disc) {
    // Se quem joga agora consegue vencer em uma jogada, a busca termina.
    // Vitórias mais rápidas valem mais (depth maior = mais cedo).
    for (final col in _columnOrder) {
      if (!board.canPlay(col)) continue;
      final row = board.drop(col, disc)!;
      final wins = board.connectsFrom(row, col);
      board.undo(col);
      if (wins) return _winScore + depth;
    }

    if (board.isFull) return 0; // empate
    if (depth <= 0) return _evaluate(board, disc);

    var best = -_winScore * 10;
    final opponent = Disc.opponent(disc);
    for (final col in _columnOrder) {
      if (!board.canPlay(col)) continue;
      board.drop(col, disc);
      final score = -_negamax(board, depth - 1, -beta, -alpha, opponent);
      board.undo(col);
      if (score > best) best = score;
      if (score > alpha) alpha = score;
      if (alpha >= beta) break;
    }
    return best;
  }

  /// Heurística: vantagem de [disc] sobre o adversário.
  int _evaluate(Board board, int disc) =>
      _positionScore(board, disc) -
      _positionScore(board, Disc.opponent(disc));

  int _positionScore(Board board, int disc) {
    var score = 0;

    // Fichas na coluna central participam de mais sequências possíveis.
    const center = Board.cols ~/ 2;
    for (var r = 0; r < Board.rows; r++) {
      if (board.at(r, center) == disc) score += 3;
    }

    // Janelas de 4 casas em todas as direções.
    for (var r = 0; r < Board.rows; r++) {
      for (var c = 0; c < Board.cols; c++) {
        for (final (dr, dc) in const [(0, 1), (1, 0), (1, 1), (1, -1)]) {
          final endR = r + dr * 3;
          final endC = c + dc * 3;
          if (endR < 0 || endR >= Board.rows || endC < 0 || endC >= Board.cols) {
            continue;
          }
          var mine = 0;
          var empty = 0;
          for (var k = 0; k < 4; k++) {
            final v = board.at(r + dr * k, c + dc * k);
            if (v == disc) {
              mine++;
            } else if (v == Disc.empty) {
              empty++;
            }
          }
          if (mine + empty < 4) continue; // janela bloqueada pelo adversário
          if (mine == 3) {
            score += 5;
          } else if (mine == 2) {
            score += 2;
          }
        }
      }
    }
    return score;
  }
}
