import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ApiService } from '../../core/services/api.service';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { PestanasComponent, Pestana } from '../../shared/pestanas';

@Component({
  selector: 'app-produccion',
  imports: [FormsModule, PaginadorComponent, ModalComponent, PestanasComponent],
  templateUrl: './produccion.html',
})
export class ProduccionComponent implements OnInit {
  private api = inject(ApiService);
  tablero: any = { por_iniciar: [], en_proceso: [], terminado: [] };
  productos: any[] = [];
  empleados: any[] = [];
  porFabricar: any[] = [];
  recetas: any[] = [];
  consumo: any = null;
  mostrarNueva = false;
  mostrarCarga = false;
  vista = 'tablero';
  pestanas: Pestana[] = [
    { clave: 'tablero', titulo: 'Tablero' },
    { clave: 'por_fabricar', titulo: 'Por fabricar' },
    { clave: 'recetas', titulo: 'Recetas' },
  ];
  pagRecetas = new Paginacion();
  nueva = { producto_id: '', piezas: 1 };
  seleccion: Record<number, string> = {};
  error = '';
  mensaje = '';
  columnas = [
    { clave: 'por_iniciar', titulo: 'Por iniciar' },
    { clave: 'en_proceso', titulo: 'En proceso' },
    { clave: 'terminado', titulo: 'Terminado' },
  ];
  pagColumnas: Record<string, Paginacion> = {
    por_iniciar: new Paginacion(),
    en_proceso: new Paginacion(),
    terminado: new Paginacion(),
  };
  pagPendientes = new Paginacion();
  pagCarga = new Paginacion();

  ngOnInit() {
    this.cargar();
    this.api.get<any[]>('/productos').subscribe(r => (this.productos = r.filter(p => p.activo)));
    this.api.get<any[]>('/empleados').subscribe(r => (this.empleados = r.filter(e => e.estado !== 'baja')));
  }

  cargar() {
    this.api.get<any>('/produccion').subscribe(r => (this.tablero = r));
    this.api.get<any[]>('/produccion/por-fabricar').subscribe(r => (this.porFabricar = r));
    this.api.get<any[]>('/produccion/recetas').subscribe(r => (this.recetas = r));
  }

  usoPorPieza(material: any): string {
    const piezas = Number(material.piezas) > 1 ? `${material.piezas} × ` : '';
    if (material.largo_cm !== null && material.ancho_cm === null) {
      return `${piezas}${+material.largo_cm} cm`;
    }
    if (material.largo_cm !== null && material.ancho_cm !== null) {
      return `${piezas}${+material.largo_cm} × ${+material.ancho_cm} cm`;
    }
    return `${this.redondear(material.cantidad ?? material.por_pieza)} ${material.unidad}`;
  }

  redondear(valor: number): number {
    return +Number(valor).toFixed(4);
  }

  verConsumo(orden: any) {
    this.error = '';
    this.api.get<any>(`/produccion/${orden.id}/consumo`).subscribe({
      next: r => (this.consumo = r),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  recetaSeleccionada(): any[] {
    const receta = this.recetas.find(r => String(r.producto_id) === String(this.nueva.producto_id));
    return receta ? receta.materiales : [];
  }

  totalNecesario(material: any): number {
    return material.cantidad * Number(this.nueva.piezas || 0);
  }

  abrirNueva() {
    this.error = '';
    this.mensaje = '';
    this.mostrarNueva = true;
  }

  piezas(clave: string): number {
    return (this.tablero[clave] ?? []).reduce((suma: number, o: any) => suma + Number(o.piezas), 0);
  }

  ordenesColumna(clave: string): any[] {
    return this.pagColumnas[clave].recortar(this.tablero[clave] ?? []);
  }

  preparar(fila: any) {
    this.nueva = { producto_id: String(fila.producto_id), piezas: fila.por_fabricar };
    this.abrirNueva();
  }

  libres(orden: any): any[] {
    const asignados = orden.empleados.map((e: any) => e.id);
    return this.empleados.filter(e => !asignados.includes(e.id));
  }

  asignar(orden: any) {
    const empleadoId = this.seleccion[orden.id];
    if (!empleadoId) {
      return;
    }
    this.error = '';
    this.api.post(`/produccion/${orden.id}/empleados`, { empleado_id: Number(empleadoId) }).subscribe({
      next: () => {
        this.seleccion[orden.id] = '';
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  get recetasPagina(): any[] {
    return this.pagRecetas.recortar(this.recetas);
  }

  quitar(orden: any, empleado: any) {
    this.error = '';
    this.api.delete(`/produccion/${orden.id}/empleados/${empleado.id}`).subscribe({
      next: () => this.cargar(),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  cargaPorEmpleado(): { empleado: any; ordenes: any[] }[] {
    const activas = [...this.tablero.por_iniciar, ...this.tablero.en_proceso];
    return this.empleados
      .map(empleado => ({
        empleado,
        ordenes: activas.filter(o => o.empleados.some((e: any) => e.id === empleado.id)),
      }))
      .sort((a, b) => b.ordenes.length - a.ordenes.length || a.empleado.nombre.localeCompare(b.empleado.nombre));
  }

  avanzar(orden: any, etapa: string) {
    this.error = '';
    this.mensaje = '';
    this.api.put(`/produccion/${orden.id}`, { etapa }).subscribe({
      next: () => {
        if (etapa === 'terminado') {
          this.mensaje = 'Orden terminada: las piezas entraron al inventario y se asignaron a pedidos pendientes';
        }
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  eliminar(orden: any) {
    this.error = '';
    this.api.delete(`/produccion/${orden.id}`).subscribe({
      next: () => this.cargar(),
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  crear() {
    this.error = '';
    this.mensaje = '';
    this.api.post('/produccion', { producto_id: Number(this.nueva.producto_id), piezas: Number(this.nueva.piezas) }).subscribe({
      next: () => {
        this.nueva = { producto_id: '', piezas: 1 };
        this.mostrarNueva = false;
        this.vista = 'tablero';
        this.mensaje = 'Orden creada y materia prima descontada';
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }
}
