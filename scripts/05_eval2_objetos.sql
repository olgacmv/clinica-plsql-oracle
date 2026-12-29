/* =====================================================================
   Evaluación 2 — Funciones, vistas y procedimientos almacenados
   Ejecutar con el usuario CLINICA después de 04_eval1_bloques.sql.
   RF-04 FN_Medico, FN_Paciente, FN_Especialidad · RF-05 FN_Edad · RF-06 FN_Existe
   RF-07 VW_ATENCIONES_PAGOS · RF-08 VW_MEDICOS_ESPECIALIDAD
   RF-09 PA_Atenciones · RF-10 PA_SueldoDoc
   Código tal como se entregó. Cambios: orden por dependencias, "/" faltante en
   FN_Existe y RUN de prueba del dataset ficticio. v1.1: se quitaron los DROP
   previos (CREATE OR REPLACE ya reemplaza el objeto).
   v1.1: FN_Medico, FN_Paciente y FN_Especialidad devuelven NULL si el RUN/ID no existe.
   v1.2: PA_Atenciones lanza errores con RAISE_APPLICATION_ERROR (-20001, -20002).
   v1.2: PA_Atenciones obtiene ate_id desde la secuencia SEQ_ATENCION (antes MAX+1).
   v1.2: FN_Existe cuenta en una variable NUMBER; PA_SueldoDoc sin la variable v_medico que no se usaba.
   ===================================================================== */

SET SERVEROUTPUT ON;

-- ============================================================
-- FUNCIONES
-- ============================================================
CREATE OR REPLACE FUNCTION fn_medico (
    a1 NUMBER
) RETURN VARCHAR2 IS
    salida VARCHAR2(100);
BEGIN
    SELECT
        pnombre
        || ' '
        || snombre
        || ' '
        || apaterno
        || ' '
        || amaterno
    INTO salida
    FROM
        medico
    WHERE
        med_run = a1;
    RETURN salida;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_medico;
/

CREATE OR REPLACE FUNCTION fn_paciente (
    a1 NUMBER
) RETURN VARCHAR2 IS
    salida VARCHAR2(100);
BEGIN
    SELECT
        pnombre
        || ' '
        || snombre
        || ' '
        || apaterno
        || ' '
        || amaterno
    INTO salida
    FROM
        paciente
    WHERE
        pac_run = a1;
    RETURN salida;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_paciente;
/

CREATE OR REPLACE FUNCTION FN_Especialidad (
    a1 NUMBER
) RETURN VARCHAR2 IS
    salida VARCHAR2(60);
BEGIN
    SELECT
        nombre
    INTO salida
    FROM
        especialidad
    WHERE
        esp_id = a1;
    RETURN salida;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END FN_Especialidad;
/

CREATE OR REPLACE FUNCTION fn_edad (
    a1 DATE
) RETURN NUMBER IS
    salida NUMBER(3);
BEGIN
    salida := trunc(months_between(sysdate, a1) / 12);
    RETURN salida;
END fn_edad;
/

CREATE OR REPLACE FUNCTION fn_existe (
    a1 NUMBER
) RETURN VARCHAR2 IS
    salida VARCHAR2(60);
    v_total NUMBER;
BEGIN
    SELECT
        COUNT(*)
    INTO v_total
    FROM
        (
            SELECT
                med_run
            FROM
                medico
            WHERE
                med_run = a1
            UNION
            SELECT
                pac_run
            FROM
                paciente
            WHERE
                pac_run = a1
        );
    IF v_total = 0 THEN
        salida := 'NO Existe';
    ELSE
        salida := 'SI Existe';
    END IF;
    RETURN salida;
END fn_existe;
/

-- ============================================================
-- VISTAS
-- ============================================================
CREATE OR REPLACE VIEW vw_atenciones_pagos AS
    SELECT
        a.ate_id                  AS atencion,
        fn_paciente(a.pac_run)    AS paciente,
        fn_medico(a.med_run)      AS medico,
        fn_especialidad(a.esp_id) AS especialidad,
        a.fecha_atencion          AS "Fecha Atencion",
        a.hr_atencion             AS hora,
        a.costo                   AS "Monto Atencion",
        p.fecha_venc_pago         AS "Fecha Vencimiento",
        nvl(to_char(p.fecha_pago, 'DD-MM-YYYY'),
            'Pago Pendiente')     AS "Fecha Pago"
    FROM
        atencion      a
        LEFT JOIN pago_atencion p ON ( a.ate_id = p.ate_id );

CREATE OR REPLACE VIEW vw_medicos_especialidad AS
    SELECT
        e.nombre          AS especialidad,
        COUNT(em.med_run) AS "Nro Medicos"
    FROM
        especialidad        e
        LEFT JOIN especialidad_medico em ON ( e.esp_id = em.esp_id )
    GROUP BY
        e.nombre;

-- ============================================================
-- PROCEDIMIENTOS
-- ============================================================
-- Secuencia para ate_id (v1.2). Se recrea en cada ejecución partiendo del MAX actual.
DECLARE
    v_existe NUMBER;
    v_inicio NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_existe FROM user_sequences WHERE sequence_name = 'SEQ_ATENCION';
    IF v_existe > 0 THEN
        EXECUTE IMMEDIATE 'DROP SEQUENCE seq_atencion';
    END IF;
    SELECT NVL(MAX(ate_id), 0) + 1 INTO v_inicio FROM atencion;
    EXECUTE IMMEDIATE 'CREATE SEQUENCE seq_atencion START WITH ' || v_inicio || ' INCREMENT BY 1 NOCACHE';
END;
/

CREATE OR REPLACE PROCEDURE pa_atenciones (
    fecha  DATE,
    hora   VARCHAR2,
    runmed NUMBER,
    runpac NUMBER,
    espid  NUMBER,
    costo  NUMBER
) AS
    v_id     NUMBER;
    v_medesp NUMBER;
    v_pac    NUMBER;
BEGIN
    SELECT
        COUNT(*)
    INTO v_medesp
    FROM
        especialidad_medico
    WHERE
            med_run = runmed
        AND esp_id = espid;
    SELECT
        COUNT(*)
    INTO v_pac
    FROM
        paciente
    WHERE
        pac_run = runpac;
    IF v_medesp = 0 THEN
        raise_application_error(-20001, 'el médico no tiene esa especialidad');
    ELSIF v_pac = 0 THEN
        raise_application_error(-20002, 'el paciente no existe');
    ELSE
        v_id := seq_atencion.NEXTVAL;
        INSERT INTO atencion (
            ate_id,
            fecha_atencion,
            hr_atencion,
            costo,
            med_run,
            esp_id,
            pac_run
        ) VALUES (
            v_id,
            fecha,
            hora,
            costo,
            runmed,
            espid,
            runpac
        );
        COMMIT;
        dbms_output.put_line('Atencion registrada con ID ' || v_id);
    END IF;
END pa_atenciones;
/

CREATE OR REPLACE PROCEDURE PA_SueldoDoc (mes NUMBER, anno NUMBER) AS
  v_bono_dic   NUMBER;
  v_bono_sep   NUMBER;
  v_bono_anos  NUMBER;
  v_atenciones NUMBER;
  v_anos       NUMBER;
BEGIN
  DELETE FROM info_medico
  WHERE anno_proceso = anno
    AND mes_proceso = mes;
  FOR v_medico IN (SELECT * FROM medico) LOOP
    v_bono_dic := 0;
    v_bono_sep := 0;
    -- PARTE 1: BONO DICIEMBRE
    IF mes = 12 AND v_medico.sueldo_base < 1000000 THEN
       v_bono_dic := ROUND(v_medico.sueldo_base * 0.10);
    END IF;
    -- PARTE 2: BONO SEPTIEMBRE
    IF mes = 9 THEN
       SELECT COUNT(*)
       INTO v_atenciones
       FROM atencion
       WHERE med_run = v_medico.med_run
         AND EXTRACT(YEAR FROM fecha_atencion) = anno
         AND EXTRACT(MONTH FROM fecha_atencion) <= 9;
       IF v_atenciones > 6 THEN
          v_bono_sep := ROUND(v_medico.sueldo_base * 0.05);
       END IF;
    END IF;
    -- BONO ANTIGÜEDAD
    v_anos := FN_Edad(v_medico.fecha_contrato);
    v_bono_anos := ROUND(v_medico.sueldo_base * 0.02 * v_anos);
    -- PARTE 3: INSERTAR INFORMACION DEL MEDICO
    INSERT INTO info_medico (
        anno_proceso,
        mes_proceso,
        numrun_medico,
        nombre_completo,
        sueldo_base,
        bonos,
        sueldo_final
    )
    VALUES (
        anno,
        mes,
        v_medico.med_run || '-' || v_medico.dv_run,
        FN_Medico(v_medico.med_run),
        v_medico.sueldo_base,
        v_bono_dic + v_bono_sep + v_bono_anos,
        v_medico.sueldo_base + v_bono_dic + v_bono_sep + v_bono_anos
    );
    DBMS_OUTPUT.PUT_LINE(
        v_medico.med_run || ' sueldo final $ ' ||
        (v_medico.sueldo_base + v_bono_dic + v_bono_sep + v_bono_anos)
    );
  END LOOP;
  COMMIT;
END PA_SueldoDoc;
/

-- ============================================================
-- PRUEBAS DE LA ENTREGA (RUN del dataset ficticio)
-- ============================================================
select FN_Medico(90000001) from dual;
select FN_Paciente(91000001) from dual;
select FN_Especialidad(600) from dual;
-- v1.1: RUN/ID inexistente desde PL/SQL (antes: ORA-01403)
begin
  dbms_output.put_line('FN_Medico(1) = [' || FN_Medico(1) || ']');
  dbms_output.put_line('FN_Paciente(1) = [' || FN_Paciente(1) || ']');
  dbms_output.put_line('FN_Especialidad(1) = [' || FN_Especialidad(1) || ']');
end;
/

select pac_run, fecha_nacimiento, FN_Edad(fecha_nacimiento) edad
from paciente
where pac_run in (91000001, 91000005);

select FN_Existe(90000001) solo_medico,
       FN_Existe(91000001) solo_paciente,
       FN_Existe(90000010) ambos,
       FN_Existe(1)        no_existe
from dual;

SELECT * FROM vw_atenciones_pagos ORDER BY Paciente, Atencion;
SELECT * FROM vw_atenciones_pagos WHERE "Fecha Pago" = 'Pago Pendiente';
SELECT COUNT(*) FROM vw_atenciones_pagos;

SELECT * FROM vw_medicos_especialidad ORDER BY "Nro Medicos" DESC, Especialidad;

begin PA_Atenciones(sysdate, '10:30', 90000002, 91000001, 300, 25000); end;
/
begin PA_Atenciones(sysdate, '10:45', 90000003, 91000002, 200, 25000); end;
/
begin PA_Atenciones(sysdate, '11:00', 90000002, 91000001, 600, 25000); exception when others then dbms_output.put_line('Error esperado: ' || sqlerrm); end;
/
select count(*) from paciente where pac_run = 1;
begin PA_Atenciones(sysdate, '11:30', 90000002, 1, 300, 25000); exception when others then dbms_output.put_line('Error esperado: ' || sqlerrm); end;
/
-- Limpieza de la prueba: devuelve el dataset a sus 30 atenciones
delete from atencion where ate_id > 30;
commit;

begin PA_SueldoDoc(11, 2026); end;
/
begin PA_SueldoDoc(12, 2026); end;
/
begin PA_SueldoDoc(9, 2026); end;
/
select mes_proceso, count(*) from info_medico group by mes_proceso order by 1;
select mes_proceso, numrun_medico, sueldo_base, bonos, sueldo_final
from info_medico
where numrun_medico in ('90000001-4', '90000002-2', '90000008-1')
order by numrun_medico, mes_proceso;
