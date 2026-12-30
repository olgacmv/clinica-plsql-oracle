/* =====================================================================
   Pruebas automatizadas del caso Clínica
   Ejecutar con el usuario CLINICA después de 01 a 06 (abrir en el editor y F5).
   Cada prueba compara el resultado esperado con el obtenido y muestra OK o FALLA.
   Al final muestra el total de pruebas OK y con FALLA.

   - Las pruebas que modifican datos se deshacen con ROLLBACK TO SAVEPOINT.
   - PA_Atenciones, PA_SueldoDoc e InsertarPagoAtencion hacen COMMIT internamente:
     sus pruebas borran después lo que insertaron, así que el dataset queda igual
     (30 atenciones, 27 pagos, sin filas del año 2099 en INFO_MEDICO).
   - Los objetos se llaman con SQL dinámico: si falta uno, falla solo su prueba
     y no todo el script.
   - Las pruebas que dependen de la fecha actual (edad, antigüedad) calculan el
     resultado esperado a partir de SYSDATE, para que no dejen de cumplirse con el tiempo.
   ===================================================================== */

SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    v_ok    NUMBER := 0;
    v_falla NUMBER := 0;
    v_ignorado VARCHAR2(100);  -- resultado de pasos de preparación que no se evalúan

    -- Compara el resultado esperado con el obtenido y lleva la cuenta
    PROCEDURE verificar (p_id VARCHAR2, p_rf VARCHAR2, p_desc VARCHAR2,
                         p_esperado VARCHAR2, p_obtenido VARCHAR2) IS
    BEGIN
        IF p_esperado = p_obtenido OR (p_esperado IS NULL AND p_obtenido IS NULL) THEN
            v_ok := v_ok + 1;
            DBMS_OUTPUT.PUT_LINE('OK    ' || p_id || ' [' || p_rf || '] ' || p_desc);
        ELSE
            v_falla := v_falla + 1;
            DBMS_OUTPUT.PUT_LINE('FALLA ' || p_id || ' [' || p_rf || '] ' || p_desc
                || ' | esperado: ' || NVL(p_esperado, '(nulo)')
                || ' | obtenido: ' || NVL(p_obtenido, '(nulo)'));
        END IF;
    END verificar;

    -- Ejecuta una consulta que devuelve un solo valor
    FUNCTION valor (p_sql VARCHAR2) RETURN VARCHAR2 IS
        v_resultado VARCHAR2(4000);
    BEGIN
        EXECUTE IMMEDIATE p_sql INTO v_resultado;
        RETURN v_resultado;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 'ERROR: ' || SQLERRM;
    END valor;

    -- Ejecuta una sentencia o bloque y devuelve 0 si funciona, o el código de error
    FUNCTION ejecutar (p_sql VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        EXECUTE IMMEDIATE p_sql;
        RETURN '0';
    EXCEPTION
        WHEN OTHERS THEN
            RETURN TO_CHAR(SQLCODE);
    END ejecutar;

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== PRUEBAS CASO CLÍNICA ===');

    -- ------------------------------------------------------------
    -- BD: estructura, restricciones y datos de prueba
    -- ------------------------------------------------------------
    verificar('P01', 'BD', 'Existen 17 tablas (12 del modelo y 5 de la Evaluación 3)', '17',
        valor('select count(*) from user_tables'));
    verificar('P02', 'BD', '16 funciones, procedimientos, vistas y triggers válidos', '16',
        valor('select count(*) from user_objects where object_type in (''FUNCTION'', ''PROCEDURE'', ''VIEW'', ''TRIGGER'') and status = ''VALID'''));
    verificar('P03', 'BD', 'No hay objetos inválidos', '0',
        valor('select count(*) from user_objects where status <> ''VALID'''));
    verificar('P04', 'BD', 'Existen las 10 claves foráneas', '10',
        valor('select count(*) from user_constraints where constraint_type = ''R'''));
    verificar('P05', 'BD', 'La FK compuesta rechaza una atención en una especialidad que el médico no tiene (ORA-02291)', '-2291',
        ejecutar('insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run) values (9001, date ''2026-01-01'', ''10:00'', 1000, 90000008, 100, 91000001)'));
    verificar('P06', 'BD', 'El CHECK rechaza un dígito verificador inválido (ORA-02290)', '-2290',
        ejecutar('insert into paciente (pac_run, dv_run, pnombre, apaterno, fecha_nacimiento, sal_id) values (99100009, ''X'', ''Prueba'', ''Check'', date ''2000-01-01'', 50)'));
    verificar('P07', 'BD', 'El CHECK rechaza una hora inválida (ORA-02290)', '-2290',
        ejecutar('insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run) values (9002, date ''2026-01-01'', ''25:00'', 1000, 90000001, 100, 91000001)'));
    verificar('P08', 'BD', 'El dataset tiene 30 atenciones', '30',
        valor('select count(*) from atencion'));
    verificar('P09', 'BD', 'El dataset tiene 27 pagos', '27',
        valor('select count(*) from pago_atencion'));

    -- ------------------------------------------------------------
    -- RF-04 a RF-06: funciones de la Evaluación 2
    -- ------------------------------------------------------------
    verificar('P10', 'RF-04', 'FN_Medico devuelve el nombre completo', 'Ana María Rojas Fuentes',
        valor('select fn_medico(90000001) from dual'));
    verificar('P11', 'RF-04', 'FN_Medico devuelve NULL si el RUN no existe', NULL,
        valor('select fn_medico(1) from dual'));
    verificar('P12', 'RF-04', 'FN_Paciente devuelve el nombre completo', 'Laura Beatriz Navarro Gil',
        valor('select fn_paciente(91000001) from dual'));
    verificar('P13', 'RF-04', 'FN_Especialidad devuelve el nombre', 'Neurología',
        valor('select fn_especialidad(600) from dual'));
    verificar('P14', 'RF-04', 'FN_Especialidad devuelve NULL si el ID no existe', NULL,
        valor('select fn_especialidad(1) from dual'));
    verificar('P15', 'RF-05', 'FN_Edad calcula 40 años para quien nació hace 40 años', '40',
        valor('select fn_edad(add_months(trunc(sysdate), -480)) from dual'));
    verificar('P16', 'RF-06', 'FN_Existe encuentra a un médico', 'SI Existe',
        valor('select fn_existe(90000001) from dual'));
    verificar('P17', 'RF-06', 'FN_Existe encuentra a un paciente', 'SI Existe',
        valor('select fn_existe(91000001) from dual'));
    verificar('P18', 'RF-06', 'FN_Existe no encuentra un RUN inexistente', 'NO Existe',
        valor('select fn_existe(1) from dual'));

    -- ------------------------------------------------------------
    -- RF-07 y RF-08: vistas de la Evaluación 2
    -- ------------------------------------------------------------
    verificar('P19', 'RF-07', 'VW_ATENCIONES_PAGOS muestra las 30 atenciones', '30',
        valor('select count(*) from vw_atenciones_pagos'));
    verificar('P20', 'RF-07', 'VW_ATENCIONES_PAGOS marca 5 pagos pendientes (2 sin fecha de pago y 3 sin registro)', '5',
        valor('select count(*) from vw_atenciones_pagos where "Fecha Pago" = ''Pago Pendiente'''));
    verificar('P21', 'RF-08', 'VW_MEDICOS_ESPECIALIDAD muestra las 8 especialidades', '8',
        valor('select count(*) from vw_medicos_especialidad'));
    verificar('P22', 'RF-08', 'Traumatología tiene 2 médicos', '2',
        valor('select "Nro Medicos" from vw_medicos_especialidad where especialidad = ''Traumatología'''));
    verificar('P23', 'RF-08', 'Oftalmología aparece con 0 médicos', '0',
        valor('select "Nro Medicos" from vw_medicos_especialidad where especialidad = ''Oftalmología'''));

    -- ------------------------------------------------------------
    -- RF-09: PA_Atenciones (hace COMMIT; se limpia al final)
    -- ------------------------------------------------------------
    verificar('P24', 'RF-09', 'PA_Atenciones registra una atención válida', '0',
        ejecutar('begin pa_atenciones(date ''2026-12-01'', ''10:00'', 90000001, 91000001, 100, 25000); end;'));
    verificar('P25', 'RF-09', 'Después del registro hay 31 atenciones', '31',
        valor('select count(*) from atencion'));
    verificar('P26', 'RF-09', 'PA_Atenciones rechaza una especialidad que el médico no tiene (-20001)', '-20001',
        ejecutar('begin pa_atenciones(date ''2026-12-01'', ''10:00'', 90000008, 91000001, 100, 25000); end;'));
    verificar('P27', 'RF-09', 'PA_Atenciones rechaza un paciente inexistente (-20002)', '-20002',
        ejecutar('begin pa_atenciones(date ''2026-12-01'', ''10:00'', 90000001, 1, 100, 25000); end;'));
    EXECUTE IMMEDIATE 'delete from atencion where ate_id > 30';
    COMMIT;

    -- ------------------------------------------------------------
    -- RF-10: PA_SueldoDoc (hace COMMIT; el año 2099 se borra al final)
    -- ------------------------------------------------------------
    verificar('P28', 'RF-10', 'PA_SueldoDoc procesa diciembre de 2099 sin errores', '0',
        ejecutar('begin pa_sueldodoc(12, 2099); end;'));
    verificar('P29', 'RF-10', 'PA_SueldoDoc genera una fila por médico (10)', '10',
        valor('select count(*) from info_medico where anno_proceso = 2099 and mes_proceso = 12'));
    verificar('P30', 'RF-10', 'Sueldo menor a $1.000.000: bono de diciembre 10 % + antigüedad',
        valor('select to_char(round(950000 * 0.10) + round(950000 * 0.02 * fn_edad(date ''2015-03-01''))) from dual'),
        valor('select to_char(bonos) from info_medico where anno_proceso = 2099 and mes_proceso = 12 and numrun_medico = ''90000001-4'''));
    verificar('P31', 'RF-10', 'Sueldo de $1.000.000 o más: solo bono de antigüedad',
        valor('select to_char(round(1450000 * 0.02 * fn_edad(date ''2012-08-01''))) from dual'),
        valor('select to_char(bonos) from info_medico where anno_proceso = 2099 and mes_proceso = 12 and numrun_medico = ''90000002-2'''));
    EXECUTE IMMEDIATE 'delete from info_medico where anno_proceso = 2099';
    COMMIT;

    -- ------------------------------------------------------------
    -- RF-11 a RF-14: vista, respaldo, función y reporte de la Evaluación 3
    -- ------------------------------------------------------------
    verificar('P32', 'RF-11', 'VW_UltAtencion muestra 9 médicos (el médico sin atenciones no aparece)', '9',
        valor('select count(*) from vw_ultatencion'));
    verificar('P33', 'RF-11', 'La última atención de Bruno Soto es la 24', '24',
        valor('select "Nro Atencion" from vw_ultatencion where medico = fn_medico(90000002)'));
    verificar('P34', 'RF-12', 'RESPALDO_ATENCIONES tiene 31 filas (30 atenciones y 1 médico sin atenciones)', '31',
        valor('select count(*) from respaldo_atenciones'));
    verificar('P35', 'RF-12', 'RESPALDO_ATENCIONES incluye a los 10 médicos', '10',
        valor('select count(distinct med_run) from respaldo_atenciones'));
    verificar('P36', 'RF-13', 'FN_UltEspecialidad devuelve la especialidad más reciente', 'Cardiología',
        valor('select fn_ultespecialidad(90000001) from dual'));
    verificar('P37', 'RF-13', 'FN_UltEspecialidad sin especialidades', 'Sin especialidad',
        valor('select fn_ultespecialidad(90000008) from dual'));
    SAVEPOINT sp_empate;
    v_ignorado := ejecutar('insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000003, 500, date ''2020-01-15'')');
    verificar('P38', 'RF-13', 'FN_UltEspecialidad con dos especialidades de la misma fecha no falla', 'Pediatría',
        valor('select fn_ultespecialidad(90000003) from dual'));
    ROLLBACK TO sp_empate;
    verificar('P39', 'RF-14', 'Atenciones por año: 2024 = 8, 2025 = 9, 2026 = 13', '2024:8 2025:9 2026:13',
        valor('select listagg(anio || '':'' || total, '' '') within group (order by anio) from (select to_char(fecha_atencion, ''yyyy'') anio, count(*) total from atencion group by to_char(fecha_atencion, ''yyyy''))'));
    verificar('P40', 'RF-14', 'Marzo de 2026 tiene 2 atenciones', '2',
        valor('select sum(case when to_char(fecha_atencion, ''mm'') = ''03'' then 1 else 0 end) from atencion where to_char(fecha_atencion, ''yyyy'') = ''2026'''));

    -- ------------------------------------------------------------
    -- RF-15: trigger tr_deletePaciente (se deshace con ROLLBACK TO)
    -- ------------------------------------------------------------
    SAVEPOINT sp_trigger;
    v_ignorado := ejecutar('delete from paciente where pac_run = 91000001');
    verificar('P41', 'RF-15', 'Al borrar un paciente con 4 atenciones y 4 pagos, se respaldan 1/4/4 filas', '1/4/4',
        valor('select (select count(*) from paciente_aux where pac_run = 91000001) || ''/'' || (select count(*) from atencion_aux where pac_run = 91000001) || ''/'' || (select count(*) from pago_atencion_aux where ate_id in (1, 13, 20, 28)) from dual'));
    verificar('P42', 'RF-15', 'Sus atenciones ya no están en ATENCION', '0',
        valor('select count(*) from atencion where pac_run = 91000001'));
    ROLLBACK TO sp_trigger;
    verificar('P43', 'RF-15', 'El ROLLBACK devuelve al paciente y sus 4 atenciones', '4',
        valor('select count(*) from atencion where pac_run = 91000001'));

    -- ------------------------------------------------------------
    -- RF-16: descuentos e InsertarPagoAtencion (hace COMMIT; se limpia al final)
    -- ------------------------------------------------------------
    verificar('P44', 'RF-16', 'FN_DesctoSalud: Fonasa tramo A = 50 %', '50',
        valor('select fn_desctosalud(91000003) from dual'));
    verificar('P45', 'RF-16', 'FN_DesctoSalud: paciente inexistente = 0', '0',
        valor('select fn_desctosalud(1) from dual'));
    verificar('P46', 'RF-16', 'FN_DesctoEdad: menor de 65 años = 0 %', '0',
        valor('select fn_desctoedad(91000001) from dual'));
    SAVEPOINT sp_edad;
    v_ignorado := ejecutar('insert into paciente (pac_run, dv_run, pnombre, apaterno, fecha_nacimiento, sal_id) values (99100001, ''1'', ''Prueba'', ''Setenta'', add_months(trunc(sysdate), -846), 50)');
    v_ignorado := ejecutar('insert into paciente (pac_run, dv_run, pnombre, apaterno, fecha_nacimiento, sal_id) values (99100002, ''2'', ''Prueba'', ''Ochenta'', add_months(trunc(sysdate), -966), 50)');
    verificar('P47', 'RF-16', 'FN_DesctoEdad: 70 años = 5 %', '5',
        valor('select fn_desctoedad(99100001) from dual'));
    verificar('P48', 'RF-16', 'FN_DesctoEdad: 80 años = 10 %', '10',
        valor('select fn_desctoedad(99100002) from dual'));
    ROLLBACK TO sp_edad;
    verificar('P49', 'RF-16', 'FN_DesctoEdad: 85 años o más = 15 %', '15',
        valor('select fn_desctoedad(91000005) from dual'));
    verificar('P50', 'RF-16', 'InsertarPagoAtencion registra la atención 29 sin errores', '0',
        ejecutar('begin insertarpagoatencion(29, date ''2026-11-14'', null, ''Prueba 07''); end;'));
    verificar('P51', 'RF-16', 'Atención 29: $25.000 - 40 % Fonasa B = $15.000', '15000',
        valor('select monto_a_cancelar from pago_atencion where ate_id = 29'));
    verificar('P52', 'RF-16', 'InsertarPagoAtencion registra la atención 26 sin errores', '0',
        ejecutar('begin insertarpagoatencion(26, date ''2026-06-26'', null, ''Prueba 07''); end;'));
    verificar('P53', 'RF-16', 'Atención 26: $45.000 - 0 % Particular - 15 % tercera edad = $38.250', '38250',
        valor('select monto_a_cancelar from pago_atencion where ate_id = 26'));
    verificar('P54', 'RF-16', 'InsertarPagoAtencion rechaza un pago duplicado (-20004)', '-20004',
        ejecutar('begin insertarpagoatencion(29, date ''2026-11-14'', null, ''Duplicado''); end;'));
    verificar('P55', 'RF-16', 'InsertarPagoAtencion rechaza una atención inexistente (-20003)', '-20003',
        ejecutar('begin insertarpagoatencion(9999, date ''2026-11-14'', null, ''No existe''); end;'));
    EXECUTE IMMEDIATE 'delete from pago_atencion where ate_id in (26, 29)';
    COMMIT;

    -- ------------------------------------------------------------
    -- RF-17: MEDICOCONT y trigger InicializaCont (se deshace con ROLLBACK TO)
    -- ------------------------------------------------------------
    verificar('P56', 'RF-17', 'MEDICOCONT tiene una fila por cada médico (10)', '10',
        valor('select count(*) from medicocont'));
    SAVEPOINT sp_cont;
    v_ignorado := ejecutar('insert into medico (med_run, dv_run, pnombre, apaterno, fecha_contrato) values (99000001, ''1'', ''Prueba'', ''Contrato'', date ''2024-03-10'')');
    v_ignorado := ejecutar('insert into medico (med_run, dv_run, pnombre, apaterno) values (99000002, ''2'', ''Prueba'', ''SinFecha'')');
    verificar('P57', 'RF-17', 'InicializaCont crea la fila del año de contrato con 12 meses en 0', '1',
        valor('select count(*) from medicocont where med_run = 99000001 and anio = 2024 and mes_01 + mes_02 + mes_03 + mes_04 + mes_05 + mes_06 + mes_07 + mes_08 + mes_09 + mes_10 + mes_11 + mes_12 = 0'));
    verificar('P58', 'RF-17', 'Sin fecha de contrato usa el año actual', '1',
        valor('select count(*) from medicocont where med_run = 99000002 and anio = extract(year from sysdate)'));
    ROLLBACK TO sp_cont;

    -- ------------------------------------------------------------
    -- Estado final: el dataset quedó como estaba
    -- ------------------------------------------------------------
    verificar('P59', 'BD', 'Estado final: 30 atenciones, 27 pagos, 10 médicos, 0 filas de 2099', '30/27/10/0',
        valor('select (select count(*) from atencion) || ''/'' || (select count(*) from pago_atencion) || ''/'' || (select count(*) from medico) || ''/'' || (select count(*) from info_medico where anno_proceso = 2099) from dual'));

    DBMS_OUTPUT.PUT_LINE('=== RESULTADO: ' || v_ok || ' OK, ' || v_falla || ' FALLA ===');
END;
/
