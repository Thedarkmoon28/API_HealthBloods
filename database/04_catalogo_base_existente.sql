-- Selecciona tu base existente antes de ejecutar.
-- Catálogo completo: cantidades proporcionadas por el usuario y códigos internos Code 128.
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'7070','Salmón ahumado en rebanadas','Por confirmar',26,25,200,TRUE,'POSH-7070' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='7070');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'7859','Salmón noruego ahumado','Foppen',28,20,160,TRUE,'POSH-7859' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='7859');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'512447','Pan orgánico de 21 granos','Dave’s Killer Bread',10,4,40,TRUE,'POSH-512447' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='512447');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'672832','Mini baguettes francesas','Menissez',30,4,20,TRUE,'POSH-672832' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='672832');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'845499','Magdalenas','Sugar Bowl Bakery',42,8,80,TRUE,'POSH-845499' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='845499');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'852583','Mini muffins con chispas de chocolate','Café Valley Bakery',28,8,64,TRUE,'POSH-852583' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='852583');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1583892','Pastelitos de brownie','Sugar Bowl Bakery',40,8,64,TRUE,'POSH-1583892' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1583892');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1644309','Salmón rojo salvaje ahumado','Kirkland Signature',30,30,240,TRUE,'POSH-1644309' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1644309');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1748643','Pastel de chocolate','Posh Pantry',16,6,36,TRUE,'POSH-1748643' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1748643');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1763550','Pastel de limón','Posh Pantry',16,6,36,TRUE,'POSH-1763550' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1763550');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1767386','Pan tipo croissant','Schwartz Brothers',21,6,48,TRUE,'POSH-1767386' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1767386');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'1838774','Macarons surtidos','Le Chic Pâtissier',30,9,72,TRUE,'POSH-1838774' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='1838774');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'2069264','Galletas glaseadas','Kimberleys',21,10,80,TRUE,'POSH-2069264' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='2069264');
INSERT INTO productos(id,item,nombre,marca,dias_tras_descongelar,articulos_por_caja,articulos_por_nivel,activo,codigo_barras)
SELECT UUID(),'2091056','Rosca de calabaza','Por confirmar',10,8,32,TRUE,'POSH-2091056' WHERE NOT EXISTS(SELECT 1 FROM productos WHERE item='2091056');
