-- =============================================================================
-- vistas.sql — tablas "legibles" sobre el histórico de la plataforma
--
-- Orion-LD guarda el histórico en una tabla genérica llamada "attributes":
-- una fila por cada valor (temperatura de las 10:00, humedad de las 10:00...).
-- Es muy flexible, pero incómoda de leer. Estas VISTAS la presentan como las
-- tablas que esperaría cualquier persona: una fila por instante y una columna
-- por variable. Una vista no copia datos: es una consulta guardada que se
-- recalcula cada vez que se abre, así que siempre está al día.
--
--   datos         todo, en formato largo, con nombres cortos
--   meteo         dato horario de la estación (una fila por hora)
--   meteo_diaria  resumen por día (máxima, mínima, media, lluvia)
--   et0_diaria    resultado del cálculo de ET0 (una fila por día)
--   sonda_suelo   lecturas de la sonda de suelo simulada
--
-- Este fichero lo ejecuta automáticamente el servicio "vistas" al arrancar.
-- =============================================================================

-- Todo el histórico, con nombres cortos --------------------------------------
CREATE OR REPLACE VIEW datos AS
SELECT split_part(entityid, ':', 3)            AS tipo,
       split_part(entityid, ':', 4)            AS entidad,
       regexp_replace(id, '^.*[/#]', '')       AS variable,
       number                                  AS valor,
       text                                    AS texto,
       unitcode                                AS unidad,
       COALESCE(observedat, ts)                AS fecha_hora_utc,
       ts                                      AS guardado_utc
FROM attributes;

-- Meteorología horaria: una fila por hora -----------------------------------
CREATE OR REPLACE VIEW meteo AS
SELECT fecha_hora_utc,
       entidad                                                        AS parcela_id,
       MAX(valor) FILTER (WHERE variable = 'temperature')             AS temperatura_c,
       ROUND((MAX(valor) FILTER (WHERE variable = 'relativeHumidity') * 100)::numeric, 0)::float8
                                                                      AS humedad_rel_pct,
       MAX(valor) FILTER (WHERE variable = 'precipitation')           AS precipitacion_mm,
       MAX(valor) FILTER (WHERE variable = 'windSpeed')               AS viento_kmh
FROM datos
WHERE tipo = 'WeatherObserved' AND valor IS NOT NULL
GROUP BY fecha_hora_utc, entidad;

-- Resumen diario (día en hora UTC) ------------------------------------------
CREATE OR REPLACE VIEW meteo_diaria AS
SELECT fecha_hora_utc::date                              AS dia,
       parcela_id,
       MAX(temperatura_c)                                AS tmax_c,
       MIN(temperatura_c)                                AS tmin_c,
       ROUND(AVG(temperatura_c)::numeric, 1)::float8     AS tmedia_c,
       ROUND(SUM(precipitacion_mm)::numeric, 1)::float8  AS lluvia_mm,
       COUNT(temperatura_c)                              AS horas_con_dato
FROM meteo
GROUP BY fecha_hora_utc::date, parcela_id;

-- Resultado del cálculo: ET0 diaria -----------------------------------------
CREATE OR REPLACE VIEW et0_diaria AS
SELECT fecha_hora_utc::date                                             AS dia,
       entidad                                                          AS parcela_id,
       MAX(valor) FILTER (WHERE variable = 'et0')                       AS et0_mm_dia,
       MAX(valor) FILTER (WHERE variable = 'temperatureMax')            AS tmax_c,
       MAX(valor) FILTER (WHERE variable = 'temperatureMin')            AS tmin_c,
       MAX(valor) FILTER (WHERE variable = 'extraterrestrialRadiation') AS ra_mm_dia,
       MAX(guardado_utc)                                                AS calculado_utc
FROM datos
WHERE tipo = 'ReferenceEvapotranspiration' AND valor IS NOT NULL
GROUP BY fecha_hora_utc::date, entidad;

-- Sonda de suelo simulada ----------------------------------------------------
CREATE OR REPLACE VIEW sonda_suelo AS
SELECT fecha_hora_utc,
       entidad                                                             AS sonda_id,
       ROUND((MAX(valor) FILTER (WHERE variable = 'soilMoistureVwc') * 100)::numeric, 1)::float8
                                                                           AS humedad_suelo_pct,
       MAX(valor) FILTER (WHERE variable = 'soilTemperature')              AS temperatura_suelo_c
FROM datos
WHERE tipo = 'AgriParcelRecord' AND valor IS NOT NULL
GROUP BY fecha_hora_utc, entidad;
