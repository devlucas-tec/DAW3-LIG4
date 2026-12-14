export const LINHAS = 6;
export const COLUNAS = 7;
export const TOTAL_CASAS = LINHAS * COLUNAS;
const ALINHADAS = 4;

/** O humano joga com vermelho e a CPU com azul. */
export type Cor = "vermelho" | "azul";
export type Casa = Cor | null;

/**
 * As 42 casas em uma lista só, linha por linha. A linha 0 é a de cima,
 * e a casa (linha, coluna) fica no índice `linha * COLUNAS + coluna`.
 */
export type Tabuleiro = readonly Casa[];

const DIRECOES = [
  [0, 1], // horizontal
  [1, 0], // vertical
  [1, 1], // diagonal descendo para a direita
  [1, -1], // diagonal descendo para a esquerda
] as const;

export function indice(linha: number, coluna: number): number {
  return linha * COLUNAS + coluna;
}

export function adversario(cor: Cor): Cor {
  return cor === "vermelho" ? "azul" : "vermelho";
}

export function criarTabuleiro(): Tabuleiro {
  return Array<Casa>(TOTAL_CASAS).fill(null);
}

/** Linha em que a ficha vai parar na coluna, ou `null` se a coluna estiver cheia. */
export function linhaLivre(tabuleiro: Tabuleiro, coluna: number): number | null {
  for (let linha = LINHAS - 1; linha >= 0; linha--) {
    if (tabuleiro[indice(linha, coluna)] === null) return linha;
  }
  return null;
}

/** Solta a ficha na coluna e devolve um tabuleiro novo, ou `null` se não couber. */
export function soltarFicha(tabuleiro: Tabuleiro, coluna: number, cor: Cor): Tabuleiro | null {
  const linha = linhaLivre(tabuleiro, coluna);
  if (linha === null) return null;
  return tabuleiro.with(indice(linha, coluna), cor);
}

export function estaCheio(tabuleiro: Tabuleiro): boolean {
  return tabuleiro.every((casa) => casa !== null);
}

/**
 * Todos os grupos de 4 casas seguidas em que é possível vencer (69 no total).
 * Calculado uma vez e usado na busca do vencedor e na avaliação da CPU.
 */
export const JANELAS: readonly (readonly number[])[] = gerarJanelas();

function gerarJanelas(): number[][] {
  const janelas: number[][] = [];
  for (let linha = 0; linha < LINHAS; linha++) {
    for (let coluna = 0; coluna < COLUNAS; coluna++) {
      for (const [dl, dc] of DIRECOES) {
        const ultimaLinha = linha + dl * (ALINHADAS - 1);
        const ultimaColuna = coluna + dc * (ALINHADAS - 1);
        if (ultimaLinha >= LINHAS || ultimaColuna < 0 || ultimaColuna >= COLUNAS) continue;
        janelas.push(
          Array.from({ length: ALINHADAS }, (_, i) => indice(linha + dl * i, coluna + dc * i)),
        );
      }
    }
  }
  return janelas;
}

/** Índices das casas que formam 4 alinhadas da cor. Vazio se ela não venceu. */
export function casasVencedoras(tabuleiro: Tabuleiro, cor: Cor): number[] {
  const vencedoras = JANELAS.filter((janela) => janela.every((i) => tabuleiro[i] === cor));
  return [...new Set(vencedoras.flat())];
}
