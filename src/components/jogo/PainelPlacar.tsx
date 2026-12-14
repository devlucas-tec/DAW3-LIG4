import type { Placar } from "@/hooks/usePlacar";
import { COR_CPU, COR_HUMANO } from "@/lib/jogo/partida";
import type { Cor } from "@/lib/jogo/tabuleiro";
import { Ficha } from "./Ficha";

export function PainelPlacar({ placar }: { placar: Placar }) {
  return (
    <dl aria-label="Placar" className="grid grid-cols-3 rounded-2xl bg-white p-4 shadow-sm">
      <Item rotulo="Você" valor={placar.humano} cor={COR_HUMANO} />
      <Item rotulo="Empates" valor={placar.empate} />
      <Item rotulo="CPU" valor={placar.cpu} cor={COR_CPU} />
    </dl>
  );
}

interface ItemProps {
  rotulo: string;
  valor: number;
  cor?: Cor;
}

function Item({ rotulo, valor, cor }: ItemProps) {
  return (
    <div className="flex flex-col items-center gap-1">
      <dt className="flex items-center gap-2 text-sm font-medium text-slate-600">
        {cor && <Ficha cor={cor} className="size-3.5" />}
        {rotulo}
      </dt>
      <dd className="text-3xl font-bold tabular-nums">{valor}</dd>
    </div>
  );
}
