import { Directive, ElementRef, OnDestroy, effect, inject, input } from '@angular/core';

/**
 * Anima un número desde su valor anterior hasta el nuevo (formato es-MX).
 * Uso: <span [appCountUp]="total()" countDecimals="2"></span>
 */
@Directive({ selector: '[appCountUp]' })
export class CountUpDirective implements OnDestroy {
  private el = inject<ElementRef<HTMLElement>>(ElementRef);
  private actual = 0;
  private raf = 0;

  readonly valor = input.required<number>({ alias: 'appCountUp' });
  readonly decimales = input<number | string>(0, { alias: 'countDecimals' });
  readonly duracion = input<number>(800, { alias: 'countDuration' });

  constructor() {
    effect(() => {
      const destino = Number(this.valor()) || 0;
      const decimales = Number(this.decimales()) || 0;
      this.animar(destino, decimales, this.duracion());
    });
  }

  private formato(numero: number, decimales: number): string {
    return new Intl.NumberFormat('es-MX', {
      minimumFractionDigits: decimales,
      maximumFractionDigits: decimales,
    }).format(numero);
  }

  private animar(destino: number, decimales: number, duracion: number) {
    cancelAnimationFrame(this.raf);
    const inicio = this.actual;
    const reducido =
      typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches;

    if (reducido || inicio === destino) {
      this.actual = destino;
      this.el.nativeElement.textContent = this.formato(destino, decimales);
      return;
    }

    const t0 = performance.now();
    const paso = (ahora: number) => {
      const progreso = Math.min((ahora - t0) / duracion, 1);
      const suave = 1 - Math.pow(1 - progreso, 4);
      this.actual = inicio + (destino - inicio) * suave;
      this.el.nativeElement.textContent = this.formato(this.actual, decimales);
      if (progreso < 1) {
        this.raf = requestAnimationFrame(paso);
      } else {
        this.actual = destino;
      }
    };
    this.raf = requestAnimationFrame(paso);
  }

  ngOnDestroy() {
    cancelAnimationFrame(this.raf);
  }
}
