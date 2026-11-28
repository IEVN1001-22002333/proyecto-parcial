import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { DatePipe, DecimalPipe } from '@angular/common';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { aFechaISO } from '../../shared/fechas';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { AvisosService } from '../../shared/avisos.service';

@Component({
  selector: 'app-pedidos',
  imports: [FormsModule, RouterLink, DatePipe, DecimalPipe, PaginadorComponent, ModalComponent],
  templateUrl: './pedidos.html',
})
export class PedidosComponent implements OnInit {
  private api = inject(ApiService);
  private confirmador = inject(AvisosService);
  pedidos: any[] = [];
  clientes: any[] = [];
  productos: any[] = [];
  buscar = '';
  filtroEstado = '';
  detalle: any = null;
  mostrarForm = false;
  editandoId: number | null = null;
  nuevo = this.formularioVacio();
  mensaje = '';
  aviso = '';
  error = '';
  paginacion = new Paginacion();
  estados = ['pendiente', 'en_produccion', 'pagado', 'enviado', 'entregado'];

  ngOnInit() {
    this.cargar();
    this.api.get<any>('/clientes').subscribe(r => (this.clientes = r.clientes));
    this.api.get<any[]>('/productos').subscribe(r => (this.productos = r));
  }

  get filtrados(): any[] {
    const q = this.buscar.trim().toLowerCase();
    return this.pedidos.filter(p =>
      (!q || String(p.folio).toLowerCase().includes(q) || String(p.cliente).toLowerCase().includes(q)) &&
      (!this.filtroEstado || p.estado === this.filtroEstado)
    );
  }

  get paginaPedidos(): any[] {
    return this.paginacion.recortar(this.filtrados);
  }

  alFiltrar() {
    this.paginacion.reiniciar();
  }

  puedeEditar(pedido: any): boolean {
    return pedido.estado === 'pendiente' || pedido.estado === 'en_produccion';
  }

  cambiarEstado(pedido: any, estado: string) {
    this.mensaje = '';
    this.aviso = '';
    this.error = '';
    this.api.put(`/pedidos/${pedido.id}`, { estado }).subscribe({
      next: () => this.cargar(),
      error: e => {
        this.mostrarError(e);
        this.cargar();
      },
    });
  }

  opcionesEstado(pedido: any): string[] {
    const opciones = [pedido.estado];
    if (pedido.estado === 'pagado') {
      opciones.push('enviado');
    }
    if (pedido.estado === 'enviado') {
      opciones.push('entregado');
    }
    return opciones;
  }

  puedePlanearEntrega(pedido: any): boolean {
    return !pedido.tiene_entrega && pedido.faltante === 0 && pedido.estado !== 'entregado';
  }

  puedeEliminar(pedido: any): boolean {
    return (pedido.estado === 'pendiente' || pedido.estado === 'en_produccion') &&
      !pedido.tiene_pagos && !pedido.tiene_entrega;
  }

  get resumen() {
    const lista = this.filtrados;
    return { cantidad: lista.length, monto: lista.reduce((suma, p) => suma + Number(p.total), 0) };
  }

  cargar() {
    this.api.get<any>('/pedidos').subscribe({
      next: r => (this.pedidos = r.pedidos),
      error: e => this.mostrarError(e),
    });
  }

  nuevoPedido() {
    this.editandoId = null;
    this.nuevo = this.formularioVacio();
    this.mensaje = '';
    this.aviso = '';
    this.error = '';
    this.mostrarForm = true;
  }

  editar(pedido: any) {
    this.api.get<any>(`/pedidos/${pedido.id}`).subscribe({
      next: r => {
        this.editandoId = pedido.id;
        this.nuevo = {
          cliente_id: String(r.pedido.cliente_id),
          armado_opcional: r.pedido.armado_opcional,
          fecha_entrega: aFechaISO(r.pedido.fecha_entrega),
          direccion_entrega: r.pedido.direccion_entrega ?? '',
          items: r.detalles.map((d: any) => ({ producto_id: String(d.producto_id), cantidad: d.cantidad })),
        };
        this.mensaje = '';
        this.aviso = '';
        this.error = '';
        this.mostrarForm = true;
      },
      error: e => this.mostrarError(e),
    });
  }

  verDetalle(pedido: any) {
    this.api.get<any>(`/pedidos/${pedido.id}`).subscribe({
      next: r => (this.detalle = r),
      error: e => this.mostrarError(e),
    });
  }

  async eliminar(pedido: any) {
    if (!(await this.confirmador.confirmar(`¿Eliminar el pedido ${pedido.folio}?`, { textoConfirmar: 'Eliminar' }))) {
      return;
    }
    this.api.delete(`/pedidos/${pedido.id}`).subscribe({
      next: () => {
        this.mensaje = 'Pedido eliminado y existencias liberadas';
        this.detalle = null;
        this.cargar();
      },
      error: e => this.mostrarError(e),
    });
  }

  agregarItem() {
    this.nuevo.items.push({ producto_id: '', cantidad: 1 });
  }

  quitarItem(indice: number) {
    this.nuevo.items.splice(indice, 1);
  }

  guardar() {
    this.error = '';
    this.aviso = '';
    const items = this.nuevo.items
      .filter(i => i.producto_id)
      .map(i => ({ producto_id: Number(i.producto_id), cantidad: Number(i.cantidad) }));
    const fecha_entrega = this.nuevo.fecha_entrega || null;

    if (items.length === 0) {
      this.error = 'El pedido necesita al menos un producto';
      return;
    }
    if (items.some(i => !Number.isInteger(i.cantidad) || i.cantidad < 1)) {
      this.error = 'La cantidad de cada producto debe ser un número entero mayor a 0';
      return;
    }
    if (!this.editandoId && (!this.nuevo.cliente_id || Number(this.nuevo.cliente_id) < 1)) {
      this.error = 'Selecciona un cliente para el pedido';
      return;
    }

    if (this.editandoId) {
      this.api.put(`/pedidos/${this.editandoId}`, {
        armado_opcional: this.nuevo.armado_opcional,
        fecha_entrega,
        direccion_entrega: this.nuevo.direccion_entrega,
        items,
      }).subscribe({
        next: (r: any) => this.terminarGuardado('Pedido actualizado', r.avisos),
        error: e => this.mostrarError(e),
      });
      return;
    }

    this.api.post('/pedidos', {
      cliente_id: Number(this.nuevo.cliente_id),
      armado_opcional: this.nuevo.armado_opcional,
      fecha_entrega,
      direccion_entrega: this.nuevo.direccion_entrega,
      items,
    }).subscribe({
      next: (r: any) => this.terminarGuardado('Pedido creado', r.avisos),
      error: e => this.mostrarError(e),
    });
  }

  private terminarGuardado(texto: string, avisos: any[] = []) {
    this.mensaje = texto;
    this.aviso = avisos.map(a => a.mensaje).join(' ');
    this.mostrarForm = false;
    this.editandoId = null;
    this.cargar();
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiqueta(valor: string): string {
    return etiquetaEstado(valor);
  }

  distribucion(): { estado: string; cantidad: number }[] {
    const conteo: Record<string, number> = {};
    for (const p of this.filtrados) {
      conteo[p.estado] = (conteo[p.estado] ?? 0) + 1;
    }
    return Object.entries(conteo).map(([estado, cantidad]) => ({ estado, cantidad }));
  }

  private formularioVacio() {
    return {
      cliente_id: '',
      armado_opcional: false,
      fecha_entrega: '',
      direccion_entrega: '',
      items: [{ producto_id: '', cantidad: 1 }] as { producto_id: any; cantidad: any }[],
    };
  }

  private mostrarError(e: any) {
    this.error = e.error?.error ?? 'Ocurrió un error';
  }
}
