import { Component, OnInit, inject } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { RevealDirective } from '../../shared/reveal.directive';
import { CountUpDirective } from '../../shared/count-up.directive';

@Component({
  selector: 'app-tienda-historial',
  imports: [DatePipe, DecimalPipe, RouterLink, RevealDirective, CountUpDirective],
  templateUrl: './historial.html',
})
export class TiendaHistorialComponent implements OnInit {
  private api = inject(ApiService);
  pedidos: any[] = [];
  error = '';
  cargando = true;
  readonly esqueletos = [1, 2, 3];

  ngOnInit() {
    this.api.get<any[]>('/tienda/pedidos').subscribe({
      next: r => {
        this.pedidos = r;
        this.cargando = false;
      },
      error: e => {
        this.cargando = false;
        this.error = e.error?.error ?? 'No se pudo cargar tu historial';
      },
    });
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  totalComprado(): number {
    return this.pedidos.reduce((suma, p) => suma + Number(p.total), 0);
  }
}
