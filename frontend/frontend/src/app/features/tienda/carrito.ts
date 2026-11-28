import { Component, OnDestroy, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DecimalPipe } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { CarritoService, LineaCarrito } from '../../core/carrito.service';
import { urlFoto } from '../../core/foto';
import { RevealDirective } from '../../shared/reveal.directive';
import { CountUpDirective } from '../../shared/count-up.directive';

@Component({
  selector: 'app-tienda-carrito',
  imports: [FormsModule, DecimalPipe, RouterLink, RevealDirective, CountUpDirective],
  templateUrl: './carrito.html',
})
export class TiendaCarritoComponent implements OnInit, OnDestroy {
  private api = inject(ApiService);
  private carrito = inject(CarritoService);
  private router = inject(Router);
  lineas: LineaCarrito[] = [];
  armado = false;
  costoArmado = 0;
  metodoPago = 'tarjeta';
  fechaEntrega = '';
  direccion = { calle: '', colonia: '', ciudad: '', estado: '', cp: '', referencias: '' };
  error = '';
  avisos: any[] = [];

  // Estado de interfaz
  enviando = false;
  saliendo = new Set<string>();
  private temporizadores: ReturnType<typeof setTimeout>[] = [];

  ngOnInit() {
    this.lineas = this.carrito.lineas();
    this.verificar();
    this.api.get<any>('/tienda/configuracion').subscribe({
      next: r => (this.costoArmado = Number(r.costo_armado) || 0),
    });
  }

  ngOnDestroy() {
    this.temporizadores.forEach(clearTimeout);
  }

  descuentoPorcentaje = 0.05;

  activas(): LineaCarrito[] {
    return this.lineas.filter(l => !this.saliendo.has(this.clave(l)));
  }

  piezas(): number {
    return this.activas().reduce((suma, l) => suma + l.cantidad, 0);
  }

  subtotal(): number {
    return this.activas().reduce((suma, l) => suma + l.precio_base * l.cantidad, 0);
  }

  armadoTotal(): number {
    return this.armado ? this.costoArmado : 0;
  }

  descuento(): number {
    return this.piezas() >= 2 ? this.subtotal() * this.descuentoPorcentaje : 0;
  }

  total(): number {
    return this.subtotal() - this.descuento() + this.armadoTotal();
  }

  porcentaje(): number {
    return Math.round(this.descuentoPorcentaje * 100);
  }

  /** Avance (0–100) hacia la regla de descuento de 2 piezas, solo para la barra visual. */
  progresoDescuento(): number {
    return Math.min(this.piezas() / 2, 1) * 100;
  }

  clave(linea: LineaCarrito): string {
    return this.carrito.clave(linea);
  }

  fotoDe(linea: LineaCarrito): string | null {
    return urlFoto(linea.foto_url);
  }

  cambiar() {
    this.lineas = this.lineas.filter(l => l.cantidad > 0);
    this.carrito.guardar(this.activas());
    this.verificar();
  }

  verificar() {
    const items = this.activas()
      .filter(l => Number(l.cantidad) >= 1)
      .map(l => ({ producto_id: l.producto_id, cantidad: Number(l.cantidad) }));
    if (items.length === 0) {
      this.avisos = [];
      return;
    }
    this.api.post<any>('/tienda/pedidos/verificar', { items }).subscribe({
      next: r => (this.avisos = r.avisos),
      error: () => (this.avisos = []),
    });
  }

  sumar(linea: LineaCarrito) {
    linea.cantidad = Number(linea.cantidad || 0) + 1;
    this.cambiar();
  }

  restar(linea: LineaCarrito) {
    if (Number(linea.cantidad) > 1) {
      linea.cantidad = Number(linea.cantidad) - 1;
      this.cambiar();
    }
  }

  quitar(linea: LineaCarrito) {
    // La línea se desliza hacia afuera y después se elimina del carrito
    const clave = this.clave(linea);
    this.saliendo.add(clave);
    this.carrito.guardar(this.activas());
    this.verificar();
    this.temporizadores.push(
      setTimeout(() => {
        this.lineas = this.lineas.filter(l => this.clave(l) !== clave);
        this.saliendo.delete(clave);
      }, 340),
    );
  }

  campoDireccionFaltante(): string | null {
    const campos: [keyof typeof this.direccion, string][] = [
      ['calle', 'calle y número'],
      ['colonia', 'colonia'],
      ['ciudad', 'ciudad'],
      ['estado', 'estado'],
      ['cp', 'código postal'],
    ];
    return campos.find(([campo]) => !this.direccion[campo].trim())?.[1] ?? null;
  }

  confirmar() {
    this.error = '';
    if (this.activas().length === 0) {
      this.error = 'Tu carrito está vacío';
      return;
    }
    const faltante = this.campoDireccionFaltante();
    if (faltante) {
      this.error = `Escribe tu ${faltante} para la entrega`;
      return;
    }
    if (!/^\d{5}$/.test(this.direccion.cp.trim())) {
      this.error = 'El código postal debe tener 5 dígitos';
      return;
    }
    this.enviando = true;
    this.api.post('/tienda/pedidos', {
      direccion: this.direccion,
      armado_opcional: this.armado,
      metodo_pago: this.metodoPago,
      fecha_entrega: this.fechaEntrega || null,
      items: this.activas().map(l => ({ producto_id: l.producto_id, cantidad: l.cantidad })),
    }).subscribe({
      next: (r: any) => {
        this.carrito.vaciar();
        this.router.navigate(['/pedidos', r.id]);
      },
      error: (e) => {
        this.enviando = false;
        this.error = e.error?.error ?? 'No se pudo completar el pedido';
      },
    });
  }
}
