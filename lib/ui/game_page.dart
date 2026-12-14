import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import '../game/cpu_player.dart';
import '../game/scoreboard.dart';
import 'board_view.dart';
import 'palette.dart';

enum GameStatus { humanTurn, cpuTurn, humanWon, cpuWon, draw }

class GamePage extends StatefulWidget {
  const GamePage({super.key, this.cpu, this.cpuDelay = const Duration(milliseconds: 650)});

  /// Permite trocar a CPU nos testes.
  final CpuPlayer? cpu;

  /// Pausa antes da jogada da CPU, para a ficha do humano terminar de cair.
  final Duration cpuDelay;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final CpuPlayer _cpu = widget.cpu ?? CpuPlayer();
  Scoreboard _score = Scoreboard();

  Board _board = Board();
  GameStatus _status = GameStatus.humanTurn;
  LastMove? _lastMove;
  Set<Cell> _winningCells = const {};

  /// Muda a cada nova partida; uma jogada da CPU pendente de uma partida
  /// antiga é descartada.
  int _gameId = 0;

  bool get _gameOver =>
      _status == GameStatus.humanWon ||
      _status == GameStatus.cpuWon ||
      _status == GameStatus.draw;

  @override
  void initState() {
    super.initState();
    Scoreboard.load().then((s) {
      if (mounted) setState(() => _score = s);
    });
  }

  void _newGame() {
    setState(() {
      _gameId++;
      _board = Board();
      _status = GameStatus.humanTurn; // o humano (vermelho) sempre começa
      _lastMove = null;
      _winningCells = const {};
    });
  }

  void _onColumnTap(int col) {
    if (_status != GameStatus.humanTurn || !_board.canPlay(col)) return;
    _play(col, Disc.red);
    if (_status == GameStatus.cpuTurn) _cpuMove();
  }

  Future<void> _cpuMove() async {
    final gameId = _gameId;
    await Future<void>.delayed(widget.cpuDelay);
    if (!mounted || gameId != _gameId || _status != GameStatus.cpuTurn) return;
    final col = _cpu.chooseColumn(_board, disc: Disc.blue);
    _play(col, Disc.blue);
  }

  void _play(int col, int disc) {
    final row = _board.drop(col, disc);
    if (row == null) return;

    setState(() {
      _lastMove = (row: row, col: col, moveNumber: _board.moves);
      final line = _board.winningCells(disc);
      if (line.isNotEmpty) {
        _winningCells = line;
        if (disc == Disc.red) {
          _status = GameStatus.humanWon;
          _score.humanWins++;
        } else {
          _status = GameStatus.cpuWon;
          _score.cpuWins++;
        }
      } else if (_board.isFull) {
        _status = GameStatus.draw;
        _score.draws++;
      } else {
        _status = disc == Disc.red ? GameStatus.cpuTurn : GameStatus.humanTurn;
      }
    });

    if (_gameOver) {
      _score.save();
      _showResult();
    }
  }

  Future<void> _showResult() async {
    final gameId = _gameId;
    // Espera a última ficha cair antes de abrir o aviso.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || gameId != _gameId) return;

    final (title, message, color) = switch (_status) {
      GameStatus.humanWon => ('Você venceu!', 'Você alinhou 4 fichas vermelhas.', Palette.red),
      GameStatus.cpuWon => ('A CPU venceu!', 'A CPU alinhou 4 fichas azuis.', Palette.blue),
      _ => ('Empate!', 'As 42 casas foram preenchidas sem ninguém alinhar 4.', Palette.board),
    };

    final playAgain = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          _status == GameStatus.draw ? Icons.handshake : Icons.emoji_events,
          color: color,
          size: 40,
        ),
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(
              'Placar: Você ${_score.humanWins} × ${_score.cpuWins} CPU\n'
              'Empates: ${_score.draws}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ver tabuleiro'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Jogar novamente'),
          ),
        ],
      ),
    );
    if (playAgain == true && mounted && gameId == _gameId) _newGame();
  }

  Future<void> _confirmResetScore() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zerar placar?'),
        content: const Text('As vitórias e os empates voltam para zero.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Zerar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(_score.reset);
      await _score.save();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lig 4'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Zerar placar',
            icon: const Icon(Icons.restart_alt),
            onPressed: _confirmResetScore,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ScorePanel(score: _score),
                  const SizedBox(height: 16),
                  _StatusBar(status: _status),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: BoardView(
                        board: _board,
                        enabled: _status == GameStatus.humanTurn,
                        lastMove: _lastMove,
                        winningCells: _winningCells,
                        onColumnTap: _onColumnTap,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Dificuldade da CPU', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<Difficulty>(
                    segments: [
                      for (final d in Difficulty.values)
                        ButtonSegment(value: d, label: Text(d.label)),
                    ],
                    selected: {_cpu.difficulty},
                    onSelectionChanged: (s) =>
                        setState(() => _cpu.difficulty = s.first),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _newGame,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Nova partida'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScorePanel extends StatelessWidget {
  const _ScorePanel({required this.score});

  final Scoreboard score;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: _ScoreItem(
                label: 'Você',
                value: score.humanWins,
                color: Palette.red,
              ),
            ),
            Expanded(
              child: _ScoreItem(label: 'Empates', value: score.draws),
            ),
            Expanded(
              child: _ScoreItem(
                label: 'CPU',
                value: score.cpuWins,
                color: Palette.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreItem extends StatelessWidget {
  const _ScoreItem({required this.label, required this.value, this.color});

  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (color != null) ...[
              CircleAvatar(radius: 7, backgroundColor: color),
              const SizedBox(width: 6),
            ],
            Text(label, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$value',
          key: ValueKey('placar_$label'),
          style: theme.textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.status});

  final GameStatus status;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (status) {
      GameStatus.humanTurn => ('Sua vez: toque em uma coluna', Palette.red),
      GameStatus.cpuTurn => ('CPU pensando…', Palette.blue),
      GameStatus.humanWon => ('Você venceu!', Palette.red),
      GameStatus.cpuWon => ('A CPU venceu!', Palette.blue),
      GameStatus.draw => ('Empate!', Palette.board),
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(radius: 9, backgroundColor: color),
        const SizedBox(width: 8),
        Text(
          text,
          key: const ValueKey('status'),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
