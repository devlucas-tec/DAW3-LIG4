import {
  adversario,
  casasVencedoras,
  criarTabuleiro,
  estaCheio,
  soltarFicha,
  type Cor,
  type Tabuleiro,
} from "./tabuleiro";

export const COR_HUMANO: Cor = "vermelho";
export const COR_CPU: Cor = "azul";

export type Resultado = "humano" | "cpu" | "empate";

export interface Partida {
  tabuleiro: Tabuleiro;
  /** Cor de quem joga agora. */
  vez: Cor;
  /** `null` enquanto a partida está em andamento. */
  resultado: Resultado | null;
  /** Índices das fichas que formaram a linha de 4. */
  vencedoras: readonly number[];
}

/** O humano (vermelho) sempre começa. */
export function novaPartida(): Partida {
  return { tabuleiro: criarTabuleiro(), vez: COR_HUMANO, resultado: null, vencedoras: [] };
}

/**
 * Aplica a jogada de quem está na vez e devolve a partida atualizada.
 * Jogada inválida (coluna cheia ou partida encerrada) devolve a mesma partida.
 */
export function jogar(partida: Partida, coluna: number): Partida {
  if (partida.resultado !== null) return partida;

  const tabuleiro = soltarFicha(partida.tabuleiro, coluna, partida.vez);
  if (tabuleiro === null) return partida;

  const vencedoras = casasVencedoras(tabuleiro, partida.vez);
  if (vencedoras.length > 0) {
    const resultado = partida.vez === COR_HUMANO ? "humano" : "cpu";
    return { ...partida, tabuleiro, resultado, vencedoras };
  }
  if (estaCheio(tabuleiro)) return { ...partida, tabuleiro, resultado: "empate" };
  return { ...partida, tabuleiro, vez: adversario(partida.vez) };
}
