import { Component, input } from '@angular/core';

@Component({
  selector: 'app-kpi',
  template: `
    <div class="adm-panel h-full p-5">
      <p class="text-sm text-slate-500">{{ etiqueta() }}</p>
      <p class="mt-1 text-2xl font-semibold tracking-tight text-slate-900">{{ valor() }}</p>
      @if (detalle()) {
        <p class="mt-1 text-xs text-slate-400">{{ detalle() }}</p>
      }
    </div>
  `,
})
export class KpiComponent {
  etiqueta = input.required<string>();
  valor = input.required<string>();
  detalle = input('');
}
