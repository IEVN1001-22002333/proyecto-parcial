import { Component, input, model } from '@angular/core';

export interface Pestana {
  clave: string;
  titulo: string;
}

@Component({
  selector: 'app-pestanas',
  template: `
    <nav class="flex flex-wrap gap-2 border-b border-stone-200 pb-3" aria-label="Secciones">
      @for (p of opciones(); track p.clave) {
        <button type="button" (click)="activa.set(p.clave)" [attr.aria-pressed]="activa() === p.clave"
          [class]="'rounded-md px-4 py-2 text-sm font-medium transition ' + (activa() === p.clave ? 'bg-cc-sidebar text-white' : 'bg-white text-slate-600 ring-1 ring-stone-200 hover:bg-stone-50')">
          {{ p.titulo }}
        </button>
      }
    </nav>
  `,
})
export class PestanasComponent {
  opciones = input.required<Pestana[]>();
  activa = model.required<string>();
}
