import { ChartData, ChartOptions, ChartType } from 'chart.js';

export interface Grafica {
  tipo: ChartType;
  datos: ChartData<any>;
  opciones: ChartOptions<any>;
  vacia: boolean;
}
