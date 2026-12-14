import type { Cor } from "@/lib/jogo/tabuleiro";

const CORES: Record<Cor, string> = {
  vermelho: "from-red-400 to-red-700",
  azul: "from-blue-400 to-blue-700",
};

interface FichaProps {
  cor: Cor;
  className?: string;
}

export function Ficha({ cor, className = "" }: FichaProps) {
  return (
    <span
      aria-hidden
      className={`block rounded-full bg-radial-[at_35%_30%] ${CORES[cor]} ${className}`}
    />
  );
}
