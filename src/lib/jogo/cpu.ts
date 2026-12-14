import {
  adversario,
  COLUNAS,
  indice,
  JANELAS,
  LINHAS,
  linhaLivre,
  TOTAL_CASAS,
  type Casa,
  type Cor,
  type Tabuleiro,
} from "./tabuleiro";

export type Dificuldade = "facil" | "medio" | "dificil";

interface Nivel {
  rotulo: string;
  /** Quantas jogadas à frente a CPU simula. */
  profundidade: number;
  /** Chance de ignorar a busca e jogar em uma coluna qualquer. */
  chanceDeErro: number;
}

export const NIVEIS: Record<Dificuldade, Nivel> = {
  facil: { rotulo: "Fácil", profundidade: 2, chanceDeErro: 0.35 },
  medio: { rotulo: "Médio", profundidade: 4, chanceDeErro: 0 },
  dificil: { rotulo: "Difícil", profundidade: 6, chanceDeErro: 0 },
};

const VITORIA = 1_000_000;
const COLUNA_CENTRAL = Math.floor(COLUNAS / 2);

/** Do centro para as bordas: as melhores jogadas primeiro fazem a poda cortar mais. */
const ORDEM_DAS_COLUNAS = [3, 2, 4, 1, 5, 0, 6];

/** Para cada casa, as janelas de 4 que passam por ela. */
const JANELAS_POR_CASA = Array.from({ length: TOTAL_CASAS }, (_, casa) =>
  JANELAS.filter((janela) => janela.includes(casa)),
);

/**
 * Escolhe a coluna em que a CPU vai jogar.
 * `aleatorio` pode ser trocado nos testes para o resultado ser previsível.
 */
export function escolherColuna(
  tabuleiro: Tabuleiro,
  cor: Cor,
  dificuldade: Dificuldade,
  aleatorio: () => number = Math.random,
): number {
  // A busca joga e desfaz nesta cópia; o tabuleiro recebido não muda.
  const casas = [...tabuleiro];
  const colunas = colunasLivres(casas);
  if (colunas.length === 0) throw new Error("Não há colunas livres.");

  const { profundidade, chanceDeErro } = NIVEIS[dificuldade];

  const decisiva = colunaQueVence(casas, cor) ?? colunaQueVence(casas, adversario(cor));
  if (decisiva !== null) return decisiva;

  if (aleatorio() < chanceDeErro) {
    return colunas[Math.floor(aleatorio() * colunas.length)];
  }

  let melhorColuna = colunas[0];
  let melhorValor = -Infinity;
  for (const coluna of colunas) {
    const valor = simular(
      casas,
      coluna,
      cor,
      () => -negamax(casas, profundidade - 1, -Infinity, -melhorValor, adversario(cor)),
    );
    if (valor > melhorValor) {
      melhorValor = valor;
      melhorColuna = coluna;
    }
  }
  return melhorColuna;
}

/**
 * Minimax na forma negamax com poda alfa-beta: devolve o valor da posição para
 * `cor`, que é quem joga agora. O que é bom para um lado é ruim para o outro,
 * por isso o sinal é invertido a cada nível.
 */
function negamax(casas: Casa[], profundidade: number, alfa: number, beta: number, cor: Cor): number {
  // Somar a profundidade faz a CPU preferir vencer antes e perder depois.
  if (colunaQueVence(casas, cor) !== null) return VITORIA + profundidade;

  const colunas = colunasLivres(casas);
  if (colunas.length === 0) return 0;
  if (profundidade <= 0) return avaliar(casas, cor);

  let melhor = -Infinity;
  for (const coluna of colunas) {
    const valor = simular(
      casas,
      coluna,
      cor,
      () => -negamax(casas, profundidade - 1, -beta, -alfa, adversario(cor)),
    );
    melhor = Math.max(melhor, valor);
    alfa = Math.max(alfa, valor);
    if (alfa >= beta) break;
  }
  return melhor;
}

function colunasLivres(casas: readonly Casa[]): number[] {
  return ORDEM_DAS_COLUNAS.filter((coluna) => casas[coluna] === null);
}

/** Joga na coluna, calcula algo com a ficha no lugar e desfaz a jogada. */
function simular<T>(casas: Casa[], coluna: number, cor: Cor, calcular: (casa: number) => T): T {
  const linha = linhaLivre(casas, coluna);
  if (linha === null) throw new Error(`A coluna ${coluna} está cheia.`);
  const casa = indice(linha, coluna);
  casas[casa] = cor;
  const resultado = calcular(casa);
  casas[casa] = null;
  return resultado;
}

/** Coluna em que `cor` fecha 4 nesta jogada, ou `null` se não houver. */
function colunaQueVence(casas: Casa[], cor: Cor): number | null {
  const coluna = colunasLivres(casas).find((c) =>
    simular(casas, c, cor, (casa) =>
      JANELAS_POR_CASA[casa].some((janela) => janela.every((i) => casas[i] === cor)),
    ),
  );
  return coluna ?? null;
}

/** Estimativa usada no limite da busca: vantagem de `cor` sobre o adversário. */
function avaliar(casas: readonly Casa[], cor: Cor): number {
  let pontos = 0;

  // Fichas na coluna central participam de mais janelas.
  for (let linha = 0; linha < LINHAS; linha++) {
    const casa = casas[indice(linha, COLUNA_CENTRAL)];
    if (casa !== null) pontos += casa === cor ? 3 : -3;
  }

  for (const janela of JANELAS) {
    let minhas = 0;
    let dele = 0;
    for (const i of janela) {
      if (casas[i] === cor) minhas++;
      else if (casas[i] !== null) dele++;
    }
    // Janela com as duas cores não pode mais virar vitória de ninguém.
    if (dele === 0) pontos += pontosDaJanela(minhas);
    else if (minhas === 0) pontos -= pontosDaJanela(dele);
  }
  return pontos;
}

function pontosDaJanela(fichas: number): number {
  if (fichas === 3) return 5;
  if (fichas === 2) return 2;
  return 0;
}
