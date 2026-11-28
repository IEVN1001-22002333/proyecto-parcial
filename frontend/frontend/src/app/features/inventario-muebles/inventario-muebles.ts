import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe } from '@angular/common';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { PestanasComponent, Pestana } from '../../shared/pestanas';

@Component({
  selector: 'app-inventario-muebles',
  imports: [FormsModule, DatePipe, PaginadorComponent, ModalComponent, PestanasComponent],
  templateUrl: './inventario-muebles.html',
})
export class InventarioMueblesComponent implements OnInit {
  private api = inject(ApiService);
  existencias: any[] = [];
  reposicion: any[] = [];
  movimientos: any[] = [];
  mostrarForm = false;
  vista = 'existencias';
  pestanas: Pestana[] = [
    { clave: 'existencias', titulo: 'Existencias' },
    { clave: 'reposicion', titulo: 'Reposición' },
    { clave: 'movimientos', titulo: 'Movimientos' },
  ];
  buscar = '';
  mensaje = '';
  error = '';
  mov = { producto_id: '', tipo: 'entrada', cantidad: 1, motivo: '' };
  pagExistencias = new Paginacion();
  pagMovimientos = new Paginacion();

  ngOnInit() {
    this.cargar();
  }

  cargar() {
    this.api.get<any[]>('/inventario').subscribe(r => (this.existencias = r));
    this.api.get<any[]>('/inventario/reposicion').subscribe(r => (this.reposicion = r));
    this.api.get<any[]>('/inventario/movimientos').subscribe(r => (this.movimientos = r));
  }

  filtradas(): any[] {
    const q = this.buscar.trim().toLowerCase();
    return this.existencias.filter(e => !q || `${e.nombre} ${e.sku}`.toLowerCase().includes(q));
  }

  alBuscar(texto: string) {
    this.buscar = texto;
    this.pagExistencias.reiniciar();
  }

  ancho(stock: number): number {
    const maximo = Math.max(12, ...this.existencias.map(e => Number(e.stock)));
    return Math.min(100, Math.round((Number(stock) / maximo) * 100));
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  registrar() {
    this.error = '';
    this.api.post('/inventario/movimientos', {
      producto_id: Number(this.mov.producto_id),
      tipo: this.mov.tipo,
      cantidad: Number(this.mov.cantidad),
      motivo: this.mov.motivo,
    }).subscribe({
      next: () => {
        this.mensaje = 'Movimiento registrado';
        this.mostrarForm = false;
        this.mov = { producto_id: '', tipo: 'entrada', cantidad: 1, motivo: '' };
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'No se pudo registrar'),
    });
  }
}
