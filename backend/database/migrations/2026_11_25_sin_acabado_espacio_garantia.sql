-- Ejecutar una sola vez en la base de datos existente.
-- Elimina las opciones de acabado y espacio de uso, agrega la garantía configurable
-- y conserva la precisión fraccionaria de materia prima.

USE dashboard_muebles;

ALTER TABLE productos
  DROP COLUMN espacio_uso,
  ADD COLUMN garantia_meses INT NOT NULL DEFAULT 12 AFTER tiempo_armado_min;

ALTER TABLE pedido_detalles
  DROP COLUMN acabado;

ALTER TABLE compras
  MODIFY COLUMN cantidad DECIMAL(14,6) NOT NULL;

ALTER TABLE materias_primas
  MODIFY COLUMN stock_minimo DECIMAL(14,6) NOT NULL DEFAULT 0;
