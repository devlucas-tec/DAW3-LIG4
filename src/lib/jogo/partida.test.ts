import { describe, expect, it } from "vitest";
import { jogar, novaPartida } from "./partida";
import { estaCheio, indice, JANELAS, linhaLivre, soltarFicha } from "./tabuleiro";

/** Joga as colunas em sequência, alternando vermelho (começa) e azul. */
function jogarSequencia(colunas: number[]) {
  return colunas.reduce(jogar, novaPartida());
}

describe("tabuleiro", () => {
  it("solta a ficha na linha mais baixa livre", () => {
    const { tabuleiro } = jogarSequencia([3, 3]);
    expect(tabuleiro[indice(5, 3)]).toBe("vermelho");
    expect(tabuleiro[indice(4, 3)]).toBe("azul");
    expect(linhaLivre(tabuleiro, 3)).toBe(3);
  });

  it("não aceita ficha em coluna cheia", () => {
    const { tabuleiro } = jogarSequencia([0, 0, 0, 0, 0, 0]);
    expect(linhaLivre(tabuleiro, 0)).toBeNull();
    expect(soltarFicha(tabuleiro, 0, "vermelho")).toBeNull();
  });

  it("tem 69 formas de alinhar 4", () => {
    expect(JANELAS).toHaveLength(69);
  });
});

describe("partida", () => {
  it("começa com o humano e alterna a vez", () => {
    expect(novaPartida().vez).toBe("vermelho");
    expect(jogarSequencia([0]).vez).toBe("azul");
    expect(jogarSequencia([0, 1]).vez).toBe("vermelho");
  });

  it.each([
    ["horizontal", [0, 0, 1, 1, 2, 2, 3], "humano"],
    ["vertical", [6, 0, 6, 0, 6, 0, 1, 0], "cpu"],
    ["diagonal subindo para a direita", [0, 1, 1, 2, 2, 3, 2, 3, 3, 6, 3], "humano"],
    ["diagonal subindo para a esquerda", [6, 5, 5, 4, 4, 3, 4, 3, 3, 0, 3], "humano"],
  ] as const)("reconhece vitória na %s", (_, colunas, vencedor) => {
    const antes = jogarSequencia(colunas.slice(0, -1));
    expect(antes.resultado).toBeNull();

    const partida = jogarSequencia([...colunas]);
    expect(partida.resultado).toBe(vencedor);
    expect(partida.vencedoras).toHaveLength(4);
  });

  it("termina empatada quando enche sem ninguém alinhar 4", () => {
    const partida = jogarSequencia([
      0, 3, 0, 5, 0, 0, 1, 0, 1, 0, 1, 1, 2, 1, 3, 1, 3, 2, 4, 2, 2,
      3, 2, 2, 4, 3, 4, 4, 3, 4, 5, 4, 6, 6, 5, 6, 6, 5, 6, 5, 5, 6,
    ]);
    expect(estaCheio(partida.tabuleiro)).toBe(true);
    expect(partida.resultado).toBe("empate");
    expect(partida.vencedoras).toHaveLength(0);
  });

  it("ignora jogada em coluna cheia e depois do fim", () => {
    const cheia = jogarSequencia([0, 0, 0, 0, 0, 0]);
    expect(jogar(cheia, 0)).toBe(cheia);

    const encerrada = jogarSequencia([0, 0, 1, 1, 2, 2, 3]);
    expect(jogar(encerrada, 4)).toBe(encerrada);
  });
});
