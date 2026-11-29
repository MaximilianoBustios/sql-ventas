
-- ============================================================
-- Semana 2: mini evaluación y refuerzo
-- Tablas: ventas, facturas, contactos | PostgreSQL 18.6
-- Las consultas con CURRENT_DATE se ejecutaron el 27/11/2026
-- ============================================================


-- ------------------------------------------------------------
-- Mini evaluación
-- ------------------------------------------------------------

-- 1. Las 3 ventas de mayor monto de octubre de 2026 (desempate con id_venta)
SELECT
	id_venta,
	vendedor,
	monto
FROM
	ventas
WHERE
	fecha >= '2026-10-01'
	AND fecha < '2026-11-01'
ORDER BY
	monto DESC,
	id_venta
LIMIT 3;

-- 2. ¿Por qué WHERE fecha_pago = NULL no devuelve nada?
-- Respuesta: NULL no es un valor, es la ausencia de uno, y no se puede comparar
-- con operadores como =. Para filtrarlo se usan IS NULL o IS NOT NULL.
-- Consulta correcta: facturas sin cobrar.
SELECT
	id_factura,
	vendedor,
	monto,
	fecha_pago
FROM
	facturas
WHERE
	fecha_pago IS NULL;

-- 3. Facturas de Laura o Sofía de categoría Librería o Electricidad
SELECT
	*
FROM
	facturas
WHERE
	(vendedor = 'Laura' OR vendedor = 'Sofía')
	AND (categoria = 'Librería' OR categoria = 'Electricidad');

-- 4. Cantidad de facturas y total facturado por categoría, solo con más de 2 facturas
SELECT
	categoria,
	COUNT(*) AS total_facturas,
	SUM(monto) AS total_facturado
FROM
	facturas
GROUP BY
	categoria
HAVING
	COUNT(*) > 2;

-- 5. Diferencia entre WHERE y HAVING, con un ejemplo de facturas
-- WHERE iltra antes que HAVING. WHERE trabaja con columnas mientras que HAVING con agregaciones.

-- 6. Por cliente: facturas cobradas y sin cobrar
SELECT
	cliente,
	COUNT(fecha_pago) AS facturas_cobradas,
	COUNT(*) - COUNT(fecha_pago) AS facturas_sin_cobrar
FROM
	facturas
GROUP BY
	cliente;

-- 7. Total facturado por mes de emisión, en orden cronológico
SELECT
	DATE_TRUNC('month', fecha) AS mes,
	SUM(monto) AS total_facturado_por_mes
FROM
	facturas
GROUP BY
	mes
ORDER BY
	mes;

-- 8. Dos filtros complementarios (resultado depende de la fecha de ejecución)
-- Emitidas en los últimos 20 días (incluye el límite)
SELECT
	*
FROM
	facturas
WHERE
	fecha >= (CURRENT_DATE - 20);

-- Emitidas hace más de 20 días (no incluye el límite)
SELECT
	*
FROM
	facturas
WHERE
	fecha < (CURRENT_DATE - 20);

-- 9. Nombre normalizado de los contactos con email mal formateado
SELECT
	id,
	TRIM(INITCAP(nombre)) AS nombre_normalizado
FROM
	contactos
WHERE
	TRIM(LOWER(email)) <> email;

-- 10. Gerente: de las facturas cobradas en octubre de 2026, ¿qué vendedor
-- tiene el ticket promedio más alto?

SELECT
    vendedor,
    count(*) AS cantidad_facturas,
    AVG(monto) AS ticket_promedio
FROM
    facturas
WHERE
    fecha >= '2026-10-01'
    AND fecha < '2026-11-01'
GROUP BY
    vendedor
HAVING
    count(*) > 1;

-- ¿Cómo verificarías ese número?
-- Listo las facturas cobradas en octubre y calculo a mano el promedio por vendedor.
-- Cada vendedor tiene una sola factura cobrada en octubre, así que el número que
-- debería salir es el de 340.000, de Martín.
SELECT
	fecha_pago,
	monto,
	vendedor
FROM
	facturas
WHERE
	fecha_pago >= '2026-10-01'
	AND fecha_pago < '2026-11-01';

-- ¿Qué aclaración le harías al gerente sobre cómo leerlo?
-- El promedio de cada vendedor se calcula con una sola factura, lo cual no es
-- suficiente para considerarlo un promedio. Haría falta al menos dos montos por vendedor.


-- ------------------------------------------------------------
-- Refuerzo
-- ------------------------------------------------------------

-- R1. Las 3 ventas de mayor monto de octubre: ver pregunta 1 de la evaluación.

-- R2. Total facturado por mes de emisión y por vendedor, ordenado por mes
-- y, dentro de cada mes, de mayor a menor total
SELECT
	vendedor,
	DATE_TRUNC('month', fecha) AS mes,
	SUM(monto) AS total_facturado_por_mes
FROM
	facturas
GROUP BY
	vendedor,
	mes
ORDER BY
	mes ASC,
	total_facturado_por_mes DESC;

-- R3. Ticket promedio y cantidad de facturas por vendedor en octubre,
-- solo vendedores con más de 1 factura
SELECT
	vendedor,
	COUNT(*) AS cantidad_facturas,
	ROUND(AVG(monto), 2) AS ticket_promedio
FROM
	facturas
WHERE
	fecha >= '2026-10-01'
	AND fecha < '2026-11-01'
GROUP BY
	vendedor
HAVING
	COUNT(*) > 1;

-- Validación: facturas de octubre sin agrupar, para recalcular el promedio a mano
SELECT
	vendedor,
	monto
FROM
	facturas
WHERE
	fecha >= '2026-10-01'
	AND fecha < '2026-11-01';

-- R4. Facturas emitidas hace 25 días o menos / hace más de 25 días
-- (ejecutadas el 27/11/2026)
SELECT
	*
FROM
	facturas
WHERE
	fecha >= (CURRENT_DATE - 25);

SELECT
	*
FROM
	facturas
WHERE
	fecha < (CURRENT_DATE - 25);

-- Validación: las dos cantidades suman 12 (total de facturas)
SELECT
	count(*)
FROM
	facturas
WHERE
	fecha >= (CURRENT_DATE - 25);

SELECT
	count(*)
FROM
	facturas
WHERE
	fecha < (CURRENT_DATE - 25);

-- R5. ¿Qué hace HAVING y por qué WHERE SUM(monto) > 100000 da error?
-- WHERE filtra filas individuales. WHERE SUM(monto) > 100000 da error por que la agregacion no se realizo aun. Se debe realizar con HAVING.