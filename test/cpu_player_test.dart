import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/board.dart';
import 'package:lig4/game/cpu_player.dart';

Board fromSequence(List<int> cols) {
  final board = Board();
  var disc = Disc.red;
  for (final c in cols) {
    board.drop(c, disc);
    disc = Disc.opponent(disc);
  }
  return board;
}

void main() {
  for (final difficulty in Difficulty.values) {
    group('CPU ${difficulty.label}', () {
      test('completa a própria sequência para vencer', () {
        // Azul tem 3 na coluna 6; vermelho espalhado sem ameaça.
        final board = fromSequence([0, 6, 1, 6, 3, 6, 0]);
        final cpu = CpuPlayer(difficulty: difficulty, random: Random(1));
        expect(cpu.chooseColumn(board), 6);
      });

      test('bloqueia a vitória imediata do humano', () {
        // Vermelho tem 3 na linha de baixo (colunas 0, 1, 2).
        final board = fromSequence([0, 0, 1, 1, 2]);
        for (var seed = 0; seed < 20; seed++) {
          final cpu = CpuPlayer(difficulty: difficulty, random: Random(seed));
          expect(cpu.chooseColumn(board), 3);
        }
      });
    });
  }

  test('não altera o tabuleiro recebido', () {
    final board = fromSequence([3, 3, 2]);
    final before = [
      for (var r = 0; r < Board.rows; r++)
        for (var c = 0; c < Board.cols; c++) board.at(r, c),
    ];
    CpuPlayer(difficulty: Difficulty.hard).chooseColumn(board);
    final after = [
      for (var r = 0; r < Board.rows; r++)
        for (var c = 0; c < Board.cols; c++) board.at(r, c),
    ];
    expect(after, before);
    expect(board.moves, 3);
  });

  test('o nível difícil vence um adversário que joga ao acaso', () {
    final rng = Random(42);
    final cpu = CpuPlayer(difficulty: Difficulty.hard);
    var cpuWins = 0;
    for (var game = 0; game < 10; game++) {
      final board = Board();
      var disc = Disc.red;
      while (true) {
        final col = disc == Disc.red
            ? board.playableColumns[rng.nextInt(board.playableColumns.length)]
            : cpu.chooseColumn(board);
        final row = board.drop(col, disc)!;
        if (board.connectsFrom(row, col)) {
          if (disc == Disc.blue) cpuWins++;
          break;
        }
        if (board.isFull) break;
        disc = Disc.opponent(disc);
      }
    }
    expect(cpuWins, 10);
  });

  test('sempre escolhe uma coluna livre', () {
    // Só a coluna 6 tem espaço.
    final board = Board();
    var disc = Disc.red;
    for (var c = 0; c < 6; c++) {
      for (var r = 0; r < Board.rows; r++) {
        board.drop(c, disc);
        disc = Disc.opponent(disc);
      }
    }
    expect(CpuPlayer().chooseColumn(board), 6);
  });
}
