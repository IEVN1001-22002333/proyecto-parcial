import { Component, OnInit, inject } from '@angular/core';
import { ApiService } from '../../core/services/api.service';
import { AbcComponent } from '../abc/abc';

@Component({
  selector: 'app-clientes',
  imports: [AbcComponent],
  templateUrl: './clientes.html',
})
export class ClientesComponent implements OnInit {
  private api = inject(ApiService);
  resumen: any = null;

  ngOnInit() {
    this.cargarResumen();
  }

  cargarResumen() {
    this.api.get<any>('/clientes').subscribe(r => (this.resumen = r.resumen));
  }

  porcentajeRecurrentes(): number {
    return this.resumen?.clientes ? (this.resumen.con_mas_de_un_pedido / this.resumen.clientes) * 100 : 0;
  }
}
