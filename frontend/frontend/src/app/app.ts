import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { AvisosComponent } from './shared/avisos';
import { BannerConexionComponent } from './shared/banner-conexion';
import { environment } from '../environments/environment';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, AvisosComponent, BannerConexionComponent],
  templateUrl: './app.html',
})
export class App {
  constructor() {
    // Si una foto de /fotos/ no la encuentra el servidor del frontend (p. ej. se acaba de subir y el
    // servidor de desarrollo aún no la ve), se pide una sola vez a la API, que lee la misma carpeta.
    document.addEventListener(
      'error',
      evento => {
        const img = evento.target;
        if (!(img instanceof HTMLImageElement) || img.dataset['respaldo']) {
          return;
        }
        const coincidencia = img.src.match(/\/fotos\/([^/?#]+)$/);
        if (coincidencia && !img.src.includes('/api/fotos/')) {
          img.dataset['respaldo'] = '1';
          img.src = `${environment.apiUrl}/fotos/${coincidencia[1]}`;
        }
      },
      true,
    );
  }
}
