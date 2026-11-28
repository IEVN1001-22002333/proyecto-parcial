-- Ejecutar una sola vez en bases de datos ya existentes.
-- Amplía la precisión de las compras y del stock mínimo para unidades fraccionables.
ALTER TABLE compras
  MODIFY COLUMN cantidad DECIMAL(14,6) NOT NULL;

ALTER TABLE materias_primas
  MODIFY COLUMN stock_minimo DECIMAL(14,6) NOT NULL DEFAULT 0;
