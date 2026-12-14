"use client";

import { useEffect, useEffectEvent, useState } from "react";
import { escolherColuna, type Dificuldade } from "@/lib/jogo/cpu";
import { COR_CPU, COR_HUMANO, jogar, novaPartida, type Resultado } from "@/lib/jogo/partida";

/** Tempo para a ficha do humano terminar de cair antes de a CPU jogar. */
const ESPERA_DA_CPU_MS = 700;

/** Controla os turnos: recebe a jogada do humano e responde com a da CPU. */
export function usePartida(aoTerminar: (resultado: Resultado) => void) {
  const [partida, setPartida] = useState(novaPartida);
  const [dificuldade, setDificuldade] = useState<Dificuldade>("medio");

  const emAndamento = partida.resultado === null;
  const vezDoHumano = emAndamento && partida.vez === COR_HUMANO;
  const vezDaCpu = emAndamento && partida.vez === COR_CPU;

  function aplicarJogada(coluna: number) {
    const atualizada = jogar(partida, coluna);
    setPartida(atualizada);
    if (emAndamento && atualizada.resultado !== null) aoTerminar(atualizada.resultado);
  }

  const jogarCpu = useEffectEvent(() => {
    aplicarJogada(escolherColuna(partida.tabuleiro, COR_CPU, dificuldade));
  });

  // Uma nova partida no meio da espera cancela a jogada pendente.
  useEffect(() => {
    if (!vezDaCpu) return;
    const espera = setTimeout(() => jogarCpu(), ESPERA_DA_CPU_MS);
    return () => clearTimeout(espera);
  }, [vezDaCpu]);

  return {
    partida,
    dificuldade,
    vezDoHumano,
    setDificuldade,
    jogarHumano: (coluna: number) => {
      if (vezDoHumano) aplicarJogada(coluna);
    },
    reiniciar: () => setPartida(novaPartida()),
  };
}
