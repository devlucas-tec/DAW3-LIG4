# Lig 4 (Connect Four) — Projeto 3 de DAW III

- **Instituição:** IFPB — Campus Esperança (CST em Análise e Desenvolvimento de Sistemas)
- **Disciplina:** Desenvolvimento de Aplicações Web III — Prof. André Atanasio
- **Equipe:** João Victor de Lucena Silva, Lucas Barbosa Graciano, Paulo Moura Menezes e Valdenio Pantaleao dos Santos

Jogo Lig 4 contra a CPU, feito em **Next.js 16 + React 19 + TypeScript**, com **Tailwind CSS v4**.

| Partida em andamento | Fim de jogo |
|---|---|
| <img src="docs/prints/partida.jpg" alt="Partida em andamento, na vez do humano" width="260"> | <img src="docs/prints/fim-de-jogo.jpg" alt="Vitória da CPU, com as 4 fichas destacadas" width="260"> |

## Como executar

Precisa do Node.js 20.9 ou mais novo.

```bash
git clone https://github.com/devlucas-tec/DAW3-LIG4.git
cd DAW3-LIG4
npm install
npm run dev     # http://localhost:3000
```

| Comando | O que faz |
|---|---|
| `npm test` | Testes das regras, da partida e da CPU |
| `npm run lint` | Análise do código |
| `npm run build` e `npm start` | Versão de produção |

## Como funciona

- O humano joga com **vermelho** e sempre começa. A CPU joga com **azul**.
- Ao escolher uma coluna, a ficha cai na linha mais baixa livre.
- Vence quem alinhar 4 na horizontal, vertical ou diagonal. Se as 42 casas encherem sem isso, é empate.
- No fim, o jogo indica o vencedor e destaca as 4 fichas.
- O placar de vitórias e empates fica salvo no navegador.
- Dá para trocar a dificuldade da CPU, começar outra partida e zerar o placar.
- Funciona no celular e no computador, com toque, mouse ou teclado (Tab e Enter).

## Estrutura

A lógica do jogo não depende do React, então é testada sozinha. Os hooks ligam essa lógica à tela, e os componentes só desenham.

```
src/
  app/                       # página, layout e estilos globais
  lib/jogo/
    tabuleiro.ts             # casas, queda da ficha e busca de 4 alinhadas
    partida.ts               # turnos, vitória e empate
    cpu.ts                   # escolha da jogada da CPU
  hooks/
    usePartida.ts            # estado da partida e jogada da CPU
    usePlacar.ts             # placar salvo no localStorage
  components/jogo/
    Jogo.tsx                 # junta os hooks e os componentes
    Tabuleiro.tsx            # colunas, fichas e moldura
    Ficha.tsx, Situacao.tsx, PainelPlacar.tsx, SeletorDificuldade.tsx
```

## CPU

A CPU vence se puder e bloqueia a vitória imediata do humano. Fora isso, usa **minimax (negamax) com poda alfa-beta**: simula as próximas jogadas dos dois lados e fica com a coluna de melhor resultado. No limite da busca, pontua fichas na coluna central e grupos de 4 casas que ainda podem virar vitória.

| Nível | Jogadas à frente | Observação |
|---|---|---|
| Fácil | 2 | 35% de chance de jogar em uma coluna qualquer |
| Médio | 4 | |
| Difícil | 6 | |
