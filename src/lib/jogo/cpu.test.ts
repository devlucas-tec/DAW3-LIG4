import { describe, expect, it } from "vitest";
import { escolherColuna, NIVEIS, type Dificuldade } from "./cpu";
import { jogar, novaPartida, type Partida } from "./partida";
import { COLUNAS, linhaLivre } from "./tabuleiro";

const DIFICULDADES = Object.keys(NIVEIS) as Dificuldade[];

function jogarSequencia(colunas: number[]) {
  return colunas.reduce(jogar, novaPartida());
}

/** Gerador com semente, para o teste dar sempre o mesmo resultado. */
function criarAleatorio(semente: number) {
  let estado = semente;
  return () => {
    estado = (estado * 1103515245 + 12345) % 2147483648;
    return estado / 2147483648;
  };
}

describe.each(DIFICULDADES)("CPU no nível %s", (dificuldade) => {
  it("fecha 4 quando pode vencer, mesmo com ameaça do humano", () => {
    // Azul tem 3 na coluna 6 e vermelho tem 3 na linha de baixo.
    const { tabuleiro } = jogarSequencia([0, 6, 1, 6, 2, 6, 0]);
    expect(escolherColuna(tabuleiro, "azul", dificuldade)).toBe(6);
  });

  it("bloqueia a vitória do humano", () => {
    const { tabuleiro } = jogarSequencia([0, 0, 1, 1, 2]);
    expect(escolherColuna(tabuleiro, "azul", dificuldade)).toBe(3);
  });

  it("joga na única coluna livre", () => {
    const cores = ["vermelho", "azul"] as const;
    const tabuleiro = novaPartida().tabuleiro.map((_, i) =>
      i % COLUNAS === 6 ? null : cores[(Math.floor(i / COLUNAS / 2) + i) % 2],
    );
    expect(escolherColuna(tabuleiro, "azul", dificuldade)).toBe(6);
  });
});

describe("CPU", () => {
  it("não altera o tabuleiro recebido", () => {
    const { tabuleiro } = jogarSequencia([3, 3, 2]);
    const copia = [...tabuleiro];
    escolherColuna(tabuleiro, "azul", "dificil");
    expect(tabuleiro).toEqual(copia);
  });

  it("no difícil, vence 10 partidas contra jogadas ao acaso", () => {
    const aleatorio = criarAleatorio(42);
    for (let i = 0; i < 10; i++) {
      let partida: Partida = novaPartida();
      while (partida.resultado === null) {
        const livres = Array.from({ length: COLUNAS }, (_, c) => c).filter(
          (c) => linhaLivre(partida.tabuleiro, c) !== null,
        );
        const coluna =
          partida.vez === "azul"
            ? escolherColuna(partida.tabuleiro, "azul", "dificil")
            : livres[Math.floor(aleatorio() * livres.length)];
        partida = jogar(partida, coluna);
      }
      expect(partida.resultado).toBe("cpu");
    }
  }, 30_000);
});
