import { Component, OnInit, inject } from '@angular/core';
import { DecimalPipe } from '@angular/common';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { CarritoService } from '../../core/carrito.service';
import { urlFoto } from '../../core/foto';
import { RevealDirective } from '../../shared/reveal.directive';

@Component({
  selector: 'app-tienda-producto-detalle',
  imports: [DecimalPipe, RouterLink, RevealDirective],
  templateUrl: './producto-detalle.html',
})
export class TiendaProductoDetalleComponent implements OnInit {
  private api = inject(ApiService);
  private carrito = inject(CarritoService);
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  producto: any = null;
  error = '';

  ngOnInit() {
    const id = this.route.snapshot.paramMap.get('id');
    this.api.get<any>(`/tienda/productos/${id}`).subscribe({
      next: r => (this.producto = r),
      error: e => (this.error = e.error?.error ?? 'No se pudo cargar el producto'),
    });
  }

  foto(): string | null {
    return urlFoto(this.producto?.foto_url);
  }

  /** Ficha técnica armada dinámicamente: solo se listan los datos que el producto trae. */
  especificaciones(): { etiqueta: string; valor: string }[] {
    const p = this.producto;
    if (!p) return [];
    const filas: { etiqueta: string; valor: string }[] = [];
    if (p.medidas) filas.push({ etiqueta: 'Medidas', valor: String(p.medidas) });
    if (p.peso_kg) filas.push({ etiqueta: 'Peso', valor: `${p.peso_kg} kg` });
    if (p.carga_maxima) filas.push({ etiqueta: 'Carga máxima', valor: String(p.carga_maxima) });
    if (p.tiempo_armado_min) filas.push({ etiqueta: 'Tiempo de armado', valor: `${p.tiempo_armado_min} min` });
    if (p.garantia_meses) filas.push({ etiqueta: 'Garantía', valor: `${p.garantia_meses} meses` });
    return filas;
  }

  agregar() {
    this.carrito.agregar(this.producto);
    this.router.navigate(['/carrito']);
  }
}
