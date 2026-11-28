import { Component, OnInit, inject } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { PestanasComponent, Pestana } from '../../shared/pestanas';
import { AbcComponent } from '../abc/abc';

@Component({
  selector: 'app-inventario-materia-prima',
  imports: [DatePipe, DecimalPipe, RouterLink, AbcComponent, PaginadorComponent, PestanasComponent],
  templateUrl: './inventario-materia-prima.html',
})
export class InventarioMateriaPrimaComponent implements OnInit {
  private api = inject(ApiService);
  vista = 'materias';
  pestanas: Pestana[] = [
    { clave: 'materias', titulo: 'Materias primas' },
    { clave: 'reposicion', titulo: 'Reposición' },
    { clave: 'restos', titulo: 'Restos' },
    { clave: 'movimientos', titulo: 'Movimientos' },
  ];
  reposicion: any[] = [];
  movimientos: any[] = [];
  restos: any[] = [];
  mermas: any[] = [];
  mensaje = '';
  error = '';
  confirmando: string | null = null;
  pagReposicion = new Paginacion();
  pagMovimientos = new Paginacion();
  pagRestos = new Paginacion();
  pagMermas = new Paginacion();

  ngOnInit() {
    this.cargar();
  }

  cargar() {
    this.api.get<any[]>('/materias-primas/reposicion').subscribe(r => (this.reposicion = r));
    this.api.get<any[]>('/materias-primas/movimientos').subscribe(r => (this.movimientos = r));
    this.api.get<any[]>('/restos').subscribe(r => (this.restos = r));
    this.api.get<any[]>('/mermas').subscribe(r => (this.mermas = r));
  }

  cambiarVista(clave: string) {
    this.vista = clave;
    this.confirmando = null;
    this.mensaje = '';
    this.error = '';
    this.cargar();
  }

  inutiles(): number {
    return this.restos.filter(r => !r.util).length;
  }

  recuperables(): number {
    return this.mermas.filter(m => m.util).length;
  }

  pedirConfirmacion(clave: string) {
    this.confirmando = clave;
  }

  cancelarConfirmacion() {
    this.confirmando = null;
  }

  eliminarResto(resto: any) {
    this.confirmando = null;
    this.mensaje = '';
    this.error = '';
    this.api.delete<any>(`/restos/${resto.id}`).subscribe({
      next: r => {
        this.mensaje = r.mensaje;
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  eliminarMerma(merma: any) {
    this.confirmando = null;
    this.mensaje = '';
    this.error = '';
    this.api.delete<any>(`/mermas/${merma.id}`).subscribe({
      next: r => {
        this.mensaje = r.mensaje;
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  recuperarMermas() {
    this.mensaje = '';
    this.error = '';
    this.api.post<any>('/mermas/recuperar', {}).subscribe({
      next: r => {
        this.mensaje = r.recuperadas
          ? `${r.recuperadas} merma(s) regresaron a restos porque ya caben en una receta`
          : 'Ninguna merma cabe en las recetas actuales';
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  descartar(resto: any) {
    this.mensaje = '';
    this.error = '';
    this.api.post<any>(`/restos/${resto.id}/descartar`, {}).subscribe({
      next: r => {
        this.mensaje = r.mensaje;
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }

  descartarInutiles() {
    this.mensaje = '';
    this.error = '';
    this.api.post<any>('/restos/descartar-inutiles', {}).subscribe({
      next: r => {
        this.mensaje = `${r.descartados} resto(s) descartado(s) y registrado(s) como merma`;
        this.cargar();
      },
      error: e => (this.error = e.error?.error ?? 'Ocurrió un error'),
    });
  }
}
