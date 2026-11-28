import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { AuthService } from './auth.service';

export const rolGuard = (rol: string): CanActivateFn => () => {
  const usuario = inject(AuthService).usuario();
  if (usuario?.rol === rol) {
    return true;
  }
  return inject(Router).createUrlTree([usuario?.rol === 'admin' ? '/admin/dashboard' : '/']);
};
