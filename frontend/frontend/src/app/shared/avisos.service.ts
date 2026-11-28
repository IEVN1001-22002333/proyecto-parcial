import { Injectable, signal } from '@angular/core';

export type TipoAviso = 'exito' | 'error' | 'info';

export interface Aviso {
  id: number;
  tipo: TipoAviso;
  texto: string;
}

export interface OpcionesConfirmacion {
  titulo?: string;
  textoConfirmar?: string;
  textoCancelar?: string;
  peligro?: boolean;
}

export interface Confirmacion extends Required<OpcionesConfirmacion> {
  mensaje: string;
  resolver: (valor: boolean) => void;
}

/** Notificaciones (toasts) y cuadro de confirmación para reemplazar alert() y confirm(). */
@Injectable({ providedIn: 'root' })
export class AvisosService {
  avisos = signal<Aviso[]>([]);
  confirmacion = signal<Confirmacion | null>(null);
  private contador = 0;

  exito(texto: string) {
    this.mostrar('exito', texto, 4000);
  }

  error(texto: string) {
    this.mostrar('error', texto, 6500);
  }

  info(texto: string) {
    this.mostrar('info', texto, 4000);
  }

  /** Toma el mensaje que devuelve el backend ({ error: '...' }) o usa uno por defecto. */
  errorDe(e: any, porDefecto = 'Ocurrió un error') {
    this.error(e?.error?.error ?? porDefecto);
  }

  cerrar(id: number) {
    this.avisos.update(lista => lista.filter(a => a.id !== id));
  }

  confirmar(mensaje: string, opciones: OpcionesConfirmacion = {}): Promise<boolean> {
    return new Promise(resolver => {
      this.confirmacion.set({
        mensaje,
        titulo: opciones.titulo ?? 'Confirmar acción',
        textoConfirmar: opciones.textoConfirmar ?? 'Confirmar',
        textoCancelar: opciones.textoCancelar ?? 'Cancelar',
        peligro: opciones.peligro ?? true,
        resolver,
      });
    });
  }

  responder(valor: boolean) {
    const actual = this.confirmacion();
    this.confirmacion.set(null);
    actual?.resolver(valor);
  }

  private mostrar(tipo: TipoAviso, texto: string, ms: number) {
    const id = ++this.contador;
    this.avisos.update(lista => [...lista, { id, tipo, texto }]);
    setTimeout(() => this.cerrar(id), ms);
  }
}
