import { Component, ElementRef, NgZone, OnDestroy, OnInit, effect, inject, signal, viewChild } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { CarritoService } from '../../core/carrito.service';
import { RevealDirective } from '../../shared/reveal.directive';

@Component({
  selector: 'app-tienda-layout',
  imports: [RouterOutlet, RouterLink, RouterLinkActive, RevealDirective],
  templateUrl: './tienda-layout.html',
})
export class TiendaLayoutComponent implements OnInit, OnDestroy {
  private auth = inject(AuthService);
  private carrito = inject(CarritoService);
  private zona = inject(NgZone);
  usuario = this.auth.usuario();

  readonly anio = new Date().getFullYear();
  readonly menuAbierto = signal(false);
  readonly conScroll = signal(false);
  readonly rebote = signal(false);
  private barra = viewChild<ElementRef<HTMLElement>>('barra');
  private temporizadorRebote?: ReturnType<typeof setTimeout>;

  private alScroll = () => {
    const y = window.scrollY;
    const maximo = document.documentElement.scrollHeight - window.innerHeight;
    const progreso = maximo > 0 ? Math.min(y / maximo, 1) : 0;
    const barra = this.barra()?.nativeElement;
    if (barra) {
      barra.style.transform = `scaleX(${progreso})`;
    }
    const scrolled = y > 12;
    if (scrolled !== this.conScroll()) {
      this.zona.run(() => this.conScroll.set(scrolled));
    }
  };

  constructor() {
    // Hace "rebotar" el contador del carrito cada vez que cambia la cantidad de piezas
    let primera = true;
    effect(() => {
      this.carrito.cantidad();
      if (primera) {
        primera = false;
        return;
      }
      this.rebote.set(false);
      clearTimeout(this.temporizadorRebote);
      setTimeout(() => this.rebote.set(true));
      this.temporizadorRebote = setTimeout(() => this.rebote.set(false), 650);
    });
  }

  ngOnInit() {
    this.zona.runOutsideAngular(() => window.addEventListener('scroll', this.alScroll, { passive: true }));
    this.alScroll();
  }

  ngOnDestroy() {
    window.removeEventListener('scroll', this.alScroll);
    clearTimeout(this.temporizadorRebote);
  }

  esAdmin(): boolean {
    return this.usuario?.rol === 'admin';
  }

  esCliente(): boolean {
    return this.usuario?.rol === 'cliente';
  }

  piezas(): number {
    return this.carrito.cantidad();
  }

  alternarMenu() {
    this.menuAbierto.update(v => !v);
  }

  cerrarMenu() {
    this.menuAbierto.set(false);
  }

  salir() {
    this.cerrarMenu();
    this.auth.logout('/');
    this.usuario = null;
  }
}
