import { Component, HostListener, inject } from '@angular/core';
import { AvisosService } from './avisos.service';

@Component({
  selector: 'app-avisos',
  template: `
    <div class="pointer-events-none fixed right-4 top-4 z-[70] flex w-full max-w-sm flex-col gap-3" aria-live="polite">
      @for (a of servicio.avisos(); track a.id) {
        <div role="alert" class="aviso-entrada pointer-events-auto flex items-start gap-3 rounded-lg border-l-4 bg-white p-4 text-gray-600 shadow-lg ring-1 ring-black/5"
          [class]="a.tipo === 'exito' ? 'border-emerald-500' : a.tipo === 'error' ? 'border-red-500' : 'border-sky-500'">
          <span class="inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
            [class]="a.tipo === 'exito' ? 'bg-emerald-100 text-emerald-600' : a.tipo === 'error' ? 'bg-red-100 text-red-600' : 'bg-sky-100 text-sky-600'">
            @if (a.tipo === 'exito') {
              <svg class="h-5 w-5" fill="currentColor" viewBox="0 0 20 20"><path d="M10 .5a9.5 9.5 0 1 0 9.5 9.5A9.51 9.51 0 0 0 10 .5Zm3.707 8.207-4 4a1 1 0 0 1-1.414 0l-2-2a1 1 0 0 1 1.414-1.414L9 10.586l3.293-3.293a1 1 0 0 1 1.414 1.414Z"/></svg>
            } @else if (a.tipo === 'error') {
              <svg class="h-5 w-5" fill="currentColor" viewBox="0 0 20 20"><path d="M10 .5a9.5 9.5 0 1 0 9.5 9.5A9.51 9.51 0 0 0 10 .5Zm3.707 11.793a1 1 0 1 1-1.414 1.414L10 11.414l-2.293 2.293a1 1 0 0 1-1.414-1.414L8.586 10 6.293 7.707a1 1 0 0 1 1.414-1.414L10 8.586l2.293-2.293a1 1 0 0 1 1.414 1.414L11.414 10l2.293 2.293Z"/></svg>
            } @else {
              <svg class="h-5 w-5" fill="currentColor" viewBox="0 0 20 20"><path d="M10 .5a9.5 9.5 0 1 0 9.5 9.5A9.51 9.51 0 0 0 10 .5ZM9.5 4a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3ZM12 15H8a1 1 0 0 1 0-2h1v-3H8a1 1 0 0 1 0-2h2a1 1 0 0 1 1 1v4h1a1 1 0 0 1 0 2Z"/></svg>
            }
          </span>
          <p class="flex-1 pt-1 text-sm font-medium text-gray-800">{{ a.texto }}</p>
          <button type="button" (click)="servicio.cerrar(a.id)" aria-label="Cerrar aviso" class="rounded-lg p-1 text-gray-400 hover:bg-gray-100 hover:text-gray-700">
            <svg class="h-4 w-4" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 14 14"><path stroke-linecap="round" d="m1 1 12 12M13 1 1 13"/></svg>
          </button>
        </div>
      }
    </div>

    @if (servicio.confirmacion(); as c) {
      <div class="fixed inset-0 z-[80] flex items-center justify-center bg-gray-900/50 p-4" role="dialog" aria-modal="true" (click)="servicio.responder(false)">
        <div class="aviso-entrada w-full max-w-md rounded-2xl bg-white p-6 text-center shadow-xl" (click)="$event.stopPropagation()">
          <div class="mx-auto mb-4 flex h-12 w-12 items-center justify-center rounded-full"
            [class]="c.peligro ? 'bg-red-100 text-red-600' : 'bg-amber-100 text-amber-600'">
            <svg class="h-6 w-6" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" d="M12 9v4m0 4h.01M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z"/></svg>
          </div>
          <h3 class="text-lg font-semibold text-gray-900">{{ c.titulo }}</h3>
          <p class="mt-2 text-sm text-gray-500">{{ c.mensaje }}</p>
          <div class="mt-6 flex justify-center gap-3">
            <button type="button" (click)="servicio.responder(false)" class="rounded-lg border border-gray-200 bg-white px-5 py-2.5 text-sm font-medium text-gray-700 hover:bg-gray-100">{{ c.textoCancelar }}</button>
            <button type="button" (click)="servicio.responder(true)" class="rounded-lg px-5 py-2.5 text-sm font-medium text-white"
              [class]="c.peligro ? 'bg-red-600 hover:bg-red-700' : 'bg-slate-800 hover:bg-slate-700'">{{ c.textoConfirmar }}</button>
          </div>
        </div>
      </div>
    }
  `,
})
export class AvisosComponent {
  servicio = inject(AvisosService);

  @HostListener('document:keydown.escape')
  cancelar() {
    if (this.servicio.confirmacion()) {
      this.servicio.responder(false);
    }
  }
}
