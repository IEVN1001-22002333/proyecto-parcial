import { Component, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';

@Component({
  selector: 'app-login',
  imports: [FormsModule, RouterLink],
  templateUrl: './login.html',
})
export class LoginComponent {
  private auth = inject(AuthService);
  private router = inject(Router);
  correo = '';
  password = '';
  error = '';
  cargando = false;

  entrar() {
    this.error = '';
    this.cargando = true;
    this.auth.login(this.correo, this.password).subscribe({
      next: (respuesta) => {
        this.auth.guardarSesion(respuesta);
        this.router.navigate([respuesta.usuario.rol === 'admin' ? '/admin/dashboard' : '/']);
      },
      error: (e) => {
        this.error = e.error?.error ?? 'No se pudo iniciar sesión';
        this.cargando = false;
      },
    });
  }
}
