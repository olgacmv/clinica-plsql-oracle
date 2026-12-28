-- Propósito: cargar datos ficticios del caso Clínica, con fechas fijas.
-- Ejecutar con el usuario CLINICA después de 02_restricciones.sql.
-- Este script es re-ejecutable y los RUN usados están en rangos que no existen en Chile.

update unidad set jefe_unidad = null;

delete from pago_atencion;
delete from atencion;
delete from especialidad_medico;
delete from info_medico;
delete from paciente;
delete from medico;
delete from unidad;
delete from cargo;
delete from especialidad;
delete from salud;
delete from tipo_salud;
delete from porc_descto_3ra_edad;

-- tipo_salud
insert into tipo_salud (tipo_sal_id, descripcion) values ('F', 'Fonasa');
insert into tipo_salud (tipo_sal_id, descripcion) values ('I', 'Isapre');
insert into tipo_salud (tipo_sal_id, descripcion) values ('P', 'Particular');

-- salud
insert into salud (sal_id, descripcion, costo_pago, tipo_sal_id) values (10, 'Fonasa tramo A', 50, 'F');
insert into salud (sal_id, descripcion, costo_pago, tipo_sal_id) values (20, 'Fonasa tramo B', 40, 'F');
insert into salud (sal_id, descripcion, costo_pago, tipo_sal_id) values (30, 'Fonasa tramo C', 25, 'F');
insert into salud (sal_id, descripcion, costo_pago, tipo_sal_id) values (40, 'Isapre', 15, 'I');
insert into salud (sal_id, descripcion, costo_pago, tipo_sal_id) values (50, 'Particular', 0, 'P');

-- cargo
insert into cargo (car_id, nombre) values (1, 'Médico de planta');
insert into cargo (car_id, nombre) values (2, 'Médico residente');
insert into cargo (car_id, nombre) values (3, 'Jefe de unidad');

-- unidad
insert into unidad (uni_id, nombre) values (10, 'Atención ambulatoria');
insert into unidad (uni_id, nombre) values (20, 'Urgencia');
insert into unidad (uni_id, nombre) values (30, 'Hospitalización');

-- especialidad
insert into especialidad (esp_id, nombre) values (100, 'Medicina General');
insert into especialidad (esp_id, nombre) values (200, 'Pediatría');
insert into especialidad (esp_id, nombre) values (300, 'Traumatología');
insert into especialidad (esp_id, nombre) values (400, 'Cardiología');
insert into especialidad (esp_id, nombre) values (500, 'Dermatología');
insert into especialidad (esp_id, nombre) values (600, 'Neurología');
insert into especialidad (esp_id, nombre) values (700, 'Oftalmología');
insert into especialidad (esp_id, nombre) values (800, 'Urología');

-- porc_descto_3ra_edad
insert into porc_descto_3ra_edad (anno_ini, anno_ter, porcentaje_descto) values (65, 74, 5);
insert into porc_descto_3ra_edad (anno_ini, anno_ter, porcentaje_descto) values (75, 84, 10);
insert into porc_descto_3ra_edad (anno_ini, anno_ter, porcentaje_descto) values (85, 120, 15);

-- medico
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000001, '4', 'Ana', 'María', 'Rojas', 'Fuentes', 900000001, 950000, date '2015-03-01', 10, 1);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000002, '2', 'Bruno', 'Andrés', 'Soto', 'Pérez', 900000002, 1450000, date '2012-08-01', 20, 3);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000003, '0', 'Carla', 'Inés', 'Muñoz', 'Vera', 900000003, 880000, date '2020-01-15', 10, 2);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000004, '9', 'Diego', 'Tomás', 'Lagos', 'Silva', 900000004, 1200000, date '2018-05-02', 30, 3);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000005, '7', 'Elena', 'Paz', 'Castro', 'Núñez', 900000005, 990000, date '2021-07-01', 10, 1);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000006, '5', 'Felipe', 'José', 'Ríos', 'Araya', 900000006, 1100000, date '2016-11-01', 20, 1);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000007, '3', 'Gabriela', 'Sofía', 'Vidal', 'Ortiz', 900000007, 760000, date '2024-02-01', 10, 2);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000008, '1', 'Hugo', 'Martín', 'Pino', 'Reyes', 900000008, 1350000, date '2010-04-01', 10, 3);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000009, 'K', 'Isabel', 'Cruz', 'Mora', 'Díaz', 900000009, 920000, date '2019-10-01', 30, 1);
insert into medico (med_run, dv_run, pnombre, snombre, apaterno, amaterno, telefono, sueldo_base, fecha_contrato, uni_id, car_id)
values (90000010, '3', 'Javier', 'Luis', 'Toro', 'Campos', 900000010, 1050000, date '2022-03-01', 20, 2);

update unidad set jefe_unidad = 90000008 where uni_id = 10;
update unidad set jefe_unidad = 90000002 where uni_id = 20;
update unidad set jefe_unidad = 90000004 where uni_id = 30;

-- especialidad_medico
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000001, 100, date '2015-03-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000001, 400, date '2020-06-15');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000002, 300, date '2012-08-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000003, 200, date '2020-01-15');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000004, 400, date '2018-05-02');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000004, 600, date '2023-09-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000005, 500, date '2021-07-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000006, 100, date '2016-11-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000006, 300, date '2019-04-10');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000007, 200, date '2024-02-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000009, 600, date '2019-10-01');
insert into especialidad_medico (med_run, esp_id, fec_ini_espec) values (90000010, 100, date '2022-03-01');

-- paciente
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000001, '2', 'Laura', 'Beatriz', 'Navarro', 'Gil', date '1990-04-12', 900000101, 40);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000002, '0', 'Mateo', 'Ignacio', 'Fuentes', 'Bravo', date '1985-09-30', 900000102, 20);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000003, '9', 'Nicolás', 'Andrés', 'Herrera', 'Lillo', date '1950-02-20', 900000103, 10);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000004, '7', 'Olivia', 'Rosa', 'Sepúlveda', 'Cid', date '1958-06-05', 900000104, 30);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000005, '5', 'Pablo', 'Ernesto', 'Valdés', 'Rubio', date '1938-11-11', 900000105, 50);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000006, '3', 'Renata', 'Elisa', 'Contreras', 'Paz', date '2015-01-25', 900000106, 20);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000007, '1', 'Sebastián', 'Hugo', 'Morales', 'Leiva', date '1999-07-07', 900000107, 40);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000008, 'K', 'Teresa', 'Luz', 'Gallardo', 'Ibáñez', date '1972-03-14', 900000108, 10);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000009, '8', 'Ulises', 'Iván', 'Espinoza', 'Mena', date '2001-12-01', 900000109, 50);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (91000010, '1', 'Valentina', 'Amparo', 'Rivas', 'Soto', date '1995-05-18', 900000110, 30);
insert into paciente (pac_run, dv_run, pnombre, snombre, apaterno, amaterno, fecha_nacimiento, telefono, sal_id)
values (90000010, '3', 'Javier', 'Luis', 'Toro', 'Campos', date '1980-08-08', 900000010, 40);

-- atencion
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (1, date '2024-01-15', '09:00', 25000, 90000001, 100, 91000001);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (2, date '2024-02-20', '10:30', 30000, 90000002, 300, 91000002);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (3, date '2024-03-05', '11:00', 20000, 90000003, 200, 91000006);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (4, date '2024-03-18', '15:00', 45000, 90000004, 400, 91000003);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (5, date '2024-05-22', '16:30', 25000, 90000006, 100, 91000010);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (6, date '2024-07-09', '09:30', 35000, 90000005, 500, 91000009);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (7, date '2024-09-12', '12:00', 40000, 90000009, 600, 91000004);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (8, date '2024-11-28', '10:00', 30000, 90000002, 300, 91000005);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (9, date '2025-01-10', '09:00', 25000, 90000001, 400, 91000003);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (10, date '2025-02-14', '11:30', 20000, 90000007, 200, 91000006);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (11, date '2025-04-03', '10:00', 30000, 90000006, 300, 91000002);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (12, date '2025-04-25', '14:00', 45000, 90000004, 600, 91000004);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (13, date '2025-06-17', '09:30', 25000, 90000010, 100, 91000001);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (14, date '2025-08-08', '16:00', 35000, 90000005, 500, 91000010);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (15, date '2025-10-21', '08:30', 30000, 90000002, 300, 90000010);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (16, date '2025-11-05', '15:30', 40000, 90000009, 600, 91000005);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (17, date '2025-12-19', '11:00', 25000, 90000001, 100, 91000009);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (18, date '2026-01-12', '09:00', 30000, 90000002, 300, 91000002);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (19, date '2026-02-09', '10:00', 30000, 90000002, 300, 91000010);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (20, date '2026-03-16', '11:00', 30000, 90000002, 300, 91000001);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (21, date '2026-04-20', '12:00', 30000, 90000002, 300, 91000003);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (22, date '2026-05-11', '09:30', 30000, 90000002, 300, 91000009);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (23, date '2026-06-22', '10:30', 30000, 90000002, 300, 91000004);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (24, date '2026-08-03', '11:30', 30000, 90000002, 300, 91000005);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (25, date '2026-03-02', '15:00', 20000, 90000003, 200, 91000006);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (26, date '2026-05-27', '16:00', 45000, 90000004, 400, 91000005);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (27, date '2026-07-14', '09:00', 25000, 90000006, 100, 90000010);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (28, date '2026-09-30', '10:00', 35000, 90000005, 500, 91000001);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (29, date '2026-10-15', '14:30', 25000, 90000010, 100, 91000002);
insert into atencion (ate_id, fecha_atencion, hr_atencion, costo, med_run, esp_id, pac_run)
values (30, date '2026-11-20', '11:00', 20000, 90000007, 200, 91000006);

-- info_medico: no se indicaron filas ficticias para esta tabla.

-- pago_atencion
insert into pago_atencion (ate_id, fecha_venc_pago, fecha_pago, monto_atencion, monto_a_cancelar, obs_pago)
select ate_id, fecha_atencion + 30, fecha_atencion + 10, costo, costo, null
  from atencion
 where ate_id not in (26, 27, 28, 29, 30);

insert into pago_atencion (ate_id, fecha_venc_pago, fecha_pago, monto_atencion, monto_a_cancelar, obs_pago)
select ate_id, fecha_atencion + 30, null, costo, costo, null
  from atencion
 where ate_id in (27, 28);

-- Las atenciones 26, 29 y 30 quedan sin pago a propósito.

commit;

select (select count(*) from tipo_salud) tipo_salud,
       (select count(*) from salud) salud,
       (select count(*) from unidad) unidad,
       (select count(*) from cargo) cargo,
       (select count(*) from especialidad) especialidad,
       (select count(*) from medico) medico,
       (select count(*) from especialidad_medico) especialidad_medico,
       (select count(*) from paciente) paciente,
       (select count(*) from atencion) atencion,
       (select count(*) from pago_atencion) pago_atencion,
       (select count(*) from porc_descto_3ra_edad) porc_descto_3ra_edad,
       (select count(*) from info_medico) info_medico
  from dual;

select (select sum(sueldo_base) from medico) sum_sueldo_base,
       (select sum(costo) from atencion) sum_costo_atencion,
       (select sum(monto_atencion) from pago_atencion) sum_monto_atencion
  from dual;
