"use client";

import { useMemo, useSyncExternalStore } from "react";
import type { Resultado } from "@/lib/jogo/partida";

export type Placar = Record<Resultado, number>;

const CHAVE = "lig4:placar";
const ZERADO: Placar = { humano: 0, cpu: 0, empate: 0 };

/**
 * O placar fica no localStorage, para não se perder ao fechar a página.
 * Se o navegador bloquear o armazenamento, ele vale só até recarregar.
 */
let emMemoria: string | null = null;
const ouvintes = new Set<() => void>();

function lerTexto(): string | null {
  try {
    return localStorage.getItem(CHAVE) ?? emMemoria;
  } catch {
    return emMemoria;
  }
}

function salvar(placar: Placar) {
  emMemoria = JSON.stringify(placar);
  try {
    localStorage.setItem(CHAVE, emMemoria);
  } catch {
    // Sem armazenamento disponível: segue só com o valor em memória.
  }
  ouvintes.forEach((avisar) => avisar());
}

function interpretar(texto: string | null): Placar {
  if (texto === null) return ZERADO;
  try {
    const { humano, cpu, empate } = JSON.parse(texto) as Partial<Placar>;
    return { humano: Number(humano) || 0, cpu: Number(cpu) || 0, empate: Number(empate) || 0 };
  } catch {
    return ZERADO;
  }
}

function assinar(avisar: () => void) {
  ouvintes.add(avisar);
  // Mantém abas diferentes do jogo com o mesmo placar.
  window.addEventListener("storage", avisar);
  return () => {
    ouvintes.delete(avisar);
    window.removeEventListener("storage", avisar);
  };
}

function registrar(resultado: Resultado) {
  const atual = interpretar(lerTexto());
  salvar({ ...atual, [resultado]: atual[resultado] + 1 });
}

function zerar() {
  salvar(ZERADO);
}

export function usePlacar() {
  // No servidor não há localStorage: a página sai com o placar zerado.
  const texto = useSyncExternalStore(assinar, lerTexto, () => null);
  const placar = useMemo(() => interpretar(texto), [texto]);
  return { placar, registrar, zerar };
}
