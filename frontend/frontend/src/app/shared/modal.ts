import { Component, input, output } from '@angular/core';

@Component({
  selector: 'app-modal',
  host: { '(document:keydown.escape)': 'cerrar.emit()' },
  template: `
    <div class="fixed inset-0 z-50 flex items-start justify-center overflow-y-auto bg-slate-900/60 p-4 sm:p-8" (click)="alFondo()">
      <div role="dialog" aria-modal="true" [attr.aria-label]="titulo()" [class]="'w-full rounded-lg bg-white shadow-2xl ring-1 ring-stone-200 ' + ancho()" (click)="$event.stopPropagation()">
        <div class="flex items-center justify-between gap-4 border-b border-stone-200 px-5 py-4">
          <h2 class="text-base font-semibold text-slate-900">{{ titulo() }}</h2>
          <button type="button" (click)="cerrar.emit()" aria-label="Cerrar" class="adm-btn adm-btn-outline adm-btn-sm">✕</button>
        </div>
        <div class="space-y-5 p-5">
          <ng-content />
        </div>
      </div>
    </div>
  `,
})
export class ModalComponent {
  titulo = input.required<string>();
  ancho = input('max-w-3xl');
  cerrarAlFondo = input(true);
  cerrar = output<void>();

  alFondo() {
    if (this.cerrarAlFondo()) {
      this.cerrar.emit();
    }
  }
}
