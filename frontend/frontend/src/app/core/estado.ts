const VERDE = 'bg-emerald-100 text-emerald-800';
const AMBAR = 'bg-amber-100 text-amber-800';
const ROJO = 'bg-red-100 text-red-800';
const AZUL = 'bg-sky-100 text-sky-800';
const GRIS = 'bg-stone-200 text-stone-700';

const MAPA: Record<string, string> = {
  activo: VERDE,
  disponible: VERDE,
  entregado: VERDE,
  confirmado: VERDE,
  pagado: VERDE,
  terminado: VERDE,
  stock_bajo: AMBAR,
  bajo: AMBAR,
  revisar: AMBAR,
  prueba: AMBAR,
  pendiente: AMBAR,
  en_produccion: AMBAR,
  en_proceso: AMBAR,
  en_ruta: AZUL,
  enviado: AZUL,
  agotado: ROJO,
  baja: ROJO,
  rechazado: ROJO,
  por_iniciar: GRIS,
  inactivo: GRIS,
};

export function claseEstado(valor: string | null | undefined): string {
  return MAPA[String(valor ?? '')] ?? GRIS;
}

export function etiquetaEstado(valor: string | null | undefined): string {
  return String(valor ?? '—').replace(/_/g, ' ');
}
