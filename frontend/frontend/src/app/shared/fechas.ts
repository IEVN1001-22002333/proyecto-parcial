const SOLO_FECHA = /^(\d{4})-(\d{2})-(\d{2})/;

function dosDigitos(n: number): string {
  return String(n).padStart(2, '0');
}

export function hoyISO(): string {
  const d = new Date();
  return `${d.getFullYear()}-${dosDigitos(d.getMonth() + 1)}-${dosDigitos(d.getDate())}`;
}

export function mesActualISO(): string {
  return hoyISO().slice(0, 7);
}

export function aFechaISO(valor: unknown): string {
  if (!valor) {
    return '';
  }
  const texto = String(valor);
  const partes = SOLO_FECHA.exec(texto);
  if (partes) {
    return `${partes[1]}-${partes[2]}-${partes[3]}`;
  }
  const fecha = new Date(texto);
  if (isNaN(fecha.getTime())) {
    return '';
  }
  return `${fecha.getFullYear()}-${dosDigitos(fecha.getMonth() + 1)}-${dosDigitos(fecha.getDate())}`;
}

export function aFechaLocal(valor: unknown): Date | null {
  const iso = aFechaISO(valor);
  if (!iso) {
    return null;
  }
  const [anio, mes, dia] = iso.split('-').map(Number);
  return new Date(anio, mes - 1, dia);
}
