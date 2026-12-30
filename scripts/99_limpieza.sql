/* =====================================================================
   Limpieza — deja el esquema CLINICA vacío
   Ejecutar con el usuario CLINICA. Elimina solo los objetos que crean
   los scripts 01 a 06 y solo si existen (se puede ejecutar varias veces).
   No elimina al usuario: para eso está 00_usuario.sql.
   ===================================================================== */

SET SERVEROUTPUT ON;

-- 1. Vistas, funciones, procedimientos y secuencia
BEGIN
    FOR r IN (
        SELECT object_type, object_name
        FROM   user_objects
        WHERE  object_type IN ('VIEW', 'FUNCTION', 'PROCEDURE', 'SEQUENCE')
        AND    object_name IN (
                   'VW_ATENCIONES_PAGOS', 'VW_MEDICOS_ESPECIALIDAD', 'VW_ULTATENCION',
                   'FN_MEDICO', 'FN_PACIENTE', 'FN_ESPECIALIDAD', 'FN_EDAD', 'FN_EXISTE',
                   'FN_ULTESPECIALIDAD', 'FN_DESCTOSALUD', 'FN_DESCTOEDAD',
                   'PA_ATENCIONES', 'PA_SUELDODOC', 'INSERTARPAGOATENCION',
                   'SEQ_ATENCION')
        ORDER BY object_type, object_name
    ) LOOP
        EXECUTE IMMEDIATE 'DROP ' || r.object_type || ' ' || r.object_name;
        DBMS_OUTPUT.PUT_LINE('Eliminado: ' || r.object_type || ' ' || r.object_name);
    END LOOP;
END;
/

-- 2. Tablas (los triggers se eliminan junto con su tabla)
BEGIN
    FOR r IN (
        SELECT table_name
        FROM   user_tables
        WHERE  table_name IN (
                   'RESPALDO_ATENCIONES', 'PACIENTE_AUX', 'ATENCION_AUX', 'PAGO_ATENCION_AUX',
                   'MEDICOCONT', 'MEDICO_BKP',
                   'PAGO_ATENCION', 'ATENCION', 'ESPECIALIDAD_MEDICO', 'INFO_MEDICO',
                   'PACIENTE', 'MEDICO', 'UNIDAD', 'CARGO', 'ESPECIALIDAD',
                   'SALUD', 'TIPO_SALUD', 'PORC_DESCTO_3RA_EDAD')
    ) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || r.table_name || ' CASCADE CONSTRAINTS PURGE';
        DBMS_OUTPUT.PUT_LINE('Eliminada: TABLE ' || r.table_name);
    END LOOP;
END;
/

-- 3. Verificación: ambas consultas deben devolver "no rows selected"
SELECT object_type, object_name FROM user_objects ORDER BY object_type, object_name;
SELECT object_name, original_name FROM user_recyclebin;
