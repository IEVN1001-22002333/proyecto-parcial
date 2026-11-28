import { Component, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { NavigationEnd, Router, RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { filter } from 'rxjs';
import { AuthService } from '../core/auth/auth.service';
import { MENU_ITEMS, MenuItem } from '../core/menu';

@Component({
  selector: 'app-layout',
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './layout.html',
})
export class LayoutComponent {
  private auth = inject(AuthService);
  private router = inject(Router);
  menuItems = MENU_ITEMS;
  usuario = this.auth.usuario();

  /** Menú agrupado por sección, respetando el orden de MENU_ITEMS. */
  readonly grupos = this.agrupar(MENU_ITEMS);

  /** Menú lateral abierto (solo aplica en pantallas pequeñas). */
  readonly menuAbierto = signal(false);

  /** Nombre de la sección actual, para la barra superior. */
  readonly seccion = signal(this.buscarSeccion(this.router.url));

  constructor() {
    this.router.events
      .pipe(filter((e): e is NavigationEnd => e instanceof NavigationEnd), takeUntilDestroyed())
      .subscribe(e => {
        this.seccion.set(this.buscarSeccion(e.urlAfterRedirects));
        this.menuAbierto.set(false);
      });
  }

  inicial(): string {
    return (this.usuario?.nombre ?? 'A').trim().charAt(0).toUpperCase();
  }

  alternarMenu() {
    this.menuAbierto.update(v => !v);
  }

  salir() {
    this.auth.logout();
  }

  private buscarSeccion(url: string): string {
    return MENU_ITEMS.find(i => url.startsWith(i.path))?.label ?? '';
  }

  private agrupar(items: MenuItem[]): { nombre: string; items: MenuItem[] }[] {
    const grupos: { nombre: string; items: MenuItem[] }[] = [];
    for (const item of items) {
      let grupo = grupos.find(g => g.nombre === item.grupo);
      if (!grupo) {
        grupo = { nombre: item.grupo, items: [] };
        grupos.push(grupo);
      }
      grupo.items.push(item);
    }
    return grupos;
  }
}
