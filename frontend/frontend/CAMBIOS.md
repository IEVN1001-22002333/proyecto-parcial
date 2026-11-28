# Rediseño del frontend

Ninguna lógica, ruta, guard, interceptor ni endpoint fue modificado.

## Tienda (con animaciones)
- Nuevos: `src/app/shared/` (`reveal`, `count-up`, `parallax` directives)
- Modificados: `features/tienda/*`, `core/carrito.service.ts` (+ signal `cantidad`), `app.config.ts`
  (transiciones entre páginas; scroll arriba al navegar; admin sin transición)

## Admin (sobrio, sin animaciones)
- Modificados: `layout/*`, `core/menu.ts` (grupos e iconos), plantillas `.html` de
  dashboard, abc, clientes, catálogo, pedidos, inventario, producción, ventas, proveedores y entregas.
- Los `.ts` de lógica de esas páginas quedan idénticos al original.

## Compartido
- `src/styles.css`: colores `cc-*` intactos + estilos de tienda (`.tienda`) y admin (`.adm-*`).
- Fuente Inter local: `@fontsource-variable/inter` (en `package.json`).

## Para correrlo
    npm install
    ng serve
