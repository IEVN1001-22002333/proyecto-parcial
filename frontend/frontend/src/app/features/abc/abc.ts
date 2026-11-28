import { Component, OnInit, inject, output } from '@angular/core';
import { DatePipe, DecimalPipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { claseEstado, etiquetaEstado } from '../../core/estado';
import { aFechaISO, aFechaLocal } from '../../shared/fechas';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { AbcConfig, Campo, Columna } from './configs';

@Component({
  selector: 'app-abc',
  imports: [FormsModule, DatePipe, DecimalPipe, PaginadorComponent, ModalComponent],
  templateUrl: './abc.html',
})
export class AbcComponent implements OnInit {
  private api = inject(ApiService);
  private route = inject(ActivatedRoute);
  cambios = output<void>();
  config!: AbcConfig;
  filas: any[] = [];
  buscar = '';
  paginacion = new Paginacion();
  formulario: Record<string, any> = {};
  editandoId: number | null = null;
  filaEditando: any = null;
  mostrarForm = false;
  viendo: any = null;
  mensaje = '';
  error = '';

  ngOnInit() {
    this.config = this.route.snapshot.data['config'];
    this.config.campos
      .filter(c => c.origen)
      .forEach(c => this.api.get<any[]>(c.origen!).subscribe(r => {
        c.opciones = [{ valor: '', etiqueta: '—' }, ...r.map(x => ({ valor: String(x.id), etiqueta: x.nombre }))];
      }));
    this.cargar();
  }

  get filasFiltradas(): any[] {
    const q = this.buscar.trim().toLowerCase();
    if (!q) {
      return this.filas;
    }
    return this.filas.filter(f => Object.values(f).some(v => String(v ?? '').toLowerCase().includes(q)));
  }

  get filasPagina(): any[] {
    return this.paginacion.recortar(this.filasFiltradas);
  }

  alBuscar(texto: string) {
    this.buscar = texto;
    this.paginacion.reiniciar();
  }

  bloqueado(campo: Campo): boolean {
    return !!this.editandoId && !!campo.bloqueadoSi && !!this.filaEditando?.[campo.bloqueadoSi];
  }

  camposVisibles(): Campo[] {
    return this.config.campos.filter(c => !(this.editandoId && c.soloAlta));
  }

  cargar() {
    this.api.get<any>(this.config.endpoint).subscribe({
      next: (respuesta) => {
        this.filas = Array.isArray(respuesta) ? respuesta : respuesta[this.config.campoLista!];
      },
      error: (e) => this.mostrarError(e),
    });
  }

  nuevo() {
    this.editandoId = null;
    this.filaEditando = null;
    this.formulario = {};
    this.config.campos.forEach(c => (this.formulario[c.campo] = c.type === 'checkbox' ? true : ''));
    this.limpiarMensajes();
    this.mostrarForm = true;
  }

  editar(fila: any) {
    this.editandoId = fila.id;
    this.filaEditando = fila;
    this.formulario = {};
    this.config.campos.forEach(c => {
      const valor = fila[c.campo];
      this.formulario[c.campo] = c.type === 'date' ? this.fechaISO(valor) : (valor ?? (c.type === 'checkbox' ? true : ''));
    });
    this.limpiarMensajes();
    this.mostrarForm = true;
  }

  guardar() {
    const cuerpo = this.armarCuerpo();
    if (!cuerpo) {
      return;
    }
    const peticion = this.editandoId
      ? this.api.put(`${this.config.endpoint}/${this.editandoId}`, cuerpo)
      : this.api.post(this.config.endpoint, cuerpo);

    peticion.subscribe({
      next: () => {
        this.mensaje = 'Guardado correctamente';
        this.mostrarForm = false;
        this.cargar();
        this.cambios.emit();
      },
      error: (e) => this.mostrarError(e),
    });
  }

  eliminar(fila: any) {
    if (!confirm('¿Seguro que quieres eliminar este registro?')) {
      return;
    }
    this.api.delete(`${this.config.endpoint}/${fila.id}`).subscribe({
      next: () => {
        this.mensaje = 'Eliminado correctamente';
        this.cargar();
        this.cambios.emit();
      },
      error: (e) => this.mostrarError(e),
    });
  }

  ver(fila: any) {
    this.viendo = fila;
  }

  texto(columna: Columna, fila: any): string {
    const valor = fila[columna.campo];
    switch (columna.tipo) {
      case 'moneda':
        return `${Number(valor).toLocaleString('es-MX')} MXN`;
      case 'cantidad':
        return valor === null || valor === undefined ? '—' : String(+Number(valor).toFixed(4));
      case 'fecha':
        return aFechaLocal(valor)?.toLocaleDateString('es-MX') ?? '—';
      case 'estado':
        return etiquetaEstado(valor);
      case 'booleano':
        return valor ? 'Activo' : 'Inactivo';
      case 'rol':
        return this.rolEtiqueta(valor);
      default:
        return this.formatear(valor);
    }
  }

  claseEstado(valor: string): string {
    return claseEstado(valor);
  }

  etiquetaEstado(valor: string): string {
    return etiquetaEstado(valor);
  }

  rolEtiqueta(valor: string): string {
    return valor === 'admin' ? 'Administrativo' : 'Cliente';
  }

  formatear(valor: any): string {
    if (typeof valor === 'boolean') {
      return valor ? 'Sí' : 'No';
    }
    return valor === null || valor === undefined || valor === '' ? '—' : String(valor);
  }

  private esRequerido(campo: Campo): boolean {
    return !!campo.obligatorio && !(this.editandoId && campo.type === 'password');
  }

  private armarCuerpo(): Record<string, any> | null {
    const cuerpo: Record<string, any> = {};
    for (const campo of this.camposVisibles()) {
      if (this.bloqueado(campo)) {
        continue;
      }
      const valor = this.formulario[campo.campo];
      if (campo.type === 'checkbox') {
        cuerpo[campo.campo] = !!valor;
        continue;
      }
      if (valor === '' || valor === null || valor === undefined) {
        if (this.esRequerido(campo)) {
          this.error = `${campo.etiqueta} es obligatorio`;
          return null;
        }
        if (this.editandoId && campo.type !== 'password') {
          cuerpo[campo.campo] = null;
        }
        continue;
      }
      cuerpo[campo.campo] = campo.type === 'number' ? Number(valor) : valor;
    }
    return cuerpo;
  }

  private fechaISO(valor: any): string {
    return aFechaISO(valor);
  }

  private limpiarMensajes() {
    this.mensaje = '';
    this.error = '';
  }

  private mostrarError(e: any) {
    this.error = e.error?.error ?? 'Ocurrió un error';
  }
}
