import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import 'palette.dart';

typedef LastMove = ({int row, int col, int moveNumber});

class BoardView extends StatelessWidget {
  const BoardView({
    super.key,
    required this.board,
    required this.onColumnTap,
    this.enabled = true,
    this.lastMove,
    this.winningCells = const {},
  });

  final Board board;
  final ValueChanged<int> onColumnTap;
  final bool enabled;
  final LastMove? lastMove;
  final Set<Cell> winningCells;

  static const double _padding = 8;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: Board.cols / Board.rows,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = min(
            (constraints.maxWidth - 2 * _padding) / Board.cols,
            (constraints.maxHeight - 2 * _padding) / Board.rows,
          );
          final width = cell * Board.cols + 2 * _padding;
          final height = cell * Board.rows + 2 * _padding;
          final gameOverWithWinner = winningCells.isNotEmpty;

          final discs = <Widget>[];
          for (var r = 0; r < Board.rows; r++) {
            for (var c = 0; c < Board.cols; c++) {
              final disc = board.at(r, c);
              if (disc == Disc.empty) continue;
              final isWinning = winningCells.contains((row: r, col: c));
              final widget = _DiscWidget(
                disc: disc,
                size: cell,
                highlighted: isWinning,
                dimmed: gameOverWithWinner && !isWinning,
              );
              final left = _padding + c * cell;
              final top = _padding + r * cell;
              final last = lastMove;
              if (last != null && last.row == r && last.col == c) {
                discs.add(_FallingDisc(
                  key: ValueKey(last.moveNumber),
                  left: left,
                  from: -cell,
                  to: top,
                  row: r,
                  child: widget,
                ));
              } else {
                discs.add(Positioned(left: left, top: top, child: widget));
              }
            }
          }

          return Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: enabled
                  ? (details) {
                      final col =
                          ((details.localPosition.dx - _padding) / cell).floor();
                      if (col >= 0 && col < Board.cols) onColumnTap(col);
                    }
                  : null,
              child: SizedBox(
                width: width,
                height: height,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(color: Palette.hole),
                      ),
                      ...discs,
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _FramePainter(cell: cell, padding: _padding),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FallingDisc extends StatelessWidget {
  const _FallingDisc({
    super.key,
    required this.left,
    required this.from,
    required this.to,
    required this.row,
    required this.child,
  });

  final double left;
  final double from;
  final double to;
  final int row;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: to),
      duration: Duration(milliseconds: 260 + row * 60),
      curve: Curves.bounceOut,
      builder: (context, top, child) =>
          Positioned(left: left, top: top, child: child!),
      child: child,
    );
  }
}

class _DiscWidget extends StatelessWidget {
  const _DiscWidget({
    required this.disc,
    required this.size,
    this.highlighted = false,
    this.dimmed = false,
  });

  final int disc;
  final double size;
  final bool highlighted;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final inset = size * 0.08;
    return AnimatedOpacity(
      opacity: dimmed ? 0.4 : 1,
      duration: const Duration(milliseconds: 300),
      child: SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.3, -0.3),
                colors: [Palette.of(disc), Palette.darkOf(disc)],
              ),
            ),
            child: highlighted
                ? Padding(
                    padding: EdgeInsets.all(size * 0.16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: max(2, size * 0.06),
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({required this.cell, required this.padding});

  final double cell;
  final double padding;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final radius = cell * 0.40;
    for (var r = 0; r < Board.rows; r++) {
      for (var c = 0; c < Board.cols; c++) {
        final center = Offset(
          padding + c * cell + cell / 2,
          padding + r * cell + cell / 2,
        );
        path.addOval(Rect.fromCircle(center: center, radius: radius));
      }
    }
    canvas.drawPath(path, Paint()..color = Palette.board);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.cell != cell || old.padding != padding;
}
