import { Component, OnInit, inject } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { ActivatedRoute, RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { urlFoto } from '../../core/foto';
import { RevealDirective } from '../../shared/reveal.directive';
import { CountUpDirective } from '../../shared/count-up.directive';

@Component({
  selector: 'app-tienda-pedido-detalle',
  imports: [DatePipe, DecimalPipe, RouterLink, RevealDirective, CountUpDirective],
  templateUrl: './pedido-detalle.html',
})
export class TiendaPedidoDetalleComponent implements OnInit {
  private api = inject(ApiService);
  private route = inject(ActivatedRoute);
  datos: any = null;
  error = '';
  pedidoId = '';
  readonly estrellas = [1, 2, 3, 4, 5];
  elegida = 0;
  sobre = 0;
  enviando = false;
  errorCalificacion = '';

  get calificacionGuardada(): number | null {
    return this.datos?.entrega?.calificacion ?? null;
  }

  get puedeCalificar(): boolean {
    return this.datos?.pedido.estado === 'entregado' && this.calificacionGuardada === null;
  }

  calificar() {
    if (!this.elegida) {
      this.errorCalificacion = 'Elige de 1 a 5 estrellas';
      return;
    }
    this.errorCalificacion = '';
    this.enviando = true;
    this.api.post(`/tienda/pedidos/${this.pedidoId}/calificacion`, { calificacion: this.elegida }).subscribe({
      next: () => {
        this.enviando = false;
        this.cargar();
      },
      error: e => {
        this.enviando = false;
        this.errorCalificacion = e.error?.error ?? 'No se pudo guardar tu calificación';
      },
    });
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  fotoDe(detalle: any): string | null {
    return urlFoto(detalle.foto_url);
  }

  ngOnInit() {
    this.pedidoId = this.route.snapshot.paramMap.get('id') ?? '';
    this.cargar();
  }

  private cargar() {
    this.api.get<any>(`/tienda/pedidos/${this.pedidoId}`).subscribe({
      next: r => (this.datos = r),
      error: e => (this.error = e.error?.error ?? 'No se pudo cargar el pedido'),
    });
  }
}
