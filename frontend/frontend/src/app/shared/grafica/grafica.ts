import { Component, ElementRef, OnDestroy, effect, input, viewChild } from '@angular/core';
import { Chart, ChartData, ChartOptions, ChartType, registerables } from 'chart.js';

Chart.register(...registerables);
Chart.defaults.font.family = "'Inter Variable', 'Inter', ui-sans-serif, system-ui, sans-serif";
Chart.defaults.color = '#64748b';

@Component({
  selector: 'app-grafica',
  template: '<canvas #lienzo></canvas>',
  host: { class: 'relative block h-full w-full' },
})
export class GraficaComponent implements OnDestroy {
  tipo = input.required<ChartType>();
  datos = input.required<ChartData<any>>();
  opciones = input<ChartOptions<any>>({});
  private lienzo = viewChild<ElementRef<HTMLCanvasElement>>('lienzo');
  private grafica: Chart | null = null;
  private tipoActual: ChartType | null = null;

  constructor() {
    effect(() => {
      const lienzo = this.lienzo();
      const tipo = this.tipo();
      const datos = this.datos();
      const opciones = { responsive: true, maintainAspectRatio: false, ...this.opciones() };
      if (!lienzo) {
        return;
      }
      if (this.grafica && this.tipoActual === tipo) {
        this.grafica.data = datos;
        this.grafica.options = opciones;
        this.grafica.update();
        return;
      }
      this.grafica?.destroy();
      this.grafica = new Chart(lienzo.nativeElement, { type: tipo, data: datos, options: opciones });
      this.tipoActual = tipo;
    });
  }

  ngOnDestroy() {
    this.grafica?.destroy();
  }
}
