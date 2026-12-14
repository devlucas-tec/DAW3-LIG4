import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/game/cpu_player.dart';
import 'package:lig4/main.dart';
import 'package:lig4/ui/board_view.dart';
import 'package:lig4/ui/game_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('abre com placar zerado e vez do humano', (tester) async {
    await tester.pumpWidget(const Lig4App());
    await tester.pumpAndSettle();

    expect(find.text('Lig 4'), findsOneWidget);
    expect(find.text('Sua vez: toque em uma coluna'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
    expect(find.text('Nova partida'), findsOneWidget);
  });

  testWidgets('humano joga e a CPU responde', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: GamePage(
        cpu: CpuPlayer(difficulty: Difficulty.medium),
        cpuDelay: const Duration(milliseconds: 10),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BoardView)); // centro = coluna do meio
    await tester.pump();
    expect(find.text('CPU pensando…'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Sua vez: toque em uma coluna'), findsOneWidget);
  });
}
