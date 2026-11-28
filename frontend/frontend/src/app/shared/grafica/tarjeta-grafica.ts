import { Component, input } from '@angular/core';
import { GraficaComponent } from './grafica';
import { Grafica } from './grafica.types';

@Component({
  selector: 'app-tarjeta-grafica',
  imports: [GraficaComponent],
  template: `
    <section class="adm-card h-full">
      <div class="adm-card-head">
        <div>
          <h2 class="adm-card-title">{{ titulo() }}</h2>
          @if (subtitulo()) { <p class="adm-card-sub">{{ subtitulo() }}</p> }
        </div>
      </div>
      <div class="adm-card-body">
        @if (grafica().vacia) {
          <p class="adm-empty">Aún no hay datos para mostrar</p>
        } @else {
          <div [class]="alto()">
            <app-grafica [tipo]="grafica().tipo" [datos]="grafica().datos" [opciones]="grafica().opciones" />
          </div>
        }
      </div>
    </section>
  `,
})
export class TarjetaGraficaComponent {
  titulo = input.required<string>();
  subtitulo = input('');
  grafica = input.required<Grafica>();
  alto = input('h-64');
}
