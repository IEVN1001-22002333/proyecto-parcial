export interface MenuItem {
  label: string;
  path: string;
  /** Grupo del menú lateral */
  grupo: string;
  /** Trazos SVG (viewBox 24x24) del icono */
  icono: string[];
}

export const MENU_ITEMS: MenuItem[] = [
  {
    label: 'Dashboard', path: '/admin/dashboard', grupo: 'General',
    icono: ['M3 3h7v9H3z', 'M14 3h7v5h-7z', 'M14 12h7v9h-7z', 'M3 16h7v5H3z'],
  },
  {
    label: 'Pedidos', path: '/admin/pedidos', grupo: 'Operación',
    icono: ['M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1z', 'M16 6h2a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h2', 'M9 12h6', 'M9 16h6'],
  },
  {
    label: 'Entregas', path: '/admin/entregas', grupo: 'Operación',
    icono: ['M12 21s-7-6.2-7-11a7 7 0 0 1 14 0c0 4.8-7 11-7 11z', 'M12 12a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z'],
  },
  {
    label: 'Producción', path: '/admin/produccion', grupo: 'Operación',
    icono: ['M12 2l9 5-9 5-9-5z', 'M3 12l9 5 9-5', 'M3 17l9 5 9-5'],
  },
  {
    label: 'Catálogo', path: '/admin/catalogo', grupo: 'Productos',
    icono: ['M21 8l-9-5-9 5v8l9 5 9-5z', 'M3.3 7L12 12l8.7-5', 'M12 22V12'],
  },
  {
    label: 'Inventario de muebles', path: '/admin/inventario-muebles', grupo: 'Productos',
    icono: ['M3 4h18v4H3z', 'M5 8v11a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V8', 'M10 12h4'],
  },
  {
    label: 'Inventario de materia prima', path: '/admin/inventario-materia-prima', grupo: 'Productos',
    icono: ['M4 7l8-4 8 4-8 4z', 'M4 7v10l8 4 8-4V7', 'M12 11v10'],
  },
  {
    label: 'Proveedores', path: '/admin/proveedores', grupo: 'Productos',
    icono: ['M1 5h13v11H1z', 'M14 9h4l4 4v3h-8z', 'M5 18.5a1.5 1.5 0 1 0 3 0 1.5 1.5 0 0 0-3 0z', 'M16 18.5a1.5 1.5 0 1 0 3 0 1.5 1.5 0 0 0-3 0z'],
  },
  {
    label: 'Clientes', path: '/admin/clientes', grupo: 'Comercial',
    icono: ['M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2', 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z', 'M22 21v-2a4 4 0 0 0-3-3.87', 'M16 3.13a4 4 0 0 1 0 7.75'],
  },
  {
    label: 'Ventas y pagos', path: '/admin/ventas', grupo: 'Comercial',
    icono: ['M3 5h18v14H3z', 'M3 10h18', 'M7 15h3'],
  },
  {
    label: 'Empleados', path: '/admin/empleados', grupo: 'Administración',
    icono: ['M3 7h18v13H3z', 'M8 7V4h8v3', 'M3 13h18'],
  },
  {
    label: 'Usuarios', path: '/admin/usuarios', grupo: 'Administración',
    icono: ['M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z', 'M9 12l2 2 4-4'],
  },
];
