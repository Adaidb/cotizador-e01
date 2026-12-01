-- 1. Cotizados por puente: puente | cantidad | suma de total_centavos
SELECT
    puente,
    COUNT(*) AS cantidad,
    SUM(total_centavos) AS total_puente
FROM embarques
WHERE motivo IS NULL
GROUP BY puente
ORDER BY puente ASC;

-- 2. Rechazados en orden: id | motivo
SELECT
    id,
    motivo
FROM embarques
WHERE motivo IS NOT NULL
ORDER BY orden ASC;

-- 3. Carga peligrosa sin numero UN en orden: id
SELECT
    id
FROM embarques
WHERE tipo = 'peligrosa'
  AND numero_un IS NULL
ORDER BY orden ASC;