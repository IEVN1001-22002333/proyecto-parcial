import { Component, Directive, effect, inject, input } from '@angular/core';
import { AbstractControl, NG_VALIDATORS, NgForm, NgModel, ValidationErrors, Validator } from '@angular/forms';

/**
 * Envuelve un control de formulario con su etiqueta visible y su mensaje de validación.
 * Uso: <app-campo etiqueta="Correo" [ctl]="c"><input ngModel #c="ngModel" ... /></app-campo>
 */
@Component({
  selector: 'app-campo',
  template: `
    <div class="min-w-0">
      <label class="flex flex-col gap-1.5 text-sm">
        <span class="font-medium text-gray-700">{{ etiqueta() }}@if (obligatorio()) {<span class="text-red-600"> *</span>}</span>
        <ng-content />
      </label>
      @if (ayuda() && !mensaje()) { <p class="mt-1 text-xs text-gray-500">{{ ayuda() }}</p> }
      @if (mensaje(); as m) { <p role="alert" class="mt-1 text-xs font-medium text-red-600">{{ m }}</p> }
    </div>
  `,
})
export class CampoComponent {
  private formulario = inject(NgForm, { optional: true });
  etiqueta = input.required<string>();
  ctl = input<NgModel | null>(null);
  ayuda = input('');
  obligatorio = input(false);
  patronMensaje = input('');

  mensaje(): string {
    const c = this.ctl();
    if (!c || !c.invalid) {
      return '';
    }
    if (!(c.touched || c.dirty || this.formulario?.submitted)) {
      return '';
    }
    const e = c.errors ?? {};
    if (e['required']) return 'Este campo es obligatorio';
    if (e['email']) return 'Escribe un correo válido, por ejemplo nombre@dominio.com';
    if (e['minlength']) return `Debe tener al menos ${e['minlength'].requiredLength} caracteres`;
    if (e['maxlength']) return `Máximo ${e['maxlength'].requiredLength} caracteres`;
    if (e['min']) return `El valor mínimo es ${e['min'].min}`;
    if (e['max']) return `El valor máximo es ${e['max'].max}`;
    if (e['pattern']) return this.patronMensaje() || 'El formato no es válido';
    if (e['coincide']) return 'Las contraseñas no coinciden';
    return 'El valor no es válido';
  }
}

/** Valida que el valor del campo sea igual al indicado (confirmar contraseña). */
@Directive({
  selector: '[appCoincide]',
  providers: [{ provide: NG_VALIDATORS, useExisting: CoincideDirective, multi: true }],
})
export class CoincideDirective implements Validator {
  appCoincide = input<string>('');
  private avisar: () => void = () => {};

  constructor() {
    effect(() => {
      this.appCoincide();
      this.avisar();
    });
  }

  validate(control: AbstractControl): ValidationErrors | null {
    return control.value === this.appCoincide() ? null : { coincide: true };
  }

  registerOnValidatorChange(fn: () => void) {
    this.avisar = fn;
  }
}
