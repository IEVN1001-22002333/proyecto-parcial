import { Component, OnInit, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { DecimalPipe } from '@angular/common';
import { ApiService } from '../../core/services/api.service';
import { TarjetaGraficaComponent } from '../../shared/grafica/tarjeta-grafica';
import { Grafica } from '../../shared/grafica/grafica.types';
import * as graficas from './dashboard-graficas';
import { COLOR } from './dashboard-graficas';

interface Meta {
  etiqueta: string;
  valor: string;
  meta: string;
  porcentaje: number;
  color: string;
}

type Seccion = 'ventas' | 'pedidos' | 'inventario' | 'produccion' | 'satisfaccion' | 'mercadeo';

interface Alerta {
  texto: string;
  nivel: 'error' | 'aviso';
}

@Component({
  selector: 'app-dashboard',
  imports: [FormsModule, DecimalPipe, TarjetaGraficaComponent],
  templateUrl: './dashboard.html',
})
export class DashboardComponent implements OnInit {
  private api = inject(ApiService);
  datos: any = null;
  g: Record<string, Grafica> = {};
  metas: Meta[] = [];
  alertas: Alerta[] = [];
  variacion: { texto: string; positiva: boolean } | null = null;
  estrellas = '';
  seccion: Seccion = 'ventas';
  readonly secciones: { clave: Seccion; titulo: string }[] = [
    { clave: 'ventas', titulo: 'Ventas' },
    { clave: 'pedidos', titulo: 'Pedidos' },
    { clave: 'inventario', titulo: 'Inventario' },
    { clave: 'produccion', titulo: 'Producción' },
    { clave: 'satisfaccion', titulo: 'Satisfacción' },
    { clave: 'mercadeo', titulo: 'Mercadeo' },
  ];
  error = '';
  mensaje = '';

  ngOnInit() {
    this.cargar();
  }

  cargar() {
    this.api.get<any>('/dashboard').subscribe({
      next: (d) => this.armar(d),
      error: (e) => (this.error = e.error?.error ?? 'No se pudo cargar el dashboard'),
    });
  }

  private armar(d: any) {
    this.g = {
      ventasMes: graficas.ventasPorMes(d),
      pedidosMes: graficas.pedidosPorMes(d),
      inventarioMaterias: graficas.inventarioMaterias(d),
      porFabricar: graficas.porFabricar(d),
      producto: graficas.ventasPorProducto(d),
      estado: graficas.pedidosPorEstado(d),
      pagos: graficas.metodosPago(d),
      inventario: graficas.inventario(d),
      produccion: graficas.produccionPorEtapa(d),
      carga: graficas.cargaEmpleados(d),
      ciudad: graficas.ventasPorCiudad(d),
      califProducto: graficas.calificacionPorProducto(d),
      califDistribucion: graficas.distribucionCalificaciones(d),
      tendencia: graficas.tendenciaMercadeo(d),
    };
    this.metas = this.armarMetas(d.mercadeo);
    this.alertas = this.armarAlertas(d);
    this.variacion = this.armarVariacion(d.variacion_ingresos_pct);
    this.estrellas = '★'.repeat(Math.round(Number(d.calificacion_promedio)));
    this.datos = d;
  }

  private armarVariacion(valor: number | null) {
    if (valor === null) {
      return null;
    }
    return { texto: `${valor >= 0 ? '▲' : '▼'} ${Math.abs(valor)}%`, positiva: valor >= 0 };
  }

  private armarMetas(m: any): Meta[] {
    const numero = (v: number) => new Intl.NumberFormat('es-MX').format(v);
    const dinero = (v: number) => graficas.dinero(v);
    const avance = (valor: number, meta: number) => Math.min(100, Math.round((Number(valor) / meta) * 100));
    const color = (valor: number, meta: number) => (Number(valor) >= meta ? COLOR.verde : COLOR.ambar);

    return [
      { etiqueta: 'Visitas (90 días)', valor: numero(m.visitas.valor), meta: `meta ${numero(m.visitas.meta)}`, porcentaje: avance(m.visitas.valor, m.visitas.meta), color: color(m.visitas.valor, m.visitas.meta) },
      { etiqueta: 'Conversión', valor: `${m.conversion.valor}%`, meta: `meta ${m.conversion.meta}%`, porcentaje: avance(m.conversion.valor, m.conversion.meta), color: color(m.conversion.valor, m.conversion.meta) },
      { etiqueta: 'Costo de adquisición', valor: dinero(m.cac.valor), meta: `máximo ${dinero(m.cac.meta)}`, porcentaje: avance(m.cac.valor, m.cac.meta), color: m.cac.valor > m.cac.meta ? COLOR.rojo : COLOR.verde },
      { etiqueta: 'Seguidores', valor: numero(m.seguidores.valor), meta: `meta ${numero(m.seguidores.meta)}`, porcentaje: avance(m.seguidores.valor, m.seguidores.meta), color: color(m.seguidores.valor, m.seguidores.meta) },
      { etiqueta: 'Pedidos', valor: numero(m.pedidos.valor), meta: `meta ${numero(m.pedidos.meta)}`, porcentaje: avance(m.pedidos.valor, m.pedidos.meta), color: color(m.pedidos.valor, m.pedidos.meta) },
      { etiqueta: 'Ingresos acumulados', valor: dinero(m.ingresos.valor), meta: `meta ${dinero(m.ingresos.meta)}`, porcentaje: avance(m.ingresos.valor, m.ingresos.meta), color: color(m.ingresos.valor, m.ingresos.meta) },
      { etiqueta: 'Clientes registrados', valor: numero(m.clientes.valor), meta: `meta ${numero(m.clientes.meta)}`, porcentaje: avance(m.clientes.valor, m.clientes.meta), color: color(m.clientes.valor, m.clientes.meta) },
    ];
  }

  private armarAlertas(d: any): Alerta[] {
    const alertas: Alerta[] = [];
    const agotados = d.inventario.filter((p: any) => p.stock === 0).map((p: any) => p.producto);
    const bajos = d.inventario.filter((p: any) => p.stock > 0 && p.stock < p.stock_minimo).map((p: any) => p.producto);
    if (agotados.length) {
      alertas.push({ nivel: 'error', texto: `Agotado: ${agotados.join(', ')}` });
    }
    if (bajos.length) {
      alertas.push({ nivel: 'aviso', texto: `Stock bajo: ${bajos.join(', ')}` });
    }
    d.materias_bajo_minimo.forEach((m: any) =>
      alertas.push({ nivel: 'aviso', texto: `Materia prima baja: ${m.nombre} (${m.existencia} de ${m.stock_minimo} ${m.unidad})` }),
    );
    d.por_fabricar.forEach((f: any) =>
      alertas.push({ nivel: 'aviso', texto: `Por fabricar: ${f.producto} (${f.por_fabricar} piezas)` }),
    );
    const sinPersonal = d.carga_empleados.ordenes_sin_personal;
    if (sinPersonal) {
      alertas.push({ nivel: 'aviso', texto: `${sinPersonal} ${sinPersonal === 1 ? 'orden de producción sin personal asignado' : 'órdenes de producción sin personal asignado'}` });
    }
    return alertas;
  }

}
