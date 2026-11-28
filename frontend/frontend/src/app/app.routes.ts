import { Routes } from '@angular/router';
import { authGuard } from './core/auth/auth.guard';
import { rolGuard } from './core/auth/rol.guard';
import { CLIENTES, EMPLEADOS, PROVEEDORES, USUARIOS, MATERIAS } from './features/abc/configs';

export const routes: Routes = [
  {
    path: 'login',
    loadComponent: () => import('./features/login/login').then(m => m.LoginComponent),
  },
  {
    path: 'registro',
    loadComponent: () => import('./features/registro/registro').then(m => m.RegistroComponent),
  },
  {
    path: '',
    loadComponent: () => import('./features/tienda/tienda-layout').then(m => m.TiendaLayoutComponent),
    children: [
      {
        path: '',
        loadComponent: () => import('./features/tienda/inicio').then(m => m.TiendaInicioComponent),
      },
      {
        path: 'quienes-somos',
        loadComponent: () => import('./features/tienda/quienes-somos').then(m => m.TiendaQuienesSomosComponent),
      },
      {
        path: 'catalogo',
        loadComponent: () => import('./features/tienda/catalogo').then(m => m.TiendaCatalogoComponent),
      },
      {
        path: 'producto/:id',
        loadComponent: () => import('./features/tienda/producto-detalle').then(m => m.TiendaProductoDetalleComponent),
      },
      {
        path: 'carrito',
        canActivate: [authGuard],
        loadComponent: () => import('./features/tienda/carrito').then(m => m.TiendaCarritoComponent),
      },
      {
        path: 'historial',
        canActivate: [authGuard],
        loadComponent: () => import('./features/tienda/historial').then(m => m.TiendaHistorialComponent),
      },
      {
        path: 'pedidos/:id',
        canActivate: [authGuard],
        loadComponent: () => import('./features/tienda/pedido-detalle').then(m => m.TiendaPedidoDetalleComponent),
      },
    ],
  },
  {
    path: 'admin',
    canActivate: [authGuard, rolGuard('admin')],
    loadComponent: () => import('./layout/layout').then(m => m.LayoutComponent),
    children: [
      { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
      {
        path: 'dashboard',
        loadComponent: () => import('./features/dashboard/dashboard').then(m => m.DashboardComponent),
      },
      {
        path: 'clientes',
        loadComponent: () => import('./features/clientes/clientes').then(m => m.ClientesComponent),
        data: { config: CLIENTES },
      },
      {
        path: 'catalogo',
        loadComponent: () => import('./features/catalogo/catalogo').then(m => m.CatalogoComponent),
      },
      {
        path: 'pedidos',
        loadComponent: () => import('./features/pedidos/pedidos').then(m => m.PedidosComponent),
      },
      { path: 'inventario', redirectTo: 'inventario-muebles', pathMatch: 'full' },
      {
        path: 'inventario-muebles',
        loadComponent: () => import('./features/inventario-muebles/inventario-muebles').then(m => m.InventarioMueblesComponent),
      },
      {
        path: 'inventario-materia-prima',
        loadComponent: () => import('./features/inventario-materia-prima/inventario-materia-prima').then(m => m.InventarioMateriaPrimaComponent),
        data: { config: MATERIAS },
      },
      {
        path: 'produccion',
        loadComponent: () => import('./features/produccion/produccion').then(m => m.ProduccionComponent),
      },
      {
        path: 'empleados',
        loadComponent: () => import('./features/abc/abc').then(m => m.AbcComponent),
        data: { config: EMPLEADOS },
      },
      {
        path: 'ventas',
        loadComponent: () => import('./features/ventas/ventas').then(m => m.VentasComponent),
      },
      {
        path: 'proveedores',
        loadComponent: () => import('./features/proveedores/proveedores').then(m => m.ProveedoresComponent),
        data: { config: PROVEEDORES },
      },
      {
        path: 'entregas',
        loadComponent: () => import('./features/entregas/entregas').then(m => m.EntregasComponent),
      },
      {
        path: 'usuarios',
        loadComponent: () => import('./features/abc/abc').then(m => m.AbcComponent),
        data: { config: USUARIOS },
      },
    ],
  },
  { path: '**', redirectTo: '' },
];
