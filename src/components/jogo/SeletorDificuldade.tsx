import { NIVEIS, type Dificuldade } from "@/lib/jogo/cpu";

const DIFICULDADES = Object.keys(NIVEIS) as Dificuldade[];

interface SeletorDificuldadeProps {
  valor: Dificuldade;
  aoMudar: (dificuldade: Dificuldade) => void;
}

export function SeletorDificuldade({ valor, aoMudar }: SeletorDificuldadeProps) {
  return (
    <fieldset>
      <legend className="mx-auto mb-2 text-sm font-medium text-slate-600">
        Dificuldade da CPU
      </legend>
      <div className="grid grid-cols-3 gap-1 rounded-xl bg-slate-200 p-1">
        {DIFICULDADES.map((dificuldade) => (
          <label
            key={dificuldade}
            className="cursor-pointer rounded-lg py-2 text-center text-sm font-medium text-slate-600 has-checked:bg-white has-checked:text-slate-900 has-checked:shadow-sm has-focus-visible:ring-2 has-focus-visible:ring-slate-800"
          >
            <input
              type="radio"
              name="dificuldade"
              value={dificuldade}
              checked={dificuldade === valor}
              onChange={() => aoMudar(dificuldade)}
              className="sr-only"
            />
            {NIVEIS[dificuldade].rotulo}
          </label>
        ))}
      </div>
    </fieldset>
  );
}
