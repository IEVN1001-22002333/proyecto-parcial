import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { mesActualISO } from '../../shared/fechas';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';

@Component({
  selector: 'app-ventas',
  imports: [FormsModule, DatePipe, DecimalPipe, PaginadorComponent, ModalComponent],
  templateUrl: './ventas.html',
})
export class VentasComponent implements OnInit {
  private api = inject(ApiService);
  mes = mesActualISO();
  resumen: any = null;
  pagos: any[] = [];
  pedidos: any[] = [];
  mostrarForm = false;
  nuevo = { pedido_id: '', monto: 0, metodo: 'transferencia', estado: 'pendiente' };
  error = '';
  paginacion = new Paginacion();

  ngOnInit() {
    this.cargar();
    this.api.get<any>('/pedidos').subscribe(r => (this.pedidos = r.pedidos));
  }

  cargar() {
    this.api.get<any>(`/ventas/resumen?mes=${this.mes}`).subscribe(r => (this.resumen = r));
    this.api.get<any[]>('/pagos').subscribe(r => (this.pagos = r));
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  cambiarEstado(pago: any, estado: string) {
    this.api.put(`/pagos/${pago.id}`, { estado }).subscribe({
      next: () => this.cargar(),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  registrar() {
    this.error = '';
    this.api.post('/pagos', {
      pedido_id: Number(this.nuevo.pedido_id),
      monto: Number(this.nuevo.monto),
      metodo: this.nuevo.metodo,
      estado: this.nuevo.estado,
    }).subscribe({
      next: () => {
        this.nuevo = { pedido_id: '', monto: 0, metodo: 'transferencia', estado: 'pendiente' };
        this.mostrarForm = false;
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }
}
