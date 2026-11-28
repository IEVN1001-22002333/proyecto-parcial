import { Directive, ElementRef, OnDestroy, OnInit, inject, input } from '@angular/core';

/**
 * Revela el elemento con una animación cuando entra al viewport.
 * Uso: <div appReveal> · <div appReveal="left" [revealDelay]="120"> · <h1 appReveal="group">
 * Variantes: up (default), fade, left, right, scale, mask, group (solo activa animaciones de hijos).
 */
@Directive({
  selector: '[appReveal]',
  host: {
    '[attr.data-reveal]': 'variante() || "up"',
  },
})
export class RevealDirective implements OnInit, OnDestroy {
  private el = inject<ElementRef<HTMLElement>>(ElementRef);
  private observador?: IntersectionObserver;

  readonly variante = input<string>('up', { alias: 'appReveal' });
  readonly retraso = input<number>(0, { alias: 'revealDelay' });
  readonly umbral = input<number>(0.12, { alias: 'revealThreshold' });

  ngOnInit() {
    const elemento = this.el.nativeElement;
    elemento.style.setProperty('--reveal-delay', `${this.retraso()}ms`);

    if (typeof IntersectionObserver === 'undefined') {
      elemento.classList.add('is-visible');
      return;
    }

    this.observador = new IntersectionObserver(
      (entradas) => {
        for (const entrada of entradas) {
          if (entrada.isIntersecting) {
            elemento.classList.add('is-visible');
            this.observador?.disconnect();
          }
        }
      },
      { threshold: this.umbral(), rootMargin: '0px 0px -6% 0px' },
    );
    this.observador.observe(elemento);
  }

  ngOnDestroy() {
    this.observador?.disconnect();
  }
}
