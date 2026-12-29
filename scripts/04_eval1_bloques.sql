/* =====================================================================
   Evaluación 1 — Bono de diciembre a médicos (bloques anónimos y consultas)
   Ejecutar con el usuario CLINICA después de 03_datos.sql.
   RF-01: bono del 15 % para médicos con sueldo base menor a $1.000.000 (RUN ingresado como parámetro).
   RF-02: listado de médicos con bono, con su especialidad, ordenado por sueldo final.
   RF-03: estadísticas de los médicos con bono, en general y por unidad.
   Código tal como se entregó; solo se reemplazaron los RUN de prueba por RUN del dataset ficticio.
   v1.1: el bloque 2 agrupa por médico (antes duplicaba a médicos con 2 especialidades).
   v1.2: comentarios sin códigos de rúbrica; LISTAGG acotado a VARCHAR2(200).
   ===================================================================== */

SET SERVEROUTPUT ON;
SET VERIFY OFF;

-- ============================================================
-- BLOQUE 1: Cálculo de bono de diciembre y sueldo final
-- RUN de prueba: 90000001 (con bono), 90000007 (con bono), 90000002 (sin bono), 1 (no existe)
-- ============================================================
DECLARE
  -- Constantes del negocio: si cambia el % o el tope, se modifica solo aquí
  c_porc_bono  CONSTANT NUMBER := 0.15;      -- 15% de bono
  c_tope       CONSTANT NUMBER := 1000000;   -- tope de sueldo para recibir bono
  -- RUN ingresado como parámetro al ejecutar
  v_run        medico.med_run%TYPE := &run_medico;
  -- Datos del médico (%TYPE copia el tipo de la columna de la tabla)
  v_nombre     medico.pnombre%TYPE;
  v_apaterno   medico.apaterno%TYPE;
  v_amaterno   medico.amaterno%TYPE;
  v_sueldo     medico.sueldo_base%TYPE;
  -- Resultados del cálculo
  v_bono       NUMBER;
  v_sueldo_fin NUMBER;
BEGIN
  -- Encabezado con el porcentaje del bono
  DBMS_OUTPUT.PUT_LINE('=== BONO DICIEMBRE (' || c_porc_bono * 100 || '%) ===');
  -- Recupera los datos del médico según el RUN ingresado
  -- INTO guarda los valores obtenidos en las variables
  SELECT pnombre, apaterno, amaterno, sueldo_base
  INTO   v_nombre, v_apaterno, v_amaterno, v_sueldo
  FROM   medico
  WHERE  med_run = v_run;
  DBMS_OUTPUT.PUT_LINE('Médico: ' || v_nombre || ' ' || v_apaterno || ' ' || v_amaterno);
  DBMS_OUTPUT.PUT_LINE('Sueldo actual: ' || v_sueldo);
  -- Valida la condición ANTES de calcular el bono
  IF v_sueldo < c_tope THEN
    v_bono       := ROUND(v_sueldo * c_porc_bono);
    v_sueldo_fin := v_sueldo + v_bono;
    DBMS_OUTPUT.PUT_LINE('Bono: ' || v_bono);
    DBMS_OUTPUT.PUT_LINE('Sueldo final: ' || v_sueldo_fin);
  ELSE
    DBMS_OUTPUT.PUT_LINE('No corresponde bono: el sueldo ' || v_sueldo || ' no es menor a ' || c_tope);
  END IF;
-- Manejo de error: el RUN ingresado no existe en la tabla
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('El RUN no existe');
END;
/

-- ============================================================
-- BLOQUE 2: Consulta extendida con ordenamiento, unión de tablas y subconsulta
-- ============================================================
-- v1.1: se agrupa por médico y se concatenan sus especialidades (LISTAGG) para no duplicar filas
-- Versión A: todos los médicos bonificados
SELECT m.med_run,
       m.pnombre || ' ' || m.apaterno || ' ' || m.amaterno AS nombre_completo,
       CAST(LISTAGG(esp.nombre, ', ') WITHIN GROUP (ORDER BY esp.nombre) AS VARCHAR2(200)) AS especialidades,
       m.sueldo_base,
       (SELECT ROUND(m2.sueldo_base * 0.15)
        FROM   medico m2
        WHERE  m2.med_run = m.med_run) AS bono,
       m.sueldo_base + (SELECT ROUND(m2.sueldo_base * 0.15)
                        FROM   medico m2
                        WHERE  m2.med_run = m.med_run) AS sueldo_final
FROM   medico m
INNER JOIN especialidad_medico epm ON (m.med_run = epm.med_run)
INNER JOIN especialidad esp ON (epm.esp_id = esp.esp_id)
WHERE  m.sueldo_base < 1000000
GROUP BY m.med_run, m.pnombre, m.apaterno, m.amaterno, m.sueldo_base
ORDER BY sueldo_final DESC, m.apaterno ASC;

-- Versión B: filtro combinado por sueldo y RUN de los médicos de prueba
SELECT m.med_run,
       m.pnombre || ' ' || m.apaterno || ' ' || m.amaterno AS nombre_completo,
       CAST(LISTAGG(esp.nombre, ', ') WITHIN GROUP (ORDER BY esp.nombre) AS VARCHAR2(200)) AS especialidades,
       m.sueldo_base,
       (SELECT ROUND(m2.sueldo_base * 0.15)
        FROM   medico m2
        WHERE  m2.med_run = m.med_run) AS bono,
       m.sueldo_base + (SELECT ROUND(m2.sueldo_base * 0.15)
                        FROM   medico m2
                        WHERE  m2.med_run = m.med_run) AS sueldo_final
FROM   medico m
INNER JOIN especialidad_medico epm ON (m.med_run = epm.med_run)
INNER JOIN especialidad esp ON (epm.esp_id = esp.esp_id)
WHERE  m.sueldo_base < 1000000 AND m.med_run IN (90000001, 90000003)
GROUP BY m.med_run, m.pnombre, m.apaterno, m.amaterno, m.sueldo_base
ORDER BY sueldo_final DESC, m.apaterno ASC;

-- ============================================================
-- BLOQUE 3: Estadísticas generales con funciones de grupo
-- ============================================================
-- Consulta A: estadísticas generales
SELECT COUNT(*)                       AS cantidad_medicos,
       ROUND(AVG(sueldo_base))        AS sueldo_promedio,
       MIN(sueldo_base)               AS sueldo_minimo,
       MAX(sueldo_base)               AS sueldo_maximo,
       SUM(ROUND(sueldo_base * 0.15)) AS total_bonos
FROM   medico
WHERE  sueldo_base < 1000000;

-- Consulta B: estadísticas por unidad (GROUP BY)
SELECT
    u.nombre                         AS unidad,
    COUNT(*)                         AS cantidad_medicos,
    round(AVG(m.sueldo_base))        AS sueldo_promedio,
    MIN(m.sueldo_base)               AS sueldo_minimo,
    MAX(m.sueldo_base)               AS sueldo_maximo,
    SUM(round(m.sueldo_base * 0.15)) AS total_bonos
FROM medico m
    INNER JOIN unidad u ON ( m.uni_id = u.uni_id )
WHERE m.sueldo_base < 1000000
GROUP BY u.nombre
ORDER BY cantidad_medicos DESC;
