import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DatePipe, DecimalPipe } from '@angular/common';
import { ApiService } from '../../core/services/api.service';
import { hoyISO } from '../../shared/fechas';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { PestanasComponent, Pestana } from '../../shared/pestanas';
import { AbcComponent } from '../abc/abc';

@Component({
  selector: 'app-proveedores',
  imports: [FormsModule, DatePipe, DecimalPipe, AbcComponent, PaginadorComponent, ModalComponent, PestanasComponent],
  templateUrl: './proveedores.html',
})
export class ProveedoresComponent implements OnInit {
  private api = inject(ApiService);
  proveedores: any[] = [];
  materias: any[] = [];
  compras: any[] = [];
  reposicion: any[] = [];
  nueva = { proveedor_id: '', materia_id: '', cantidad: 1, costo_total: 0, fecha: hoyISO() };
  error = '';
  mensaje = '';
  mostrarCompra = false;
  vista = 'proveedores';
  pestanas: Pestana[] = [
    { clave: 'proveedores', titulo: 'Proveedores' },
    { clave: 'compras', titulo: 'Compras' },
    { clave: 'reposicion', titulo: 'Reposición' },
  ];
  pagReposicion = new Paginacion();
  pagCompras = new Paginacion();

  ngOnInit() {
    this.cargarTodo();
  }

  cargarTodo() {
    this.api.get<any[]>('/proveedores').subscribe(r => (this.proveedores = r));
    this.api.get<any[]>('/materias-primas').subscribe(r => (this.materias = r));
    this.api.get<any[]>('/materias-primas/reposicion').subscribe(r => (this.reposicion = r));
    this.api.get<any[]>('/compras').subscribe(r => (this.compras = r));
  }

  get materiaElegida(): any {
    return this.materias.find(m => String(m.id) === String(this.nueva.materia_id));
  }

  get porPieza(): boolean {
    const largo = this.materiaElegida?.largo_cm;
    return largo !== null && largo !== undefined;
  }

  cambiarMateria(id: string) {
    this.nueva.materia_id = id;
    if (this.porPieza) {
      this.nueva.cantidad = Math.max(1, Math.ceil(Number(this.nueva.cantidad) || 1));
    }
  }

  registrar() {
    this.error = '';
    if (this.porPieza && !Number.isInteger(Number(this.nueva.cantidad))) {
      this.error = 'Esta materia se compra por pieza completa; la cantidad debe ser un número entero';
      return;
    }
    this.api.post('/compras', {
      proveedor_id: Number(this.nueva.proveedor_id),
      materia_id: Number(this.nueva.materia_id),
      cantidad: Number(this.nueva.cantidad),
      costo_total: Number(this.nueva.costo_total),
      fecha: this.nueva.fecha,
    }).subscribe({
      next: () => {
        this.mensaje = 'Compra registrada y materia prima repuesta';
        this.mostrarCompra = false;
        this.nueva = { proveedor_id: '', materia_id: '', cantidad: 1, costo_total: 0, fecha: hoyISO() };
        this.cargarTodo();
      },
      error: e => (this.error = e.error?.error ?? 'No se pudo registrar la compra'),
    });
  }

  eliminarCompra(compra: any) {
    this.error = '';
    if (!confirm('¿Revertir esta compra? La materia prima se restará del inventario.')) {
      return;
    }
    this.api.delete(`/compras/${compra.id}`).subscribe({
      next: () => this.cargarTodo(),
      error: e => (this.error = e.error?.error ?? 'No se pudo revertir la compra'),
    });
  }

  pedirA(materia: any) {
    this.nueva.materia_id = String(materia.id);
    this.nueva.proveedor_id = materia.proveedor_id ? String(materia.proveedor_id) : '';
    const falta = Number(materia.faltante);
    const porPieza = materia.largo_cm !== null && materia.largo_cm !== undefined;
    this.nueva.cantidad = porPieza ? Math.max(1, Math.ceil(falta)) : falta;
    this.abrirCompra();
  }

  abrirCompra() {
    this.error = '';
    this.mensaje = '';
    this.mostrarCompra = true;
  }
}
