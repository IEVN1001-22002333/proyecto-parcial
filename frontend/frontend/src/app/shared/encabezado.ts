import { Component, input } from '@angular/core';

@Component({
  selector: 'app-encabezado',
  template: `
    <div class="flex flex-wrap items-start justify-between gap-4">
      <div class="min-w-0">
        @if (seccion()) {
          <h2 class="text-lg font-semibold text-slate-900">{{ titulo() }}</h2>
        } @else {
          <h1 class="text-2xl font-semibold tracking-tight text-slate-900">{{ titulo() }}</h1>
        }
        @if (subtitulo()) {
          <p class="mt-1 text-sm text-slate-500">{{ subtitulo() }}</p>
        }
      </div>
      <div class="flex flex-wrap items-center gap-3">
        <ng-content />
      </div>
    </div>
  `,
})
export class EncabezadoComponent {
  titulo = input.required<string>();
  subtitulo = input('');
  seccion = input(false);
}
