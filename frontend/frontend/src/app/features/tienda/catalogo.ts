import { Component, OnDestroy, OnInit, inject } from '@angular/core';
import { DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { CarritoService } from '../../core/carrito.service';
import { urlFoto } from '../../core/foto';
import { RevealDirective } from '../../shared/reveal.directive';

type Orden = 'destacados' | 'precio_asc' | 'precio_desc';

@Component({
  selector: 'app-tienda-catalogo',
  imports: [DecimalPipe, RouterLink, RevealDirective],
  templateUrl: './catalogo.html',
})
export class TiendaCatalogoComponent implements OnInit, OnDestroy {
  private api = inject(ApiService);
  private carrito = inject(CarritoService);
  productos: any[] = [];
  mensaje = '';

  // Estado de interfaz (no afecta a las llamadas al backend)
  cargando = true;
  errorCarga = '';
  busqueda = '';
  orden: Orden = 'destacados';
  mensajeSaliendo = false;
  agregadoId: number | null = null;
  readonly esqueletos = [1, 2, 3, 4, 5, 6, 7, 8];
  readonly ordenes: { valor: Orden; etiqueta: string }[] = [
    { valor: 'destacados', etiqueta: 'Destacados' },
    { valor: 'precio_asc', etiqueta: 'Precio: menor a mayor' },
    { valor: 'precio_desc', etiqueta: 'Precio: mayor a menor' },
  ];

  private temporizadores: ReturnType<typeof setTimeout>[] = [];

  ngOnInit() {
    this.api.get<any[]>('/tienda/productos').subscribe({
      next: r => {
        this.productos = r;
        this.cargando = false;
      },
      error: e => {
        this.cargando = false;
        this.errorCarga = e.error?.error ?? 'No se pudo cargar el catálogo';
      },
    });
  }

  ngOnDestroy() {
    this.temporizadores.forEach(clearTimeout);
  }

  fotoDe(producto: any): string | null {
    return urlFoto(producto.foto_url);
  }

  /** Lista filtrada y ordenada en el navegador a partir de lo que devolvió el backend. */
  visibles(): any[] {
    const texto = this.busqueda.trim().toLowerCase();
    let lista = texto
      ? this.productos.filter(p => `${p.nombre ?? ''} ${p.descripcion ?? ''}`.toLowerCase().includes(texto))
      : [...this.productos];
    if (this.orden === 'precio_asc') {
      lista = lista.sort((a, b) => Number(a.precio_base) - Number(b.precio_base));
    } else if (this.orden === 'precio_desc') {
      lista = lista.sort((a, b) => Number(b.precio_base) - Number(a.precio_base));
    }
    return lista;
  }

  buscar(evento: Event) {
    this.busqueda = (evento.target as HTMLInputElement).value;
  }

  limpiar() {
    this.busqueda = '';
    this.orden = 'destacados';
  }

  agregar(producto: any) {
    this.carrito.agregar(producto);
    this.mensaje = `${producto.nombre} agregado al carrito`;
    this.mensajeSaliendo = false;
    this.agregadoId = producto.id;

    this.temporizadores.forEach(clearTimeout);
    this.temporizadores = [
      setTimeout(() => (this.agregadoId = null), 1400),
      setTimeout(() => (this.mensajeSaliendo = true), 2800),
      setTimeout(() => {
        this.mensaje = '';
        this.mensajeSaliendo = false;
      }, 3200),
    ];
  }
}
