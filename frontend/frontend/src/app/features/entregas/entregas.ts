import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { aFechaISO } from '../../shared/fechas';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';

@Component({
  selector: 'app-entregas',
  imports: [FormsModule, DatePipe, PaginadorComponent, ModalComponent],
  templateUrl: './entregas.html',
})
export class EntregasComponent implements OnInit {
  private api = inject(ApiService);
  private route = inject(ActivatedRoute);
  entregas: any[] = [];
  indicadores: any = null;
  pedidos: any[] = [];
  buscar = '';
  mostrarForm = false;
  fechaSugerida = '';
  nueva = { pedido_id: '', direccion: '', paqueteria: '', numero_guia: '', fecha_envio: '' };
  contenidoNuevo: any[] = [];
  seguimiento: any = null;
  contenidoSeguimiento: any[] = [];
  edicion = { direccion: '', paqueteria: '', numero_guia: '', fecha_envio: '' };
  pasos = [
    { estado: 'pendiente', titulo: 'Pendiente' },
    { estado: 'en_ruta', titulo: 'En ruta' },
    { estado: 'entregado', titulo: 'Entregado' },
  ];
  error = '';
  mensaje = '';
  paginacion = new Paginacion();

  ngOnInit() {
    const planear = this.route.snapshot.queryParamMap.get('planear');
    this.cargar();
    if (planear) {
      this.nuevoEnvio(planear);
    }
  }

  get filtradas(): any[] {
    const q = this.buscar.trim().toLowerCase();
    if (!q) {
      return this.entregas;
    }
    return this.entregas.filter(e =>
      [e.folio, e.cliente, etiquetaEstado(e.estado), e.paqueteria, e.numero_guia, e.direccion]
        .some(valor => String(valor ?? '').toLowerCase().includes(q)),
    );
  }

  alBuscar(texto: string) {
    this.buscar = texto;
    this.paginacion.reiniciar();
  }

  pedidosSinEntrega(): any[] {
    const conEntrega = this.entregas.map(e => e.pedido_id);
    return this.pedidos.filter(p => !conEntrega.includes(p.id) && p.faltante === 0 && p.estado !== 'entregado');
  }

  cargar() {
    this.api.get<any[]>('/entregas').subscribe(r => {
      this.entregas = r;
      if (this.seguimiento) {
        this.seguimiento = r.find(e => e.id === this.seguimiento.id) ?? null;
      }
    });
    this.api.get<any>('/pedidos').subscribe(p => (this.pedidos = p.pedidos));
    this.api.get<any>('/entregas/indicadores').subscribe(r => (this.indicadores = r));
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  pasoAlcanzado(paso: string): boolean {
    const orden = this.pasos.map(p => p.estado);
    return orden.indexOf(paso) <= orden.indexOf(this.seguimiento.estado);
  }

  nuevoEnvio(pedidoId: any = '') {
    this.error = '';
    this.mensaje = '';
    this.nueva = { pedido_id: pedidoId ? String(pedidoId) : '', direccion: '', paqueteria: '', numero_guia: '', fecha_envio: '' };
    this.contenidoNuevo = [];
    this.fechaSugerida = '';
    if (pedidoId) {
      this.alElegirPedido(pedidoId);
    }
    this.mostrarForm = true;
  }

  alElegirPedido(pedidoId: any) {
    this.contenidoNuevo = [];
    this.fechaSugerida = '';
    if (!pedidoId) {
      return;
    }
    this.api.get<any>(`/pedidos/${pedidoId}`).subscribe(r => {
      this.contenidoNuevo = r.detalles;
      this.fechaSugerida = aFechaISO(r.pedido.fecha_entrega);
      if (!this.nueva.direccion) {
        this.nueva.direccion = r.pedido.direccion_entrega ?? '';
      }
    });
  }

  piezas(detalles: any[]): number {
    return detalles.reduce((suma, d) => suma + Number(d.cantidad), 0);
  }

  ver(entrega: any) {
    this.error = '';
    this.mensaje = '';
    this.seguimiento = entrega;
    this.edicion = {
      direccion: entrega.direccion ?? '',
      paqueteria: entrega.paqueteria ?? '',
      numero_guia: entrega.numero_guia ?? '',
      fecha_envio: aFechaISO(entrega.fecha_envio),
    };
    this.contenidoSeguimiento = [];
    this.api.get<any>(`/pedidos/${entrega.pedido_id}`).subscribe(r => (this.contenidoSeguimiento = r.detalles));
  }

  guardarDatos() {
    this.error = '';
    this.mensaje = '';
    this.api.put(`/entregas/${this.seguimiento.id}`, {
      direccion: this.edicion.direccion,
      paqueteria: this.edicion.paqueteria || null,
      numero_guia: this.edicion.numero_guia || null,
      fecha_envio: this.edicion.fecha_envio || null,
    }).subscribe({
      next: () => {
        this.mensaje = 'Datos del envío guardados';
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  marcar(entrega: any, estado: string) {
    this.error = '';
    this.api.put(`/entregas/${entrega.id}`, { estado }).subscribe({
      next: () => this.cargar(),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  marcarDano(entrega: any, valor: boolean) {
    this.api.put(`/entregas/${entrega.id}`, { dano_traslado: valor }).subscribe({
      next: () => this.cargar(),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  calificar(entrega: any, calificacion: number) {
    this.error = '';
    this.api.put(`/entregas/${entrega.id}`, { calificacion: calificacion === null ? null : Number(calificacion) }).subscribe({
      next: () => this.cargar(),
      error: e => {
        this.error = e.error?.error ?? 'Ocurrió un error';
        this.cargar();
      },
    });
  }

  crear() {
    this.error = '';
    this.api.post('/entregas', {
      pedido_id: Number(this.nueva.pedido_id),
      direccion: this.nueva.direccion,
      paqueteria: this.nueva.paqueteria,
      numero_guia: this.nueva.numero_guia,
      fecha_envio: this.nueva.fecha_envio || null,
    }).subscribe({
      next: () => {
        this.mostrarForm = false;
        this.mensaje = 'Envío planeado';
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }
}
