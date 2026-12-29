/* =====================================================================
   Evaluación 3 — Vista, respaldo, función, reporte matricial, triggers,
   funciones de descuento y procedimiento de pago
   Ejecutar con el usuario CLINICA después de 05_eval2_objetos.sql
   (usa FN_Medico, FN_Paciente, FN_Especialidad y FN_Edad).
   RF-11 VW_UltAtencion · RF-12 RESPALDO_ATENCIONES · RF-13 FN_UltEspecialidad
   RF-14 reporte matricial · RF-15 tr_deletePaciente · RF-16 FN_DesctoSalud,
   FN_DesctoEdad e InsertarPagoAtencion · RF-17 MEDICOCONT e InicializaCont
   Código tal como se entregó. Cambios: RUN y atenciones de prueba del dataset
   ficticio, unidad y cargo válidos en la prueba del trigger, conteos esperados
   actualizados, y limpieza de los pagos de prueba. v1.1: se quitaron los DROP
   previos y se agregó una limpieza inicial de las tablas de esta evaluación (re-ejecutable).
   v1.1: FN_UltEspecialidad usa MAX() para no fallar si dos especialidades tienen la misma fecha.
   v1.1: la carga inicial de MEDICOCONT usa INSERT ... SELECT (sin desactivar FK ni borrar médicos).
   v1.2: InsertarPagoAtencion lanza errores con RAISE_APPLICATION_ERROR (-20003, -20004).
   ===================================================================== */

SET SERVEROUTPUT ON;

-- ============================================================
-- Limpieza previa: elimina las tablas de esta evaluación si existen (re-ejecutable)
-- ============================================================
declare
    v_tablas sys.odcivarchar2list := sys.odcivarchar2list(
        'RESPALDO_ATENCIONES',
        'PACIENTE_AUX',
        'ATENCION_AUX',
        'PAGO_ATENCION_AUX',
        'MEDICOCONT',
        'MEDICO_BKP' -- ya no se crea desde v1.1
    );
    v_existe number(1);
begin
    for i in 1 .. v_tablas.count loop
        select count(*)
          into v_existe
          from user_tables
         where table_name = v_tablas(i);

        if v_existe > 0 then
            execute immediate 'drop table ' || v_tablas(i) || ' cascade constraints purge';
        end if;
    end loop;
end;
/

-- ============================================================
-- RF-11: Vista con la última atención de cada médico
-- ============================================================
CREATE OR REPLACE VIEW VW_UltAtencion AS
SELECT a.ate_id                   AS "Nro Atencion",
       a.fecha_atencion           AS Fecha,
       a.hr_atencion              AS Hora,
       FN_Medico(a.med_run)       AS Medico,
       FN_Paciente(a.pac_run)     AS Paciente,
       FN_Especialidad(a.esp_id)  AS Especialidad
FROM   atencion a
WHERE  a.fecha_atencion = (SELECT MAX(b.fecha_atencion)
                           FROM   atencion b
                           WHERE  b.med_run = a.med_run);
-- Pruebas
SELECT * FROM VW_UltAtencion ORDER BY Fecha DESC;
SELECT COUNT(*) FROM VW_UltAtencion;

-- ============================================================
-- RF-12: Tabla de respaldo con médicos, atenciones, especialidades y pacientes
-- ============================================================
CREATE TABLE respaldo_atenciones AS
SELECT /* Datos de Medico */
       m.med_run, m.dv_run AS med_dv_run, m.pnombre AS med_pnombre, m.snombre AS med_snombre,
       m.apaterno AS med_apaterno, m.amaterno AS med_amaterno, m.fecha_contrato, m.sueldo_base,
       /* Datos de Atencion */
       a.ate_id, a.fecha_atencion, a.hr_atencion, a.costo AS costo_atencion,
       /* Datos de Especialidad */
       e.esp_id, e.nombre AS nombre_especialidad,
       /* Datos de Paciente */
       p.pac_run, p.dv_run AS pac_dv_run, p.pnombre AS pac_pnombre, p.snombre AS pac_snombre,
       p.apaterno AS pac_apaterno, p.amaterno AS pac_amaterno,
       p.fecha_nacimiento AS pac_fecha_nac, p.telefono AS pac_telefono
FROM   medico m
LEFT JOIN atencion a     ON (m.med_run = a.med_run)
LEFT JOIN especialidad e ON (a.esp_id = e.esp_id)
LEFT JOIN paciente p     ON (a.pac_run = p.pac_run);
-- Pruebas
select count(*) from respaldo_atenciones;
select count(*) from respaldo_atenciones where ate_id is null;
select count(distinct med_run) from respaldo_atenciones;

-- ============================================================
-- RF-13: Función con la última especialidad obtenida por un médico
-- ============================================================
create or replace function FN_UltEspecialidad(a1 NUMBER) RETURN varchar2 IS
salida  especialidad.nombre%TYPE;
v_cant  number(2);
begin
  select count(*) into v_cant
  from especialidad_medico
  where med_run = a1;
  if v_cant = 0 then
    salida := 'Sin especialidad';
  else
    select max(e.nombre) into salida
    from especialidad e
    inner join especialidad_medico em on (e.esp_id = em.esp_id)
    where em.med_run = a1
      and em.fec_ini_espec = (select max(fec_ini_espec)
                              from especialidad_medico
                              where med_run = a1);
  end if;
  return salida;
end FN_UltEspecialidad;
/
-- Pruebas
select FN_UltEspecialidad(90000001) tiene_dos,
       FN_UltEspecialidad(90000003) tiene_una,
       FN_UltEspecialidad(1)        no_existe
from dual;
-- v1.1: empate de fecha (antes: ORA-01422 TOO_MANY_ROWS); se deshace con rollback
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000003, 500, date '2020-01-15');
select FN_UltEspecialidad(90000003) con_empate from dual;
rollback;

-- ============================================================
-- RF-14: Reporte matricial de atenciones por año y mes
-- ============================================================
select to_char(fecha_atencion,'yyyy') Anio,
sum(case when to_char(fecha_atencion,'mm') = '01' then 1 else 0 end) ene,
sum(case when to_char(fecha_atencion,'mm') = '02' then 1 else 0 end) feb,
sum(case when to_char(fecha_atencion,'mm') = '03' then 1 else 0 end) mar,
sum(case when to_char(fecha_atencion,'mm') = '04' then 1 else 0 end) abr,
sum(case when to_char(fecha_atencion,'mm') = '05' then 1 else 0 end) may,
sum(case when to_char(fecha_atencion,'mm') = '06' then 1 else 0 end) jun,
sum(case when to_char(fecha_atencion,'mm') = '07' then 1 else 0 end) jul,
sum(case when to_char(fecha_atencion,'mm') = '08' then 1 else 0 end) ago,
sum(case when to_char(fecha_atencion,'mm') = '09' then 1 else 0 end) sep,
sum(case when to_char(fecha_atencion,'mm') = '10' then 1 else 0 end) oct,
sum(case when to_char(fecha_atencion,'mm') = '11' then 1 else 0 end) nov,
sum(case when to_char(fecha_atencion,'mm') = '12' then 1 else 0 end) dic,
count(*) Total
from atencion
group by to_char(fecha_atencion,'yyyy')
order by 1;
-- Verificación doble
select to_char(fecha_atencion,'yyyy') Anio,
sum(case when to_char(fecha_atencion,'mm') = '01' then 1 else 0 end) ene,
sum(case when to_char(fecha_atencion,'mm') = '02' then 1 else 0 end) feb,
sum(case when to_char(fecha_atencion,'mm') = '03' then 1 else 0 end) mar,
sum(case when to_char(fecha_atencion,'mm') = '04' then 1 else 0 end) abr,
sum(case when to_char(fecha_atencion,'mm') = '05' then 1 else 0 end) may,
sum(case when to_char(fecha_atencion,'mm') = '06' then 1 else 0 end) jun,
sum(case when to_char(fecha_atencion,'mm') = '07' then 1 else 0 end) jul,
sum(case when to_char(fecha_atencion,'mm') = '08' then 1 else 0 end) ago,
sum(case when to_char(fecha_atencion,'mm') = '09' then 1 else 0 end) sep,
sum(case when to_char(fecha_atencion,'mm') = '10' then 1 else 0 end) oct,
sum(case when to_char(fecha_atencion,'mm') = '11' then 1 else 0 end) nov,
sum(case when to_char(fecha_atencion,'mm') = '12' then 1 else 0 end) dic,
count(*) TotalCount,
sum(case when to_char(fecha_atencion,'mm') = '01' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '02' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '03' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '04' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '05' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '06' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '07' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '08' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '09' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '10' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '11' then 1 else 0 end) +
sum(case when to_char(fecha_atencion,'mm') = '12' then 1 else 0 end) TotalSuma
from atencion
group by to_char(fecha_atencion,'yyyy')
order by 1;

-- ============================================================
-- RF-15: Trigger que respalda al paciente, sus atenciones y pagos antes de borrarlo
-- ============================================================
-- Tablas auxiliares vacías
create table paciente_aux      as select * from paciente      where 1 = 2;
create table atencion_aux      as select * from atencion      where 1 = 2;
create table pago_atencion_aux as select * from pago_atencion where 1 = 2;
-- Trigger
create or replace trigger tr_deletePaciente
before delete on paciente
for each row
declare
  v_cant number(4);
begin
  -- ¿cuántas atenciones tiene el paciente?
  select count(*) into v_cant from atencion where pac_run = :old.pac_run;
  if v_cant > 0 then
    -- 1. copiar sus pagos
    insert into pago_atencion_aux
    select * from pago_atencion
    where ate_id in (select ate_id from atencion where pac_run = :old.pac_run);
    -- 2. copiar sus atenciones
    insert into atencion_aux
    select * from atencion where pac_run = :old.pac_run;
    -- 4. borrar sus pagos
    delete from pago_atencion
    where ate_id in (select ate_id from atencion where pac_run = :old.pac_run);
    -- 5. borrar sus atenciones
    delete from atencion where pac_run = :old.pac_run;
  end if;
 -- 3. copiar el paciente, con los valores de :old (siempre, tenga o no atenciones)
 insert into paciente_aux
 values (:old.pac_run, :old.dv_run, :old.pnombre, :old.snombre, :old.apaterno,
          :old.amaterno, :old.fecha_nacimiento, :old.telefono, :old.sal_id);
end tr_deletePaciente;
/
-- Pruebas
-- Prueba 1: paciente sin atenciones
delete from paciente where pac_run = 91000007;
select count(*) from paciente_aux;        -- 1
select count(*) from atencion_aux;        -- 0
select count(*) from pago_atencion_aux;   -- 0
-- Prueba 2: paciente con 4 atenciones y 4 pagos
delete from paciente where pac_run = 91000001;
select count(*) from paciente_aux;        -- 2
select count(*) from atencion_aux;        -- 4
select count(*) from pago_atencion_aux;   -- 4
rollback;

-- ============================================================
-- RF-16: Funciones de descuento y procedimiento de pago con descuentos
-- ============================================================
create or replace function FN_DesctoSalud(a1 NUMBER) RETURN number IS
salida salud.costo_pago%TYPE;
v_cant number(2);
begin
  select count(*) into v_cant from paciente where pac_run = a1;
  if v_cant = 0 then
    salida := 0;
  else
    /* Costo_pago es el % de descuento según la salud del paciente */
    select nvl(s.costo_pago, 0) into salida
    from paciente p
    inner join salud s on (p.sal_id = s.sal_id)
    where p.pac_run = a1;
  end if;
  return salida;
end FN_DesctoSalud;
/
CREATE OR REPLACE FUNCTION fn_desctoedad (
    a1 NUMBER
) RETURN NUMBER IS
    salida   NUMBER(4);
    v_edad   NUMBER(3);
    v_existe NUMBER(2);
BEGIN
    SELECT COUNT(*)
    INTO v_existe
    FROM paciente
    WHERE pac_run = a1;
    IF v_existe = 0 THEN
        salida := 0;
    ELSE
        SELECT fn_edad(fecha_nacimiento)
        INTO v_edad
        FROM paciente
        WHERE pac_run = a1;
        SELECT COUNT(*)
        INTO v_existe
        FROM porc_descto_3ra_edad
        WHERE v_edad BETWEEN anno_ini AND anno_ter;
        IF v_existe = 0 THEN
            salida := 0;
        ELSE
            SELECT porcentaje_descto
            INTO salida
            FROM porc_descto_3ra_edad
            WHERE v_edad BETWEEN anno_ini AND anno_ter;
        END IF;
    END IF;
    RETURN salida;
END fn_desctoedad;
/
-- Pruebas de las funciones
select pac_run,
       FN_Edad(fecha_nacimiento) edad,
       FN_DesctoSalud(pac_run)   desc_salud,
       FN_DesctoEdad(pac_run)    desc_edad
from paciente
where pac_run in (91000001, 91000003, 91000004, 91000005);
select FN_DesctoSalud(1) salud, FN_DesctoEdad(1) edad from dual;
-- Procedimiento
CREATE OR REPLACE PROCEDURE insertarpagoatencion (
    ateid          NUMBER,
    fechavencpago  DATE,
    fechapago      DATE,
    obspago        VARCHAR2
) AS
    v_pac_run         paciente.pac_run%TYPE;
    v_monto           atencion.costo%TYPE;
    v_porc_salud      NUMBER(3);
    v_porc_edad       NUMBER(4);
    v_descto_salud    NUMBER(8);
    v_descto_edad     NUMBER(8);
    v_monto_cancelar  NUMBER(8);
    v_existe_ate      NUMBER(2);
    v_existe_pago     NUMBER(2);
BEGIN
    SELECT COUNT(*)
    INTO v_existe_ate
    FROM atencion
    WHERE ate_id = ateid;
    SELECT COUNT(*)
    INTO v_existe_pago
    FROM pago_atencion
    WHERE ate_id = ateid;
    IF v_existe_ate = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'La atención ' || ateid || ' no existe');
    ELSIF v_existe_pago > 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'La atención ' || ateid || ' ya tiene un pago registrado');
    ELSE
        SELECT pac_run, costo
        INTO v_pac_run, v_monto
        FROM atencion
        WHERE ate_id = ateid;
        v_porc_salud := fn_desctosalud(v_pac_run);
        v_porc_edad  := fn_desctoedad(v_pac_run);
        v_descto_salud   := ROUND(v_monto * (v_porc_salud / 100));
        v_descto_edad    := ROUND(v_monto * (v_porc_edad / 100));
        v_monto_cancelar := v_monto - v_descto_salud - v_descto_edad;
        INSERT INTO pago_atencion (
            ate_id,
            fecha_venc_pago,
            fecha_pago,
            monto_atencion,
            monto_a_cancelar,
            obs_pago
        ) VALUES (
            ateid,
            fechavencpago,
            fechapago,
            v_monto,
            v_monto_cancelar,
            obspago
        );
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Pago registrado. Monto atención: $ ' || v_monto ||
                             ' | Descto Salud (' || v_porc_salud || '%): $ ' || v_descto_salud ||
                             ' | Descto 3ra Edad (' || v_porc_edad || '%): $ ' || v_descto_edad ||
                             ' | Monto a cancelar: $ ' || v_monto_cancelar);
    END IF;
END insertarpagoatencion;
/
-- Pruebas del procedimiento
SET SERVEROUTPUT ON;
-- Prueba 1: atención 29 (sin pago)
begin insertarpagoatencion(29, to_date('14-11-2026','DD-MM-YYYY'), null, 'Pago con descuentos'); end;
/
-- Prueba 2: atención 26 (sin pago), paciente de tercera edad
begin insertarpagoatencion(26, sysdate + 30, null, 'Pago con descuentos'); end;
/
-- Validaciones
begin insertarpagoatencion(29, sysdate, null, 'Duplicado'); exception when others then dbms_output.put_line('Error esperado: ' || sqlerrm); end;
/
begin insertarpagoatencion(9999, sysdate, null, 'No existe'); exception when others then dbms_output.put_line('Error esperado: ' || sqlerrm); end;
/
select * from pago_atencion where ate_id in (29, 26);
-- Limpieza de la prueba: el procedimiento hace COMMIT; se devuelve el dataset a sus 27 pagos
delete from pago_atencion where ate_id in (26, 29);
commit;

-- ============================================================
-- RF-17: Tabla MEDICOCONT y trigger InicializaCont
-- ============================================================
/*Tabla MEDICOCONT: llave = run del médico + año de contratación */
create table medicocont
(med_run number(8) not null,
 anio    number(4) not null,
 mes_01  number(4), mes_02 number(4), mes_03 number(4), mes_04 number(4),
 mes_05  number(4), mes_06 number(4), mes_07 number(4), mes_08 number(4),
 mes_09  number(4), mes_10 number(4), mes_11 number(4), mes_12 number(4));
alter table medicocont add constraint pk_medicocont primary key (med_run, anio);
/* Trigger: por cada médico insertado, inicializa su fila con los 12 meses en 0 */
create or replace trigger InicializaCont
before insert on medico
for each row
declare
  v_anio number(4);
  v_cant number(2);
begin
  v_anio := to_char(nvl(:new.fecha_contrato, sysdate), 'yyyy');
  select count(*) into v_cant
  from medicocont
  where med_run = :new.med_run
    and anio = v_anio;
  if v_cant = 0 then
    insert into medicocont (med_run, anio, mes_01, mes_02, mes_03, mes_04, mes_05, mes_06,
                            mes_07, mes_08, mes_09, mes_10, mes_11, mes_12)
    values (:new.med_run, v_anio, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  end if;
end InicializaCont;
/
/* Prueba del trigger (sin grabar) */
select count(*) from medico;        -- 10
select * from medicocont;           -- vacía
-- médico con fecha de contrato
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, sueldo_base, fecha_contrato, uni_id, car_id)
values (99000001, '1', 'Prueba', 'Uno', 'Trigger', 'Test', 800000, to_date('10-03-2024','DD-MM-YYYY'), 10, 1);
-- médico sin fecha de contrato (usa el año actual)
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno)
values (99000002, '2', 'Prueba', 'Dos', 'Trigger', 'Test');
select * from medicocont;           -- 99000001 con 2024 y 99000002 con 2026
rollback;
select count(*) from medico;        -- vuelve a 10
select count(*) from medicocont;    -- vuelve a 0
/* Carga de los médicos existentes en MEDICOCONT.
   v1.1: en lugar de desactivar FK, borrar y reinsertar los médicos, se inserta directamente
   la misma fila que generaría el trigger (año de contrato, o año actual si no tiene). */
insert into medicocont (med_run, anio, mes_01, mes_02, mes_03, mes_04, mes_05, mes_06,
                        mes_07, mes_08, mes_09, mes_10, mes_11, mes_12)
select m.med_run,
       to_number(to_char(nvl(m.fecha_contrato, sysdate), 'yyyy')),
       0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
from   medico m
where  not exists (select 1
                   from   medicocont c
                   where  c.med_run = m.med_run
                     and  c.anio = to_number(to_char(nvl(m.fecha_contrato, sysdate), 'yyyy')));
commit;
-- verificar
select count(*) from medico;        -- 10
select count(*) from medicocont;    -- 10
select * from medicocont;
