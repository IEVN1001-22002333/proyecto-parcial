import { ApplicationConfig, LOCALE_ID, inject, isDevMode } from '@angular/core';
import { DOCUMENT, registerLocaleData } from '@angular/common';
import localeEsMx from '@angular/common/locales/es-MX';
import { provideRouter, Router, withInMemoryScrolling, withViewTransitions } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { routes } from './app.routes';
import { authInterceptor } from './core/auth/auth.interceptor';
import { sinConexionInterceptor } from './core/auth/sin-conexion.interceptor';
import { provideServiceWorker } from '@angular/service-worker';

registerLocaleData(localeEsMx);

export const appConfig: ApplicationConfig = {
  providers: [
    provideRouter(
      routes,
      // Cada página nueva empieza arriba (antes el scroll se quedaba donde estaba)
      withInMemoryScrolling({ scrollPositionRestoration: 'top' }),
      // Transiciones fluidas entre páginas de la tienda; el panel admin las omite
      withViewTransitions({
        onViewTransitionCreated: ({ transition }) => {
          const destino = inject(Router).getCurrentNavigation()?.finalUrl?.toString() ?? '';
          if (destino.startsWith('/admin')) {
            // En el panel admin el cambio de página es instantáneo (ver .sin-transicion en styles.css)
            const raiz = inject(DOCUMENT).documentElement;
            raiz.classList.add('sin-transicion');
            transition.finished.finally(() => raiz.classList.remove('sin-transicion'));
          }
        },
      }),
    ),
    provideHttpClient(withInterceptors([sinConexionInterceptor, authInterceptor])),
    { provide: LOCALE_ID, useValue: 'es-MX' },
    provideServiceWorker('ngsw-worker.js', {
      enabled: !isDevMode(),
      registrationStrategy: 'registerWhenStable:30000',
    }),
  ],
};
