export interface Columna {
  campo: string;
  etiqueta: string;
  tipo?: 'texto' | 'moneda' | 'cantidad' | 'fecha' | 'estado' | 'booleano' | 'rol';
}

export interface Campo {
  campo: string;
  etiqueta: string;
  type: 'text' | 'email' | 'number' | 'date' | 'password' | 'select' | 'checkbox' | 'textarea';
  obligatorio?: boolean;
  soloAlta?: boolean;
  bloqueadoSi?: string;
  avisoBloqueo?: string;
  origen?: string;
  opciones?: { valor: string; etiqueta: string }[];
}

export interface AbcConfig {
  titulo: string;
  subtitulo: string;
  nuevoTexto: string;
  endpoint: string;
  campoLista?: string;
  columnas: Columna[];
  campos: Campo[];
}

export const CLIENTES: AbcConfig = {
  titulo: 'Clientes',
  subtitulo: 'Alta, baja y cambios de clientes',
  nuevoTexto: '+ Nuevo cliente',
  endpoint: '/clientes',
  campoLista: 'clientes',
  columnas: [
    { campo: 'nombre', etiqueta: 'Nombre' },
    { campo: 'correo', etiqueta: 'Correo' },
    { campo: 'ciudad', etiqueta: 'Ciudad' },
    { campo: 'pedidos', etiqueta: 'Pedidos' },
  ],
  campos: [
    { campo: 'nombre', etiqueta: 'Nombre', type: 'text', obligatorio: true },
    { campo: 'correo', etiqueta: 'Correo', type: 'email' },
    { campo: 'ciudad', etiqueta: 'Ciudad', type: 'text', obligatorio: true },
  ],
};

export const MATERIAS: AbcConfig = {
  titulo: 'Inventario de materia prima',
  subtitulo: 'Usa una unidad base por material (L, ml, kg, g o pieza). Las compras y consumos admiten decimales y conservan el sobrante.',
  nuevoTexto: '+ Nueva materia',
  endpoint: '/materias-primas',
  columnas: [
    { campo: 'sku', etiqueta: 'SKU' },
    { campo: 'nombre', etiqueta: 'Nombre' },
    { campo: 'unidad', etiqueta: 'Unidad' },
    { campo: 'medida_estandar', etiqueta: 'Medida estándar' },
    { campo: 'existencia', etiqueta: 'Existencia', tipo: 'cantidad' },
    { campo: 'restos', etiqueta: 'Restos' },
    { campo: 'stock_minimo', etiqueta: 'Mínimo', tipo: 'cantidad' },
    { campo: 'proveedor', etiqueta: 'Proveedor' },
    { campo: 'estado', etiqueta: 'Estado', tipo: 'estado' },
  ],
  campos: [
    { campo: 'nombre', etiqueta: 'Nombre', type: 'text', obligatorio: true },
    { campo: 'unidad', etiqueta: 'Unidad base (L, ml, kg, g, pieza…)', type: 'text', obligatorio: true },
    { campo: 'largo_cm', etiqueta: 'Largo estándar (cm, opcional)', type: 'number', bloqueadoSi: 'en_receta', avisoBloqueo: 'Ya se usa en recetas de productos; no se puede modificar.' },
    { campo: 'ancho_cm', etiqueta: 'Ancho estándar (cm, vacío si se mide solo a lo largo)', type: 'number', bloqueadoSi: 'en_receta', avisoBloqueo: 'Ya se usa en recetas de productos; no se puede modificar.' },
    { campo: 'stock_minimo', etiqueta: 'Stock mínimo', type: 'number' },
    { campo: 'proveedor_id', etiqueta: 'Proveedor', type: 'select', origen: '/proveedores' },
    { campo: 'activo', etiqueta: 'Activo', type: 'checkbox' },
  ],
};

export const EMPLEADOS: AbcConfig = {
  titulo: 'Empleados',
  subtitulo: 'Personal de fábrica y administración',
  nuevoTexto: '+ Nuevo empleado',
  endpoint: '/empleados',
  columnas: [
    { campo: 'nombre', etiqueta: 'Nombre' },
    { campo: 'puesto', etiqueta: 'Puesto' },
    { campo: 'area', etiqueta: 'Área' },
    { campo: 'fecha_ingreso', etiqueta: 'Ingreso', tipo: 'fecha' },
    { campo: 'trabajando_en', etiqueta: 'Trabajando en' },
    { campo: 'estado', etiqueta: 'Estado', tipo: 'estado' },
  ],
  campos: [
    { campo: 'nombre', etiqueta: 'Nombre', type: 'text', obligatorio: true },
    { campo: 'puesto', etiqueta: 'Puesto', type: 'text', obligatorio: true },
    { campo: 'area', etiqueta: 'Área', type: 'text' },
    { campo: 'fecha_ingreso', etiqueta: 'Fecha de ingreso', type: 'date' },
    {
      campo: 'estado', etiqueta: 'Estado', type: 'select',
      opciones: [
        { valor: 'activo', etiqueta: 'Activo' },
        { valor: 'prueba', etiqueta: 'Prueba' },
        { valor: 'baja', etiqueta: 'Baja' },
      ],
    },
  ],
};

export const PROVEEDORES: AbcConfig = {
  titulo: 'Proveedores',
  subtitulo: 'Materiales, contactos y tiempos de entrega',
  nuevoTexto: '+ Nuevo proveedor',
  endpoint: '/proveedores',
  columnas: [
    { campo: 'nombre', etiqueta: 'Proveedor' },
    { campo: 'material_suministrado', etiqueta: 'Material' },
    { campo: 'correo', etiqueta: 'Contacto' },
    { campo: 'dias_entrega', etiqueta: 'Entrega (días)' },
    { campo: 'estado', etiqueta: 'Estado', tipo: 'estado' },
  ],
  campos: [
    { campo: 'nombre', etiqueta: 'Nombre', type: 'text', obligatorio: true },
    { campo: 'material_suministrado', etiqueta: 'Material suministrado', type: 'text' },
    { campo: 'correo', etiqueta: 'Correo de contacto', type: 'email' },
    { campo: 'dias_entrega', etiqueta: 'Días de entrega', type: 'number' },
    {
      campo: 'estado', etiqueta: 'Estado', type: 'select',
      opciones: [
        { valor: 'activo', etiqueta: 'Activo' },
        { valor: 'revisar', etiqueta: 'Revisar' },
      ],
    },
  ],
};

export const USUARIOS: AbcConfig = {
  titulo: 'Usuarios',
  subtitulo: 'Gestión de usuarios clientes y administrativos',
  nuevoTexto: '+ Nuevo usuario',
  endpoint: '/usuarios',
  columnas: [
    { campo: 'nombre', etiqueta: 'Nombre' },
    { campo: 'rol', etiqueta: 'Rol', tipo: 'rol' },
    { campo: 'correo', etiqueta: 'Correo' },
    { campo: 'creado_en', etiqueta: 'Fecha registro', tipo: 'fecha' },
  ],
  campos: [
    { campo: 'nombre', etiqueta: 'Nombre', type: 'text', obligatorio: true },
    { campo: 'correo', etiqueta: 'Correo', type: 'email', obligatorio: true },
    {
      campo: 'rol', etiqueta: 'Rol', type: 'select',
      opciones: [
        { valor: 'cliente', etiqueta: 'Cliente' },
        { valor: 'admin', etiqueta: 'Administrativo' },
      ],
    },
    { campo: 'ciudad', etiqueta: 'Ciudad (solo clientes)', type: 'text', soloAlta: true },
    { campo: 'password', etiqueta: 'Contraseña (solo al crear)', type: 'password', obligatorio: true },
    { campo: 'activo', etiqueta: 'Activo', type: 'checkbox' },
  ],
};
