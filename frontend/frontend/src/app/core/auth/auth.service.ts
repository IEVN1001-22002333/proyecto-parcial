import { Injectable, inject } from '@angular/core';
import { Router } from '@angular/router';
import { ApiService } from '../services/api.service';
import { CarritoService } from '../carrito.service';

export interface Usuario {
  id: number;
  nombre: string;
  correo: string;
  rol: string;
}

export interface RespuestaLogin {
  token: string;
  usuario: Usuario;
}

const CLAVE_SESION = 'cap_checos_sesion';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private api = inject(ApiService);
  private router = inject(Router);
  private carrito = inject(CarritoService);

  login(correo: string, password: string) {
    return this.api.post<RespuestaLogin>('/auth/login', { correo, password });
  }

  guardarSesion(respuesta: RespuestaLogin) {
    localStorage.setItem(CLAVE_SESION, JSON.stringify(respuesta));
  }

  token(): string | null {
    return this.sesion()?.token ?? null;
  }

  usuario(): Usuario | null {
    return this.sesion()?.usuario ?? null;
  }

  estaLogueado(): boolean {
    return !!this.token();
  }

  logout(destino = '/login') {
    localStorage.removeItem(CLAVE_SESION);
    this.carrito.vaciar();
    this.router.navigate([destino]);
  }

  private sesion(): RespuestaLogin | null {
    const dato = localStorage.getItem(CLAVE_SESION);
    return dato ? JSON.parse(dato) : null;
  }
}
