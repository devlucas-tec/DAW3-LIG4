# Lig 4 (Connect Four) — DAW III

- **Instituição:** IFPB — Campus Esperança (CST em Análise e Desenvolvimento de Sistemas)
- **Disciplina:** Desenvolvimento de Aplicações Web III — Prof. André Atanasio
- **Equipe:** _a definir_

Jogo Lig 4 para **Android e iOS** feito em **Flutter (Dart)**, em que o usuário joga contra a CPU. A implementação **não usa React Native**.

## Regras implementadas

| Requisito | Como foi feito |
|---|---|
| Tabuleiro 7 colunas × 6 linhas (42 casas, 21 fichas por jogador) | `lib/game/board.dart` |
| Humano joga com **vermelho** e sempre inicia; CPU joga com **azul** | `lib/ui/game_page.dart` (`_newGame`) |
| O jogador escolhe a coluna e a ficha cai na linha mais baixa livre | `Board.drop` + animação de queda em `lib/ui/board_view.dart` |
| Jogadores alternam as jogadas | `_play` troca a vez após cada ficha |
| Vitória com 4 na horizontal, vertical ou diagonal | `Board.winningCells` / `Board.connectsFrom` |
| Empate quando as 42 casas são preenchidas sem 4 alinhadas | `Board.isFull` |
| Reconhece o fim da partida e indica o vencedor | Aviso com o resultado, as 4 fichas vencedoras destacadas e as demais esmaecidas |
| Placar com as vitórias de cada jogador | Painel Você × Empates × CPU, salvo no aparelho (`shared_preferences`) |

Extras: três níveis de dificuldade da CPU, botão de nova partida e botão para zerar o placar.

## Como a CPU joga

A CPU (`lib/game/cpu_player.dart`) usa **minimax na forma negamax com poda alfa-beta**:

1. Se pode vencer nesta jogada, vence.
2. Senão, simula as próximas jogadas dos dois lados até a profundidade do nível escolhido e fica com a coluna de melhor resultado garantido (isso inclui bloquear as ameaças do humano).
3. No limite da busca, avalia o tabuleiro por heurística: fichas na coluna central e janelas de 4 casas com 2 ou 3 fichas da mesma cor e o resto vazio.

| Nível | Profundidade | Observação |
|---|---|---|
| Fácil | 2 jogadas | 35% de chance de jogar ao acaso (mas ainda bloqueia vitória imediata) |
| Médio | 4 jogadas | — |
| Difícil | 6 jogadas | — |

## Estrutura

```
lib/
  main.dart              # MaterialApp e tema
  game/
    board.dart           # regras do tabuleiro (sem dependência de interface)
    cpu_player.dart      # inteligência da CPU
    scoreboard.dart      # placar persistido
  ui/
    game_page.dart       # tela do jogo, turnos, fim de partida e placar
    board_view.dart      # desenho do tabuleiro e animação das fichas
    palette.dart         # cores
test/
  board_test.dart        # queda da ficha, vitórias nas 4 direções, empate
  cpu_player_test.dart   # CPU vence, bloqueia e não erra coluna
  widget_test.dart       # tela inicial e uma rodada humano → CPU
```

## Como executar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) e Android Studio (Android) ou Xcode (iOS, só no macOS).

```bash
flutter pub get
flutter test          # roda os testes
flutter run           # roda no emulador ou celular conectado
flutter build apk     # gera build/app/outputs/flutter-apk/app-release.apk
flutter run -d chrome # opcional: abre a mesma versão no navegador
```
