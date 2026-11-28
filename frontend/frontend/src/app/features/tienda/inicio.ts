import { Component, OnInit, inject, signal } from '@angular/core';
import { DecimalPipe } from '@angular/common';
import { RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';
import { urlFoto } from '../../core/foto';
import { RevealDirective } from '../../shared/reveal.directive';
import { ParallaxDirective } from '../../shared/parallax.directive';

@Component({
  selector: 'app-tienda-inicio',
  imports: [RouterLink, DecimalPipe, RevealDirective, ParallaxDirective],
  templateUrl: './inicio.html',
})
export class TiendaInicioComponent implements OnInit {
  private api = inject(ApiService);

  /** Primeras piezas del catálogo real (mismo endpoint que /catalogo, solo lectura). */
  destacados: any[] = [];

  /** Acordeón "El arte de habitar": un solo panel abierto a la vez. */
  readonly abierto = signal(0);

  readonly pilares = [
    {
      titulo: 'Madera de calidad y detalles artesanales',
      texto: 'Mobiliario de alma vintage. Piezas que transforman espacios en historias.',
    },
    {
      titulo: 'Armado opcional',
      texto: 'Si lo prefieres, puedes solicitar el armado de tu mueble por un costo adicional.'
    },
    {
      titulo: 'Garantía de 12 meses',
      texto: 'Cobertura por defecto de fabricación en cada pieza.',
    },
    {
      titulo: '5% de descuento por 2 o más piezas',
      texto: 'Se calcula en tu carrito y el sistema confirma el total final al registrar el pedido.',
    },
  ];

  /** La frase de cierre aparece palabra por palabra. */
  readonly frase = [
    'No seguimos tendencias.'.split(' '),
    'Recuperamos el arte de hacer hogar.'.split(' '),
  ];

  readonly cinta = ['Mobiliario de alma vintage', 'Madera de calidad', 'Detalles artesanales', 'Diseñado para perdurar'];

  ngOnInit() {
    this.api.get<any[]>('/tienda/productos').subscribe({
      next: r => (this.destacados = r.slice(0, 3)),
      error: () => (this.destacados = []),
    });
  }

  foto(producto: any): string | null {
    return urlFoto(producto?.foto_url);
  }

  alternar(indice: number) {
    this.abierto.update(actual => (actual === indice ? -1 : indice));
  }

  /** Posición acumulada de cada palabra para escalonar la animación entre líneas. */
  indicePalabra(linea: number, palabra: number): number {
    let antes = 0;
    for (let i = 0; i < linea; i++) antes += this.frase[i].length;
    return antes + palabra;
  }
}
