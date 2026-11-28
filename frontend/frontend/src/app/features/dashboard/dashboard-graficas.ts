import { Grafica } from '../../shared/grafica/grafica.types';

const MESES = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];

export const COLOR = {
  ambar: '#e9a53f',
  ambarOscuro: '#d4902a',
  vino: '#7a2418',
  grafito: '#2e3140',
  verde: '#3f8f68',
  rojo: '#b42318',
  azul: '#4f8fbf',
  terracota: '#c2674f',
  arena: '#c9a36b',
  gris: '#cbd5e1',
  rejilla: '#ece8e1',
};

const COLOR_ESTADO: Record<string, string> = {
  pendiente: COLOR.ambar,
  en_produccion: COLOR.terracota,
  pagado: COLOR.azul,
  enviado: COLOR.grafito,
  entregado: COLOR.verde,
};

const mxn = new Intl.NumberFormat('es-MX', { style: 'currency', currency: 'MXN', maximumFractionDigits: 0 });
const entero = new Intl.NumberFormat('es-MX');

export function dinero(valor: number): string {
  return mxn.format(valor);
}

function abreviar(valor: number | string): string {
  const n = Number(valor);
  if (n >= 1_000_000) {
    return `${+(n / 1_000_000).toFixed(1)}M`;
  }
  if (n >= 1000) {
    return `${+(n / 1000).toFixed(1)}k`;
  }
  return String(n);
}

function etiqueta(texto: string): string {
  const limpio = texto.replace(/_/g, ' ');
  return limpio.charAt(0).toUpperCase() + limpio.slice(1);
}

function etiquetaMes(mes: string): string {
  return MESES[Number(mes.split('-')[1]) - 1] ?? mes;
}

function etiquetaDia(fecha: string): string {
  const [, mes, dia] = fecha.split('-');
  return `${dia}/${mes}`;
}

const sumar = (valores: number[]) => valores.reduce((suma, v) => suma + Number(v), 0);

// Mantiene las gráficas compactas: muestra los primeros 8 registros y agrupa el resto.
function topConOtros<T extends Record<string, any>>(filas: T[], campo: string, etiquetaOtros = 'Otros'): T[] {
  if (filas.length <= 8) return filas;
  const visibles = filas.slice(0, 8);
  const restantes = filas.slice(8);
  const agregado: Record<string, any> = { ...restantes[0], producto: etiquetaOtros, nombre: etiquetaOtros,
    empleado: etiquetaOtros, ciudad: etiquetaOtros, materia: etiquetaOtros };
  for (const clave of Object.keys(restantes[0])) {
    if (restantes.every(fila => typeof fila[clave] === 'number')) {
      agregado[clave] = restantes.reduce((suma, fila) => suma + Number(fila[clave] ?? 0), 0);
    }
  }
  agregado[campo] = restantes.reduce((suma, fila) => suma + Number(fila[campo] ?? 0), 0);
  return [...visibles, agregado as T];
}

const ejes = {
  y: { beginAtZero: true, grid: { color: COLOR.rejilla }, ticks: { precision: 0 } },
  x: { grid: { display: false } },
};

const leyendaAbajo = { position: 'bottom', labels: { usePointStyle: true, boxWidth: 8, padding: 14 } };

function opcionesDona(etiquetaTooltip: (contexto: any) => string) {
  return {
    cutout: '62%',
    plugins: {
      legend: leyendaAbajo,
      tooltip: { callbacks: { label: etiquetaTooltip } },
    },
  };
}

export function ventasPorMes(d: any): Grafica {
  const meses = d.ventas_por_mes;
  return {
    tipo: 'bar',
    vacia: meses.every((m: any) => m.ventas === 0),
    datos: {
      labels: meses.map((m: any) => etiquetaMes(m.mes)),
      datasets: [
        {
          label: 'Ingresos',
          data: meses.map((m: any) => m.ventas),
          backgroundColor: COLOR.ambar,
          hoverBackgroundColor: COLOR.ambarOscuro,
          borderRadius: 6,
        },
      ],
    },
    opciones: {
      plugins: {
        legend: { display: false },
        tooltip: { callbacks: { label: (c: any) => ` Ingresos: ${dinero(c.parsed.y)}` } },
      },
      scales: {
        x: ejes.x,
        y: { beginAtZero: true, grid: { color: COLOR.rejilla }, ticks: { callback: (v: any) => abreviar(v) } },
      },
    },
  };
}

export function pedidosPorMes(d: any): Grafica {
  const meses = d.ventas_por_mes;
  return {
    tipo: 'line',
    vacia: meses.every((m: any) => m.pedidos === 0),
    datos: {
      labels: meses.map((m: any) => etiquetaMes(m.mes)),
      datasets: [
        {
          label: 'Pedidos',
          data: meses.map((m: any) => m.pedidos),
          borderColor: COLOR.vino,
          backgroundColor: COLOR.vino,
          tension: 0.35,
          pointRadius: 4,
          pointHoverRadius: 7,
        },
      ],
    },
    opciones: { plugins: { legend: { display: false } }, scales: ejes },
  };
}
export function ventasPorProducto(d: any): Grafica {
  const filas = topConOtros(d.ventas_por_producto, 'ingresos');
  const paleta = [COLOR.vino, COLOR.ambar, COLOR.grafito, COLOR.arena, COLOR.terracota, COLOR.azul];

  return {
    tipo: 'doughnut',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.producto),
      datasets: [{
        data: filas.map((f: any) => f.ingresos),
        backgroundColor: paleta,
        borderWidth: 2,
        borderColor: '#fff',
        hoverOffset: 8
      }],
    },
    opciones: opcionesDona(
      (c: any) => ` ${dinero(c.parsed)} · ${filas[c.dataIndex]['unidades']} piezas`
    ),
  };
}

export function pedidosPorEstado(d: any): Grafica {
  const filas = d.pedidos_por_estado;
  return {
    tipo: 'bar',
    vacia: sumar(filas.map((f: any) => f.cantidad)) === 0,
    datos: {
      labels: filas.map((f: any) => etiqueta(f.estado)),
      datasets: [{ label: 'Pedidos', data: filas.map((f: any) => f.cantidad), backgroundColor: filas.map((f: any) => COLOR_ESTADO[f.estado]), borderRadius: 6 }],
    },
    opciones: { plugins: { legend: { display: false } }, scales: ejes },
  };
}


export function metodosPago(d: any): Grafica {
  const filas = d.metodos_pago;
  return {
    tipo: 'doughnut',
    vacia: sumar(filas.map((f: any) => f.monto)) === 0,
    datos: {
      labels: filas.map((f: any) => etiqueta(f.metodo)),
      datasets: [{ data: filas.map((f: any) => f.monto), backgroundColor: [COLOR.vino, COLOR.ambar, COLOR.grafito], borderWidth: 2, borderColor: '#fff', hoverOffset: 8 }],
    },
    opciones: opcionesDona((c: any) => ` ${dinero(c.parsed)}`),
  };
}

export function inventario(d: any): Grafica {
  const filas = topConOtros(d.inventario, 'stock');
  const color = (f: any) => (f.stock === 0 ? COLOR.rojo : f.stock < f.stock_minimo ? COLOR.ambar : COLOR.verde);
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.producto),
      datasets: [
        { label: 'Stock', data: filas.map((f: any) => f.stock), backgroundColor: filas.map(color), borderRadius: 6 },
        { label: 'Mínimo requerido', data: filas.map((f: any) => f.stock_minimo), backgroundColor: COLOR.gris, borderRadius: 6 },
      ],
    },
    opciones: { interaction: { mode: 'index', intersect: false }, plugins: { legend: { display: false } }, scales: ejes },
  };
}

export function produccionPorEtapa(d: any): Grafica {
  const filas = d.produccion_por_etapa;
  const nombres = ['Por iniciar', 'En proceso', 'Terminado'];
  return {
    tipo: 'doughnut',
    vacia: sumar(filas.map((f: any) => f.ordenes)) === 0,
    datos: {
      labels: nombres,
      datasets: [{ data: filas.map((f: any) => f.ordenes), backgroundColor: ['#94a3b8', COLOR.ambar, COLOR.verde], borderWidth: 2, borderColor: '#fff', hoverOffset: 8 }],
    },
    opciones: opcionesDona((c: any) => ` ${c.parsed} órdenes · ${filas[c.dataIndex].piezas} piezas`),
  };
}

export function cargaEmpleados(d: any): Grafica {
  const filas = d.carga_empleados.empleados;
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.empleado),
      datasets: [{ label: 'Órdenes activas', data: filas.map((f: any) => f.ordenes), backgroundColor: COLOR.vino, hoverBackgroundColor: COLOR.ambar, borderRadius: 6 }],
    },
    opciones: {
      indexAxis: 'y',
      plugins: { legend: { display: false } },
      scales: { x: { beginAtZero: true, grid: { color: COLOR.rejilla }, ticks: { precision: 0 } }, y: { grid: { display: false } } },
    },
  };
}

export function ventasPorCiudad(d: any): Grafica {
  const filas = d.ventas_por_ciudad;
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.ciudad),
      datasets: [{ label: 'Ingresos', data: filas.map((f: any) => f.ingresos), backgroundColor: COLOR.grafito, hoverBackgroundColor: COLOR.ambar, borderRadius: 6 }],
    },
    opciones: {
      indexAxis: 'y',
      plugins: {
        legend: { display: false },
        tooltip: { callbacks: { label: (c: any) => ` ${dinero(c.parsed.x)} · ${filas[c.dataIndex].pedidos} pedidos` } },
      },
      scales: { x: { beginAtZero: true, grid: { color: COLOR.rejilla }, ticks: { callback: (v: any) => abreviar(v) } }, y: { grid: { display: false } } },
    },
  };
}

export function calificacionPorProducto(d: any): Grafica {
  const filas = d.calificacion_por_producto.slice(0, 8);
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.producto),
      datasets: [{ label: 'Calificación', data: filas.map((f: any) => f.promedio), backgroundColor: COLOR.ambar, hoverBackgroundColor: COLOR.ambarOscuro, borderRadius: 6 }],
    },
    opciones: {
      indexAxis: 'y',
      plugins: {
        legend: { display: false },
        tooltip: { callbacks: { label: (c: any) => ` ${c.parsed.x} de 5 · ${filas[c.dataIndex].resenas} reseñas` } },
      },
      scales: { x: { min: 0, max: 5, grid: { color: COLOR.rejilla }, ticks: { stepSize: 1 } }, y: { grid: { display: false } } },
    },
  };
}

export function distribucionCalificaciones(d: any): Grafica {
  const filas = d.calificaciones;
  return {
    tipo: 'bar',
    vacia: sumar(filas.map((f: any) => f.cantidad)) === 0,
    datos: {
      labels: filas.map((f: any) => `${f.calificacion} ★`),
      datasets: [{ label: 'Pedidos', data: filas.map((f: any) => f.cantidad), backgroundColor: [COLOR.rojo, COLOR.terracota, COLOR.ambar, '#8fb36b', COLOR.verde], borderRadius: 6 }],
    },
    opciones: { plugins: { legend: { display: false } }, scales: ejes },
  };
}

export function tendenciaMercadeo(d: any): Grafica {
  const filas = d.tendencia_mercadeo;
  return {
    tipo: 'line',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => etiquetaDia(f.fecha)),
      datasets: [
        {
          label: 'Visitas',
          data: filas.map((f: any) => f.visitas),
          borderColor: COLOR.vino,
          backgroundColor: 'rgba(122, 36, 24, 0.12)',
          fill: true,
          tension: 0.35,
          pointRadius: 3,
          pointHoverRadius: 6,
          yAxisID: 'y',
        },
        {
          label: 'Seguidores',
          data: filas.map((f: any) => f.seguidores),
          borderColor: COLOR.ambar,
          backgroundColor: COLOR.ambar,
          tension: 0.35,
          pointRadius: 3,
          pointHoverRadius: 6,
          yAxisID: 'y1',
        },
      ],
    },
    opciones: {
      interaction: { mode: 'index', intersect: false },
      plugins: {
        legend: leyendaAbajo,
        tooltip: {
          callbacks: {
            afterBody: (items: any[]) => ` Gasto en publicidad: ${dinero(filas[items[0].dataIndex].gasto)}`,
            label: (c: any) => ` ${c.dataset.label}: ${entero.format(c.parsed.y)}`,
          },
        },
      },
      scales: {
        x: ejes.x,
        y: { beginAtZero: true, grid: { color: COLOR.rejilla }, ticks: { precision: 0 } },
        y1: { position: 'right', beginAtZero: true, grid: { drawOnChartArea: false }, ticks: { precision: 0 } },
      },
    },
  };
}

export function inventarioMaterias(d: any): Grafica {
  const filas = d.inventario_materias;
  const color = (f: any) => (f.existencia < f.stock_minimo ? COLOR.ambar : COLOR.verde);
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.nombre),
      datasets: [
        { label: 'Existencia', data: filas.map((f: any) => f.existencia), backgroundColor: filas.map(color), borderRadius: 6 },
        { label: 'Mínimo requerido', data: filas.map((f: any) => f.stock_minimo), backgroundColor: COLOR.gris, borderRadius: 6 },
      ],
    },
    opciones: {
      interaction: { mode: 'index', intersect: false },
      plugins: { legend: { display: false } },
      scales: { x: ejes.x, y: { beginAtZero: true, grid: { color: COLOR.rejilla } } },
    },
  };
}

export function porFabricar(d: any): Grafica {
  const filas = d.por_fabricar.length <= 8 ? d.por_fabricar : [
    ...d.por_fabricar.slice(0, 8),
    { producto: 'Otros', para_pedidos: sumar(d.por_fabricar.slice(8).map((f: any) => f.para_pedidos)), para_minimo: sumar(d.por_fabricar.slice(8).map((f: any) => f.para_minimo)) },
  ];
  return {
    tipo: 'bar',
    vacia: filas.length === 0,
    datos: {
      labels: filas.map((f: any) => f.producto),
      datasets: [
        { label: 'Para pedidos', data: filas.map((f: any) => f.para_pedidos), backgroundColor: COLOR.terracota, borderRadius: 6 },
        { label: 'Para stock mínimo', data: filas.map((f: any) => f.para_minimo), backgroundColor: COLOR.arena, borderRadius: 6 },
      ],
    },
    opciones: {
      interaction: { mode: 'index', intersect: false },
      plugins: { legend: leyendaAbajo },
      scales: { x: { ...ejes.x, stacked: true }, y: { ...ejes.y, stacked: true } },
    },
  };
}
