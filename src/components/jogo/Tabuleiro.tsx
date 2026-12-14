import type { CSSProperties } from "react";
import {
  COLUNAS,
  indice,
  LINHAS,
  linhaLivre,
  TOTAL_CASAS,
  type Tabuleiro as Casas,
} from "@/lib/jogo/tabuleiro";
import { Ficha } from "./Ficha";

interface TabuleiroProps {
  casas: Casas;
  vencedoras: readonly number[];
  podeJogar: boolean;
  aoEscolher: (coluna: number) => void;
}

export function Tabuleiro({ casas, vencedoras, podeJogar, aoEscolher }: TabuleiroProps) {
  return (
    <div
      role="group"
      aria-label="Tabuleiro"
      className="rounded-2xl bg-slate-800 p-2 shadow-lg"
    >
      <div className="relative grid grid-cols-7">
        {Array.from({ length: COLUNAS }, (_, coluna) => (
          <Coluna
            key={coluna}
            coluna={coluna}
            casas={casas}
            vencedoras={vencedoras}
            podeJogar={podeJogar}
            aoEscolher={aoEscolher}
          />
        ))}
        <Moldura />
      </div>
    </div>
  );
}

interface ColunaProps extends TabuleiroProps {
  coluna: number;
}

/** A coluna inteira é um botão, então dá para tocar em qualquer altura dela. */
function Coluna({ coluna, casas, vencedoras, podeJogar, aoEscolher }: ColunaProps) {
  const livre = linhaLivre(casas, coluna);
  const linhas = Array.from({ length: LINHAS }, (_, linha) => linha);

  return (
    <button
      type="button"
      // aria-disabled (e não disabled) mantém o foco do teclado enquanto a CPU joga.
      aria-disabled={!podeJogar || livre === null}
      aria-label={descreverColuna(casas, coluna)}
      onClick={() => aoEscolher(coluna)}
      className="relative aspect-[1/6] overflow-hidden bg-slate-100 outline-none not-aria-disabled:hover:bg-red-100 focus-visible:bg-red-200 aria-disabled:cursor-default"
    >
      {linhas.map((linha) => {
        const casa = indice(linha, coluna);
        const cor = casas[casa];
        if (cor === null) return null;
        const venceu = vencedoras.includes(casa);
        return (
          <span
            key={casa}
            data-casa={casa}
            data-cor={cor}
            style={{ top: `${(linha / LINHAS) * 100}%`, "--linhas": linha + 1 } as CSSProperties}
            className="ficha-caindo absolute inset-x-0 h-1/6 p-[7%]"
          >
            <Ficha
              cor={cor}
              className={`size-full transition-opacity duration-300 ${
                vencedoras.length > 0 && !venceu ? "opacity-35" : ""
              }`}
            />
            {venceu && (
              <span className="absolute inset-[24%] rounded-full border-4 border-white" />
            )}
          </span>
        );
      })}
    </button>
  );
}

const RAIO_DO_FURO = 0.43;

/** Retângulo de 7x6 com um círculo por casa; o "evenodd" deixa os círculos vazados. */
const DESENHO_DA_MOLDURA = [
  `M0 0H${COLUNAS}V${LINHAS}H0Z`,
  ...Array.from({ length: TOTAL_CASAS }, (_, casa) => {
    const x = (casa % COLUNAS) + 0.5 - RAIO_DO_FURO;
    const y = Math.floor(casa / COLUNAS) + 0.5;
    const r = RAIO_DO_FURO;
    return `M${x} ${y}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0Z`;
  }),
].join("");

/**
 * Fica na frente das fichas, como no jogo físico: por isso elas aparecem
 * passando pelos furos enquanto caem. Não recebe cliques.
 */
function Moldura() {
  return (
    <svg
      aria-hidden
      viewBox={`0 0 ${COLUNAS} ${LINHAS}`}
      className="pointer-events-none absolute inset-0 size-full overflow-visible fill-slate-800 stroke-slate-800"
    >
      <path d={DESENHO_DA_MOLDURA} fillRule="evenodd" strokeWidth={0.08} />
    </svg>
  );
}

function descreverColuna(casas: Casas, coluna: number): string {
  const livre = linhaLivre(casas, coluna);
  if (livre === null) return `Coluna ${coluna + 1}, cheia`;

  const fichas = Array.from({ length: LINHAS - 1 - livre }, (_, i) =>
    casas[indice(LINHAS - 1 - i, coluna)],
  );
  if (fichas.length === 0) return `Coluna ${coluna + 1}, vazia`;
  return `Coluna ${coluna + 1}, de baixo para cima: ${fichas.join(", ")}`;
}
