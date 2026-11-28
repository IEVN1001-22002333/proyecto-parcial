import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { throwError } from 'rxjs';
import { ConexionService } from '../conexion.service';

export const sinConexionInterceptor: HttpInterceptorFn = (req, next) => {
  const conexion = inject(ConexionService);

  if (req.method !== 'GET' && !conexion.enLinea()) {
    return throwError(
      () =>
        new HttpErrorResponse({
          status: 0,
          url: req.url,
          error: { error: 'Sin conexión: no se pueden guardar cambios hasta que vuelva internet' },
        })
    );
  }

  return next(req);
};
