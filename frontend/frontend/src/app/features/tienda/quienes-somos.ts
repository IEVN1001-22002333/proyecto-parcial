import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { RevealDirective } from '../../shared/reveal.directive';

@Component({
  selector: 'app-tienda-quienes-somos',
  imports: [RouterLink, RevealDirective],
  templateUrl: './quienes-somos.html',
})
export class TiendaQuienesSomosComponent {
  readonly secciones = [
    {
      titulo: 'Quiénes somos',
      texto: 'Cap\'n checo\'s es una carpintería de León, Guanajuato, que fabrica muebles de estética vintage y los vende en línea directo de fábrica al público. Sin intermediarios y sin tiendas físicas: el mueble sale de nuestro taller y llega a tu casa por paquetería. Nació en 2026 como un proyecto de Entornos Virtuales y Negocios Digitales de la Universidad Tecnológica de León.',
    },
    {
      titulo: 'Lo que fabricamos',
      texto: 'Un catálogo corto y fácil de elegir: escritorio esquinero, cómoda de 5 cajones, base de cama matrimonial, estantería modular y mesa de comedor de 4 plazas. Trabajamos con madera y tableros de madera, con piezas modulares y medidas funcionales.',
    },
    {
      titulo: 'Cómo los hacemos',
      texto: 'Compramos la materia prima a proveedores nacionales: madera de pino, tableros, herrajes, barniz, pintura y empaque. Cada mueble pasa por el mismo proceso en el taller: corte, cantos y perforaciones, lijado y tratamiento protector, control de calidad y empaque para su entrega.',
    },
    {
      titulo: 'Nuestro compromiso',
      texto: 'Cada mueble incluye ficha técnica con medidas, materiales, peso, capacidad de carga y tiempo de armado, y 12 meses de garantía por defecto de fabricación, por encima del mínimo legal de 90 días. Enviamos por paquetería en 5 a 10 días hábiles según tu zona, con armado opcional con costo aparte. Aceptamos devoluciones hasta 15 días después de la entrega, en empaque sellado.',
    },
  ];
}
