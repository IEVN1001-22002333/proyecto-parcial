import { Component, OnDestroy, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DecimalPipe } from '@angular/common';
import { firstValueFrom } from 'rxjs';
import { ApiService } from '../../core/services/api.service';
import { claseEstado } from '../../core/estado';
import { urlFoto } from '../../core/foto';
import { Paginacion } from '../../shared/paginacion';
import { PaginadorComponent } from '../../shared/paginador';
import { ModalComponent } from '../../shared/modal';
import { AvisosService } from '../../shared/avisos.service';
import { soloDecimal } from '../../shared/medidas';

interface LineaMaterial {
  materia_id: any;
  cantidad: any;
  largo_cm: any;
  ancho_cm: any;
  piezas: any;
}

@Component({
  selector: 'app-catalogo',
  imports: [FormsModule, DecimalPipe, PaginadorComponent, ModalComponent],
  templateUrl: './catalogo.html',
})
export class CatalogoComponent implements OnInit, OnDestroy {
  private api = inject(ApiService);
  private confirmador = inject(AvisosService);
  productos: any[] = [];
  materias: any[] = [];
  buscar = '';
  paginacion = new Paginacion();
  mostrarForm = false;
  viendo: any = null;
  materialesVistos: any[] = [];
  editandoId: number | null = null;
  skuActual = '';
  formulario = this.formularioVacio();
  lineas: LineaMaterial[] = [];
  archivo: File | null = null;
  vistaPrevia: string | null = null;
  fotoGuardada: string | null = null;
  guardando = false;
  mensaje = '';
  error = '';
  soloDecimal = soloDecimal;

  ngOnInit() {
    this.cargarProductos();
    this.api.get<any[]>('/materias-primas').subscribe(r => (this.materias = r.filter(m => m.activo)));
  }

  ngOnDestroy() {
    this.liberarVistaPrevia();
  }

  cargarProductos() {
    this.api.get<any[]>('/productos').subscribe({
      next: r => (this.productos = r),
      error: e => (this.error = e.error?.error ?? 'No se pudo cargar el catálogo'),
    });
  }

  get filtrados(): any[] {
    const q = this.buscar.trim().toLowerCase();
    return this.productos.filter(p => !q || `${p.nombre} ${p.sku}`.toLowerCase().includes(q));
  }

  get paginaProductos(): any[] {
    return this.paginacion.recortar(this.filtrados);
  }

  alBuscar(texto: string) {
    this.buscar = texto;
    this.paginacion.reiniciar();
  }

  foto(producto: any): string | null {
    return urlFoto(producto.foto_url);
  }

  claseEstado(activo: boolean): string {
    return claseEstado(activo ? 'activo' : 'inactivo');
  }

  nuevo() {
    this.editandoId = null;
    this.skuActual = '';
    this.formulario = this.formularioVacio();
    this.lineas = [];
    this.fotoGuardada = null;
    this.reiniciarArchivo();
    this.limpiarMensajes();
    this.mostrarForm = true;
  }

  ver(producto: any) {
    this.api.get<any[]>(`/productos/${producto.id}/materiales`).subscribe({
      next: materiales => {
        this.materialesVistos = materiales;
        this.viendo = producto;
      },
      error: e => (this.error = e.error?.error ?? 'No se pudo cargar el producto'),
    });
  }

  editarDesdeVista() {
    const producto = this.viendo;
    this.viendo = null;
    this.editar(producto);
  }

  editar(producto: any) {
    this.limpiarMensajes();
    this.api.get<any[]>(`/productos/${producto.id}/materiales`).subscribe({
      next: materiales => {
        this.editandoId = producto.id;
        this.skuActual = producto.sku;
        this.formulario = {
          nombre: producto.nombre ?? '',
          precio_base: producto.precio_base ?? '',
          largo_m: this.texto(producto.largo_m),
          ancho_m: this.texto(producto.ancho_m),
          alto_m: this.texto(producto.alto_m),
          garantia_meses: producto.garantia_meses ?? 12,
          peso_kg: producto.peso_kg ?? '',
          carga_maxima: producto.carga_maxima ?? '',
          tiempo_armado_min: producto.tiempo_armado_min ?? '',
          stock_minimo: producto.stock_minimo ?? 0,
          descripcion: producto.descripcion ?? '',
          activo: !!producto.activo,
        };
        this.lineas = materiales.map(m => ({
          materia_id: String(m.materia_id),
          cantidad: Number(m.cantidad),
          largo_cm: m.largo_cm === null ? '' : Number(m.largo_cm),
          ancho_cm: m.ancho_cm === null ? '' : Number(m.ancho_cm),
          piezas: Number(m.piezas ?? 1),
        }));
        this.fotoGuardada = urlFoto(producto.foto_url);
        this.reiniciarArchivo();
        this.mostrarForm = true;
      },
      error: e => (this.error = e.error?.error ?? 'No se pudo cargar el producto'),
    });
  }

  cancelar() {
    this.mostrarForm = false;
    this.reiniciarArchivo();
  }

  seleccionarArchivo(evento: Event) {
    const input = evento.target as HTMLInputElement;
    this.liberarVistaPrevia();
    this.archivo = input.files?.[0] ?? null;
    this.vistaPrevia = this.archivo ? URL.createObjectURL(this.archivo) : null;
  }

  agregarLinea() {
    this.lineas.push({ materia_id: '', cantidad: 1, largo_cm: '', ancho_cm: '', piezas: 1 });
  }

  quitarLinea(indice: number) {
    this.lineas.splice(indice, 1);
  }

  opcionesMaterias(linea: LineaMaterial): any[] {
    const usadas = this.lineas.filter(l => l !== linea).map(l => String(l.materia_id));
    return this.materias.filter(m => !usadas.includes(String(m.id)));
  }

  materia(linea: LineaMaterial): any {
    return this.materias.find(m => String(m.id) === String(linea.materia_id));
  }

  tieneMedida(linea: LineaMaterial): boolean {
    const materia = this.materia(linea);
    return !!materia && materia.largo_cm !== null && materia.largo_cm !== undefined;
  }

  esLineal(linea: LineaMaterial): boolean {
    const materia = this.materia(linea);
    return this.tieneMedida(linea) && (materia.ancho_cm === null || materia.ancho_cm === undefined);
  }

  piezasDe(linea: LineaMaterial): number {
    const piezas = Math.floor(Number(linea.piezas));
    return piezas >= 1 ? piezas : 1;
  }

  fraccionPieza(linea: LineaMaterial): number {
    if (this.esLineal(linea)) {
      return Number(linea.largo_cm) / Number(this.materia(linea).largo_cm);
    }
    if (this.tieneMedida(linea)) {
      const materia = this.materia(linea);
      const usada = Number(linea.largo_cm) * Number(linea.ancho_cm);
      return usada / (Number(materia.largo_cm) * Number(materia.ancho_cm));
    }
    return Number(linea.cantidad);
  }

  piezasPorTabla(linea: LineaMaterial): number {
    const materia = this.materia(linea);
    const largo = Number(linea.largo_cm);
    if (this.esLineal(linea)) {
      return Math.floor(Number(materia.largo_cm) / largo);
    }
    const ancho = Number(linea.ancho_cm);
    const tablaLargo = Number(materia.largo_cm);
    const tablaAncho = Number(materia.ancho_cm);
    if (largo <= tablaLargo && ancho <= tablaAncho) {
      return Math.floor(tablaLargo / largo) * Math.floor(tablaAncho / ancho);
    }
    if (ancho <= tablaLargo && largo <= tablaAncho) {
      return Math.floor(tablaLargo / ancho) * Math.floor(tablaAncho / largo);
    }
    return 0;
  }

  fraccion(linea: LineaMaterial): number {
    const porPieza = this.fraccionPieza(linea);
    return this.tieneMedida(linea) ? porPieza * this.piezasDe(linea) : porPieza;
  }

  rendimiento(linea: LineaMaterial): string {
    const materia = this.materia(linea);
    const fraccion = this.fraccion(linea);
    const porPieza = this.fraccionPieza(linea);
    if (!materia || !(fraccion > 0)) {
      return '';
    }
    if (this.tieneMedida(linea)) {
      if (porPieza > 1) {
        return `La pieza es más grande que una ${materia.unidad} (${materia.medida_estandar}).`;
      }
      const caben = this.piezasPorTabla(linea);
      if (caben < 1) {
        return `La pieza no cabe en una ${materia.unidad} (${materia.medida_estandar}).`;
      }
      const muebles = +(caben / this.piezasDe(linea)).toFixed(2);
      return `Cada mueble usa ${this.piezasDe(linea)} pieza(s). Con 1 ${materia.unidad} salen ${caben} piezas (${muebles} muebles); lo que sobra queda como restos.`;
    }
    return `Usa ${+fraccion.toFixed(4)} ${materia.unidad} por pieza.`;
  }

  descripcionMaterial(material: any): string {
    const piezas = Number(material.piezas) > 1 ? `${material.piezas} pzas de ` : '';
    if (material.largo_cm !== null && material.ancho_cm === null) {
      return `${piezas}${+Number(material.largo_cm)} cm de ${+Number(material.materia_largo_cm)} cm`;
    }
    if (material.largo_cm !== null && material.ancho_cm !== null) {
      return `${piezas}${+Number(material.largo_cm)} × ${+Number(material.ancho_cm)} cm de ${+Number(material.materia_largo_cm)} × ${+Number(material.materia_ancho_cm)} cm`;
    }
    return `${+Number(material.cantidad).toFixed(4)} ${material.unidad}`;
  }

  async guardar() {
    this.limpiarMensajes();
    const cuerpo = this.armarCuerpo();
    if (!cuerpo) {
      return;
    }
    this.guardando = true;
    try {
      const respuesta: any = this.editandoId
        ? await firstValueFrom(this.api.put(`/productos/${this.editandoId}`, cuerpo))
        : await firstValueFrom(this.api.post('/productos', cuerpo));
      const id = this.editandoId ?? respuesta.id;
      await this.subirFoto(id);
      this.mensaje = this.editandoId ? 'Producto actualizado' : 'Producto creado';
      this.mostrarForm = false;
      this.reiniciarArchivo();
      this.cargarProductos();
    } catch (e: any) {
      this.error = e.error?.error ?? 'No se pudo guardar el producto';
    } finally {
      this.guardando = false;
    }
  }

  async eliminar(producto: any) {
    if (!(await this.confirmador.confirmar(`¿Eliminar ${producto.nombre}?`, { textoConfirmar: 'Eliminar' }))) {
      return;
    }
    this.limpiarMensajes();
    try {
      await firstValueFrom(this.api.delete(`/productos/${producto.id}`));
      this.mensaje = 'Producto eliminado';
      this.cargarProductos();
    } catch (e: any) {
      this.error = e.error?.error ?? 'No se pudo eliminar el producto';
    }
  }

  private async subirFoto(productoId: number) {
    if (!this.archivo) {
      return;
    }
    const datos = new FormData();
    datos.append('foto', this.archivo);
    try {
      await firstValueFrom(this.api.upload(`/productos/${productoId}/foto`, datos));
    } catch (e: any) {
      throw { error: { error: `El producto se guardó, pero la foto no se pudo subir: ${e.error?.error ?? 'error desconocido'}` } };
    }
  }

  private armarCuerpo(): Record<string, any> | null {
    const f = this.formulario;
    if (!String(f.nombre).trim() || f.precio_base === '' || f.precio_base === null) {
      this.error = 'Nombre y precio base son obligatorios';
      return null;
    }
    const largo = Number(f.largo_m);
    const ancho = Number(f.ancho_m);
    const alto = Number(f.alto_m);
    if (!(largo > 0) || !(ancho > 0) || !(alto > 0)) {
      this.error = 'Escribe el largo, el ancho y el alto en metros';
      return null;
    }

    const materiales: Record<string, any>[] = [];
    for (const linea of this.lineas.filter(l => l.materia_id)) {
      if (this.tieneMedida(linea)) {
        const lineal = this.esLineal(linea);
        if (!(Number(linea.largo_cm) > 0) || (!lineal && !(Number(linea.ancho_cm) > 0))) {
          this.error = `Escribe cuántos cm usa cada pieza de ${this.materia(linea).nombre}`;
          return null;
        }
        if (this.fraccionPieza(linea) > 1 || this.piezasPorTabla(linea) < 1) {
          this.error = `La pieza es más grande que una unidad de ${this.materia(linea).nombre}`;
          return null;
        }
        const piezas = this.piezasDe(linea);
        materiales.push(lineal
          ? { materia_id: Number(linea.materia_id), largo_cm: Number(linea.largo_cm), piezas }
          : { materia_id: Number(linea.materia_id), largo_cm: Number(linea.largo_cm), ancho_cm: Number(linea.ancho_cm), piezas });
      } else {
        if (!(Number(linea.cantidad) > 0)) {
          this.error = 'La cantidad de cada material debe ser mayor a 0';
          return null;
        }
        materiales.push({ materia_id: Number(linea.materia_id), cantidad: Number(linea.cantidad) });
      }
    }

    const numero = (valor: any) => (valor === '' || valor === null ? null : Number(valor));
    return {
      nombre: String(f.nombre).trim(),
      precio_base: Number(f.precio_base),
      largo_m: largo,
      ancho_m: ancho,
      alto_m: alto,
      garantia_meses: Number(f.garantia_meses),
      peso_kg: numero(f.peso_kg),
      carga_maxima: f.carga_maxima || null,
      tiempo_armado_min: numero(f.tiempo_armado_min),
      stock_minimo: Number(f.stock_minimo) || 0,
      descripcion: f.descripcion || null,
      activo: !!f.activo,
      materiales,
    };
  }

  private texto(valor: any): string {
    return valor === null || valor === undefined ? '' : String(Number(valor));
  }

  private reiniciarArchivo() {
    this.liberarVistaPrevia();
    this.archivo = null;
    this.vistaPrevia = null;
  }

  private liberarVistaPrevia() {
    if (this.vistaPrevia) {
      URL.revokeObjectURL(this.vistaPrevia);
    }
  }

  private limpiarMensajes() {
    this.mensaje = '';
    this.error = '';
  }

  private formularioVacio() {
    return {
      nombre: '', precio_base: '' as any, largo_m: '', ancho_m: '', alto_m: '', garantia_meses: 12, peso_kg: '' as any,
      carga_maxima: '', tiempo_armado_min: '' as any, stock_minimo: 0, descripcion: '', activo: true,
    };
  }
}
