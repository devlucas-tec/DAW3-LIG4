/// Peças do tabuleiro. O humano joga com vermelho e a CPU com azul.
abstract final class Disc {
  static const int empty = 0;
  static const int red = 1; // jogador humano
  static const int blue = 2; // CPU

  static int opponent(int disc) => disc == red ? blue : red;
}

/// Posição de uma casa: linha 0 é a de cima, coluna 0 é a da esquerda.
typedef Cell = ({int row, int col});

/// Tabuleiro de Lig 4: 7 colunas por 6 linhas (42 casas).
///
/// A ficha cai na linha mais baixa ainda livre da coluna escolhida.
class Board {
  static const int rows = 6;
  static const int cols = 7;
  static const int connect = 4;

  static const List<(int, int)> _directions = [
    (0, 1), // horizontal
    (1, 0), // vertical
    (1, 1), // diagonal descendo para a direita
    (1, -1), // diagonal descendo para a esquerda
  ];

  final List<int> _cells;
  int _moves;

  Board()
      : _cells = List<int>.filled(rows * cols, Disc.empty),
        _moves = 0;

  Board._(this._cells, this._moves);

  Board copy() => Board._(List<int>.of(_cells), _moves);

  int at(int row, int col) => _cells[row * cols + col];

  int get moves => _moves;

  bool get isFull => _moves == rows * cols;

  /// Uma coluna aceita ficha enquanto a casa do topo estiver vazia.
  bool canPlay(int col) => col >= 0 && col < cols && _cells[col] == Disc.empty;

  List<int> get playableColumns =>
      [for (var c = 0; c < cols; c++) if (canPlay(c)) c];

  /// Solta a ficha na coluna e devolve a linha onde ela parou,
  /// ou `null` se a coluna estiver cheia.
  int? drop(int col, int disc) {
    if (!canPlay(col)) return null;
    for (var r = rows - 1; r >= 0; r--) {
      final i = r * cols + col;
      if (_cells[i] == Disc.empty) {
        _cells[i] = disc;
        _moves++;
        return r;
      }
    }
    return null;
  }

  /// Retira a ficha mais alta da coluna (usado pela busca da CPU).
  void undo(int col) {
    for (var r = 0; r < rows; r++) {
      final i = r * cols + col;
      if (_cells[i] != Disc.empty) {
        _cells[i] = Disc.empty;
        _moves--;
        return;
      }
    }
  }

  bool _inside(int r, int c) => r >= 0 && r < rows && c >= 0 && c < cols;

  /// Verifica se a ficha em (row, col) fecha uma linha de 4.
  bool connectsFrom(int row, int col) {
    final disc = at(row, col);
    if (disc == Disc.empty) return false;
    for (final (dr, dc) in _directions) {
      var count = 1;
      for (final sign in const [1, -1]) {
        var r = row + dr * sign;
        var c = col + dc * sign;
        while (_inside(r, c) && at(r, c) == disc) {
          count++;
          r += dr * sign;
          c += dc * sign;
        }
      }
      if (count >= connect) return true;
    }
    return false;
  }

  /// Todas as casas que fazem parte de alguma sequência de 4 do jogador.
  /// Fica vazio se o jogador ainda não venceu.
  Set<Cell> winningCells(int disc) {
    final result = <Cell>{};
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        for (final (dr, dc) in _directions) {
          final endR = r + dr * (connect - 1);
          final endC = c + dc * (connect - 1);
          if (!_inside(endR, endC)) continue;
          var all = true;
          for (var k = 0; k < connect && all; k++) {
            all = at(r + dr * k, c + dc * k) == disc;
          }
          if (all) {
            for (var k = 0; k < connect; k++) {
              result.add((row: r + dr * k, col: c + dc * k));
            }
          }
        }
      }
    }
    return result;
  }

  bool hasWon(int disc) => winningCells(disc).isNotEmpty;
}
