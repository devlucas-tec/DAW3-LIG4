"use client";

import { usePartida } from "@/hooks/usePartida";
import { usePlacar } from "@/hooks/usePlacar";
import { PainelPlacar } from "./PainelPlacar";
import { SeletorDificuldade } from "./SeletorDificuldade";
import { Situacao } from "./Situacao";
import { Tabuleiro } from "./Tabuleiro";

export function Jogo() {
  const { placar, registrar, zerar } = usePlacar();
  const { partida, dificuldade, vezDoHumano, setDificuldade, jogarHumano, reiniciar } =
    usePartida(registrar);

  return (
    <div className="flex flex-col gap-5">
      <PainelPlacar placar={placar} />
      <Situacao partida={partida} />
      <Tabuleiro
        casas={partida.tabuleiro}
        vencedoras={partida.vencedoras}
        podeJogar={vezDoHumano}
        aoEscolher={jogarHumano}
      />
      <SeletorDificuldade valor={dificuldade} aoMudar={setDificuldade} />
      <div className="grid grid-cols-[1fr_auto] gap-3">
        <button
          type="button"
          onClick={reiniciar}
          className="rounded-xl bg-slate-800 px-4 py-3 font-semibold text-white hover:bg-slate-700"
        >
          {partida.resultado ? "Jogar novamente" : "Nova partida"}
        </button>
        <button
          type="button"
          onClick={() => {
            if (window.confirm("Zerar o placar?")) zerar();
          }}
          className="rounded-xl border border-slate-300 px-4 py-3 font-medium text-slate-700 hover:bg-slate-200"
        >
          Zerar placar
        </button>
      </div>
    </div>
  );
}
