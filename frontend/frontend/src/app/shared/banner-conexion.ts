import { Component, inject } from '@angular/core';
import { ConexionService } from '../core/conexion.service';

@Component({
  selector: 'app-banner-conexion',
  template: `
    @if (!conexion.enLinea()) {
      <div
        role="status"
        class="fixed inset-x-0 bottom-0 z-[60] bg-slate-800 px-4 py-2 text-center text-sm font-medium text-white"
      >
        Sin conexión: puedes consultar lo ya cargado, pero no guardar cambios
      </div>
    }
  `,
})
export class BannerConexionComponent {
  conexion = inject(ConexionService);
}
