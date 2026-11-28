# Rediseño de la tienda (animaciones + UX)

Solo se tocó la parte pública (`features/tienda`). Panel admin, rutas, guards, interceptor,
`ApiService`, `environment.ts` y los endpoints quedan exactamente igual.

## Nuevos
- `src/app/shared/reveal.directive.ts`  → `appReveal` (aparece al hacer scroll)
- `src/app/shared/count-up.directive.ts` → `appCountUp` (números animados)
- `src/app/shared/parallax.directive.ts` → `appParallax`

## Modificados
- `src/styles.css` (colores `cc-*` intactos; capa de animación; fuente Inter solo bajo `.tienda`)
- `app.config.ts` (transiciones entre páginas; scroll arriba al navegar; admin sin transición)
- `core/carrito.service.ts` (+ signal `cantidad`; métodos y clave de localStorage sin cambios)
- `features/tienda/*` (los 8 componentes, mismas llamadas: GET /tienda/productos, GET /tienda/productos/:id,
  POST /tienda/pedidos, GET /tienda/pedidos, GET /tienda/pedidos/:id)
- `package.json` / `package-lock.json` (+ `@fontsource-variable/inter`, fuente local; ejecuta `npm install`)

## Para correrlo
    npm install
    ng serve
