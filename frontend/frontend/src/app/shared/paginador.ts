import { Component, input } from '@angular/core';
import { Paginacion } from './paginacion';

@Component({
  selector: 'app-paginador',
  template: `
    @if (total() > 0) {
      <div class="flex flex-wrap items-center justify-between gap-3 border-t border-stone-200 px-4 py-3 text-xs text-slate-500">
        <span>Mostrando {{ desde() }}–{{ hasta() }} de {{ total() }}</span>
        @if (paginas() > 1) {
          <div class="flex items-center gap-2">
            <button type="button" class="adm-btn adm-btn-outline adm-btn-sm" [disabled]="pagina() === 1" (click)="paginacion().anterior(total())" aria-label="Página anterior">‹</button>
            <span class="tabular-nums">Página {{ pagina() }} de {{ paginas() }}</span>
            <button type="button" class="adm-btn adm-btn-outline adm-btn-sm" [disabled]="pagina() === paginas()" (click)="paginacion().siguiente(total())" aria-label="Página siguiente">›</button>
          </div>
        }
      </div>
    }
  `,
})
export class PaginadorComponent {
  paginacion = input.required<Paginacion>();
  total = input.required<number>();

  pagina(): number {
    return this.paginacion().actual(this.total());
  }

  paginas(): number {
    return this.paginacion().totalPaginas(this.total());
  }

  desde(): number {
    return (this.pagina() - 1) * this.paginacion().tamano + 1;
  }

  hasta(): number {
    return Math.min(this.pagina() * this.paginacion().tamano, this.total());
  }
}
