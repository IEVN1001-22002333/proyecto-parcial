import { Component, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterLink } from '@angular/router';
import { ApiService } from '../../core/services/api.service';

@Component({
  selector: 'app-registro',
  imports: [FormsModule, RouterLink],
  templateUrl: './registro.html',
})
export class RegistroComponent {
  private api = inject(ApiService);
  private router = inject(Router);
  nombre = '';
  correo = '';
  ciudad = '';
  password = '';
  confirmar = '';
  error = '';

  registrar() {
    this.error = '';
    if (this.password !== this.confirmar) {
      this.error = 'Las contraseñas no coinciden';
      return;
    }
    this.api.post('/auth/registro', {
      nombre: this.nombre,
      correo: this.correo,
      ciudad: this.ciudad,
      password: this.password,
    }).subscribe({
      next: () => this.router.navigate(['/login']),
      error: (e) => (this.error = e.error?.error ?? 'No se pudo crear la cuenta'),
    });
  }
}
