export const TAMANO_PAGINA = 10;

export class Paginacion {
  pagina = 1;

  constructor(readonly tamano = TAMANO_PAGINA) {}

  totalPaginas(total: number): number {
    return Math.max(1, Math.ceil(total / this.tamano));
  }

  actual(total: number): number {
    return Math.min(this.pagina, this.totalPaginas(total));
  }

  recortar<T>(lista: T[]): T[] {
    const inicio = (this.actual(lista.length) - 1) * this.tamano;
    return lista.slice(inicio, inicio + this.tamano);
  }

  anterior(total: number) {
    this.pagina = Math.max(1, this.actual(total) - 1);
  }

  siguiente(total: number) {
    this.pagina = Math.min(this.totalPaginas(total), this.actual(total) + 1);
  }

  reiniciar() {
    this.pagina = 1;
  }
}
