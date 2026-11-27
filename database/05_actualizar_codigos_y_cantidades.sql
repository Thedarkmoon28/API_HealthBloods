-- Posh Control: actualización para una base YA EXISTENTE en MySQL 8 / TiDB.
-- Selecciona tu base antes de ejecutar: USE nombre_real_de_tu_base;
-- Ejecutar ANTES de desplegar la nueva versión de la API.
-- No borra usuarios, registros, favoritos ni revisiones.
-- Agrega la columna/índice si faltan; volver a ejecutar conserva sus estructuras.
-- Los UPDATE siguientes asignan los 14 códigos POSH del PDF y activan esos productos.
SET NAMES utf8mb4;
SET @posh_col = (
 SELECT COUNT(*) FROM information_schema.columns
 WHERE table_schema=DATABASE() AND table_name='productos' AND column_name='codigo_barras'
);
SET @posh_sql = IF(@posh_col=0,
 'ALTER TABLE productos ADD COLUMN codigo_barras VARCHAR(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL',
 'SELECT 1');
PREPARE posh_stmt FROM @posh_sql;
EXECUTE posh_stmt;
DEALLOCATE PREPARE posh_stmt;
SET @posh_idx = (
 SELECT COUNT(*) FROM information_schema.statistics
 WHERE table_schema=DATABASE() AND table_name='productos' AND index_name='uq_productos_codigo_barras'
);
SET @posh_sql = IF(@posh_idx=0,
 'ALTER TABLE productos ADD UNIQUE KEY uq_productos_codigo_barras(codigo_barras)',
 'SELECT 1');
PREPARE posh_stmt FROM @posh_sql;
EXECUTE posh_stmt;
DEALLOCATE PREPARE posh_stmt;
START TRANSACTION;
UPDATE productos SET articulos_por_caja=25,articulos_por_nivel=200,codigo_barras='POSH-7070',activo=TRUE WHERE item='7070';
UPDATE productos SET articulos_por_caja=20,articulos_por_nivel=160,codigo_barras='POSH-7859',activo=TRUE WHERE item='7859';
UPDATE productos SET articulos_por_caja=4,articulos_por_nivel=40,codigo_barras='POSH-512447',activo=TRUE WHERE item='512447';
UPDATE productos SET articulos_por_caja=4,articulos_por_nivel=20,codigo_barras='POSH-672832',activo=TRUE WHERE item='672832';
UPDATE productos SET articulos_por_caja=8,articulos_por_nivel=80,codigo_barras='POSH-845499',activo=TRUE WHERE item='845499';
UPDATE productos SET articulos_por_caja=8,articulos_por_nivel=64,codigo_barras='POSH-852583',activo=TRUE WHERE item='852583';
UPDATE productos SET articulos_por_caja=8,articulos_por_nivel=64,codigo_barras='POSH-1583892',activo=TRUE WHERE item='1583892';
UPDATE productos SET articulos_por_caja=30,articulos_por_nivel=240,codigo_barras='POSH-1644309',activo=TRUE WHERE item='1644309';
UPDATE productos SET articulos_por_caja=6,articulos_por_nivel=36,codigo_barras='POSH-1748643',activo=TRUE WHERE item='1748643';
UPDATE productos SET articulos_por_caja=6,articulos_por_nivel=36,codigo_barras='POSH-1763550',activo=TRUE WHERE item='1763550';
UPDATE productos SET articulos_por_caja=6,articulos_por_nivel=48,codigo_barras='POSH-1767386',activo=TRUE WHERE item='1767386';
UPDATE productos SET articulos_por_caja=9,articulos_por_nivel=72,codigo_barras='POSH-1838774',activo=TRUE WHERE item='1838774';
UPDATE productos SET articulos_por_caja=10,articulos_por_nivel=80,codigo_barras='POSH-2069264',activo=TRUE WHERE item='2069264';
UPDATE productos SET articulos_por_caja=8,articulos_por_nivel=32,codigo_barras='POSH-2091056',activo=TRUE WHERE item='2091056';
COMMIT;
SELECT item,nombre,codigo_barras,articulos_por_caja,articulos_por_nivel,activo FROM productos ORDER BY item;
SELECT COUNT(*) AS codigos_posh_registrados FROM productos WHERE codigo_barras IN ('POSH-7070','POSH-7859','POSH-512447','POSH-672832','POSH-845499','POSH-852583','POSH-1583892','POSH-1644309','POSH-1748643','POSH-1763550','POSH-1767386','POSH-1838774','POSH-2069264','POSH-2091056');
-- El conteo esperado es 14. Si faltan productos, insertar catálogo con 04_catalogo_base_existente.sql.
