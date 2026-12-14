import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/board.dart';

/// Joga as colunas alternando vermelho (começa) e azul.
Board playSequence(List<int> cols) {
  final board = Board();
  var disc = Disc.red;
  for (final c in cols) {
    expect(board.drop(c, disc), isNotNull, reason: 'coluna $c cheia');
    disc = Disc.opponent(disc);
  }
  return board;
}

void main() {
  test('a ficha cai na linha mais baixa livre', () {
    final board = Board();
    expect(board.drop(3, Disc.red), Board.rows - 1);
    expect(board.drop(3, Disc.blue), Board.rows - 2);
    expect(board.at(5, 3), Disc.red);
    expect(board.at(4, 3), Disc.blue);
  });

  test('coluna cheia não aceita ficha', () {
    final board = Board();
    for (var i = 0; i < Board.rows; i++) {
      board.drop(0, i.isEven ? Disc.red : Disc.blue);
    }
    expect(board.canPlay(0), isFalse);
    expect(board.drop(0, Disc.red), isNull);
    expect(board.playableColumns, [1, 2, 3, 4, 5, 6]);
  });

  test('vitória na horizontal', () {
    final board = playSequence([0, 0, 1, 1, 2, 2, 3]);
    expect(board.hasWon(Disc.red), isTrue);
    expect(board.winningCells(Disc.red), {
      for (var c = 0; c < 4; c++) (row: 5, col: c),
    });
    expect(board.hasWon(Disc.blue), isFalse);
  });

  test('vitória na vertical', () {
    final board = playSequence([6, 0, 6, 0, 6, 0, 1, 0]);
    expect(board.hasWon(Disc.blue), isTrue);
    expect(board.connectsFrom(2, 0), isTrue);
  });

  test('vitória na diagonal subindo para a direita', () {
    // vermelho em (5,0) (4,1) (3,2) (2,3)
    final board = playSequence([0, 1, 1, 2, 2, 3, 2, 3, 3, 6, 3]);
    expect(board.hasWon(Disc.red), isTrue);
    expect(board.winningCells(Disc.red), {
      (row: 5, col: 0),
      (row: 4, col: 1),
      (row: 3, col: 2),
      (row: 2, col: 3),
    });
  });

  test('vitória na diagonal subindo para a esquerda', () {
    // vermelho em (5,6) (4,5) (3,4) (2,3)
    final board = playSequence([6, 5, 5, 4, 4, 3, 4, 3, 3, 0, 3]);
    expect(board.hasWon(Disc.red), isTrue);
  });

  test('tabuleiro cheio sem 4 alinhadas é empate', () {
    const drawGame = [
      0, 3, 0, 5, 0, 0, 1, 0, 1, 0, 1, 1, 2, 1, 3, 1, 3, 2, 4, 2, 2, //
      3, 2, 2, 4, 3, 4, 4, 3, 4, 5, 4, 6, 6, 5, 6, 6, 5, 6, 5, 5, 6,
    ];
    final board = Board();
    var disc = Disc.red;
    for (final c in drawGame) {
      final row = board.drop(c, disc)!;
      expect(board.connectsFrom(row, c), isFalse);
      disc = Disc.opponent(disc);
    }
    expect(board.isFull, isTrue);
    expect(board.moves, 42);
    expect(board.hasWon(Disc.red), isFalse);
    expect(board.hasWon(Disc.blue), isFalse);
    expect(board.playableColumns, isEmpty);
  });

  test('undo desfaz a última ficha da coluna', () {
    final board = playSequence([2, 2]);
    board.undo(2);
    expect(board.at(4, 2), Disc.empty);
    expect(board.at(5, 2), Disc.red);
    expect(board.moves, 1);
  });
}
