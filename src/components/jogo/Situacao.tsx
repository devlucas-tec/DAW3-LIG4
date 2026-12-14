import { COR_CPU, COR_HUMANO, type Partida, type Resultado } from "@/lib/jogo/partida";
import type { Cor } from "@/lib/jogo/tabuleiro";
import { Ficha } from "./Ficha";

const RESULTADOS: Record<Resultado, { texto: string; cor?: Cor }> = {
  humano: { texto: "Você venceu!", cor: COR_HUMANO },
  cpu: { texto: "A CPU venceu!", cor: COR_CPU },
  empate: { texto: "Empate! Ninguém alinhou 4." },
};

/** De quem é a vez ou, no fim da partida, quem venceu. */
export function Situacao({ partida }: { partida: Partida }) {
  const { texto, cor } = descrever(partida);
  return (
    <p
      role="status"
      className={`flex min-h-8 items-center justify-center gap-2 ${
        partida.resultado ? "text-2xl font-bold" : "text-lg font-medium"
      }`}
    >
      {cor && <Ficha cor={cor} className="size-5" />}
      {texto}
    </p>
  );
}

function descrever({ resultado, vez }: Partida): { texto: string; cor?: Cor } {
  if (resultado !== null) return RESULTADOS[resultado];
  return { texto: vez === COR_HUMANO ? "Sua vez: escolha uma coluna" : "CPU pensando…", cor: vez };
}
