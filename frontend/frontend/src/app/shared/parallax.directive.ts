import { Directive, ElementRef, NgZone, OnDestroy, OnInit, inject, input } from '@angular/core';

/**
 * Desplaza suavemente el elemento al hacer scroll (efecto parallax).
 * Aplícalo a un contenedor interno (p. ej. la <img>), no a uno que ya use transform.
 * Uso: <img appParallax="0.1" ... />
 */
@Directive({ selector: '[appParallax]' })
export class ParallaxDirective implements OnInit, OnDestroy {
  private el = inject<ElementRef<HTMLElement>>(ElementRef);
  private zona = inject(NgZone);
  private pendiente = false;
  private alScroll = () => {
    if (this.pendiente) return;
    this.pendiente = true;
    requestAnimationFrame(() => {
      this.pendiente = false;
      this.actualizar();
    });
  };

  readonly velocidad = input<number | string>(0.12, { alias: 'appParallax' });

  ngOnInit() {
    if (typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return;
    }
    this.zona.runOutsideAngular(() => {
      window.addEventListener('scroll', this.alScroll, { passive: true });
      window.addEventListener('resize', this.alScroll, { passive: true });
    });
    this.actualizar();
  }

  private actualizar() {
    const elemento = this.el.nativeElement;
    const caja = elemento.parentElement?.getBoundingClientRect() ?? elemento.getBoundingClientRect();
    const alto = window.innerHeight;
    if (caja.bottom < -100 || caja.top > alto + 100) return;
    const v = Number(this.velocidad()) || 0.12;
    const desplazamiento = (caja.top + caja.height / 2 - alto / 2) * -v;
    elemento.style.transform = `translate3d(0, ${desplazamiento.toFixed(1)}px, 0)`;
  }

  ngOnDestroy() {
    window.removeEventListener('scroll', this.alScroll);
    window.removeEventListener('resize', this.alScroll);
  }
}
