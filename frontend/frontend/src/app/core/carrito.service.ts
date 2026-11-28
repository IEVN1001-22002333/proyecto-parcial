import { Injectable, computed, signal } from '@angular/core';

export interface LineaCarrito {
  producto_id: number;
  nombre: string;
  precio_base: number;
  foto_url: string | null;
  cantidad: number;
}

const CLAVE_CARRITO = 'cap_checos_carrito';

@Injectable({ providedIn: 'root' })
export class CarritoService {
  private contenido = signal<LineaCarrito[]>(this.leer());
  readonly cantidad = computed(() => this.contenido().reduce((suma, l) => suma + l.cantidad, 0));

  lineas(): LineaCarrito[] {
    return this.leer();
  }

  guardar(lineas: LineaCarrito[]) {
    localStorage.setItem(CLAVE_CARRITO, JSON.stringify(lineas));
    this.contenido.set(lineas);
  }

  clave(linea: LineaCarrito): string {
    return `${linea.producto_id}`;
  }

  agregar(producto: any) {
    const lineas = this.lineas();
    const existente = lineas.find(l => l.producto_id === producto.id);
    if (existente) {
      existente.cantidad += 1;
    } else {
      lineas.push({
        producto_id: producto.id,
        nombre: producto.nombre,
        precio_base: Number(producto.precio_base),
        foto_url: producto.foto_url,
        cantidad: 1,
      });
    }
    this.guardar(lineas);
  }

  piezas(): number {
    return this.cantidad();
  }

  vaciar() {
    localStorage.removeItem(CLAVE_CARRITO);
    this.contenido.set([]);
  }

  private leer(): LineaCarrito[] {
    const dato = localStorage.getItem(CLAVE_CARRITO);
    const lineas: LineaCarrito[] = dato ? JSON.parse(dato) : [];
    return lineas;
  }
}
