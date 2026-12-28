-- Propósito: definir las restricciones de integridad del caso Clínica.
-- Ejecutar con el usuario CLINICA después de 01_tablas.sql.
-- Este script es re-ejecutable: elimina las restricciones R, U y C con nombre de usuario antes de crearlas.

begin
    for r_restriccion in (
        select table_name, constraint_name, constraint_type
          from user_constraints
         where constraint_type in ('R', 'U', 'C')
           and generated = 'USER NAME'
         order by decode(constraint_type, 'R', 1, 2)
    ) loop
        execute immediate 'alter table ' || r_restriccion.table_name
            || ' drop constraint ' || r_restriccion.constraint_name;
    end loop;
end;
/

-- Claves foráneas
alter table salud add constraint fk_salud_tipo_salud
    foreign key (tipo_sal_id) references tipo_salud (tipo_sal_id);

alter table unidad add constraint fk_unidad_medico
    foreign key (jefe_unidad) references medico (med_run);

alter table medico add constraint fk_medico_unidad
    foreign key (uni_id) references unidad (uni_id);

alter table medico add constraint fk_medico_cargo
    foreign key (car_id) references cargo (car_id);

alter table especialidad_medico add constraint fk_especialidad_medico_med
    foreign key (med_run) references medico (med_run);

alter table especialidad_medico add constraint fk_especialidad_medico_esp
    foreign key (esp_id) references especialidad (esp_id);

alter table paciente add constraint fk_paciente_salud
    foreign key (sal_id) references salud (sal_id);

alter table atencion add constraint fk_atencion_esp_medico
    foreign key (med_run, esp_id) references especialidad_medico (med_run, esp_id);

alter table atencion add constraint fk_atencion_paciente
    foreign key (pac_run) references paciente (pac_run);

alter table pago_atencion add constraint fk_pago_atencion
    foreign key (ate_id) references atencion (ate_id);

-- Únicos
alter table especialidad add constraint uk_especialidad_nombre unique (nombre);

alter table cargo add constraint uk_cargo_nombre unique (nombre);

alter table unidad add constraint uk_unidad_nombre unique (nombre);

-- Validaciones
alter table medico add constraint ck_medico_dv
    check (regexp_like(dv_run, '^[0-9K]$'));

alter table paciente add constraint ck_paciente_dv
    check (regexp_like(dv_run, '^[0-9K]$'));

alter table medico add constraint ck_medico_sueldo
    check (sueldo_base > 0);

alter table atencion add constraint ck_atencion_costo
    check (costo > 0);

alter table atencion add constraint ck_atencion_hora
    check (regexp_like(hr_atencion, '^([01][0-9]|2[0-3]):[0-5][0-9]$'));

alter table pago_atencion add constraint ck_pago_montos
    check (monto_atencion >= 0 and
          (monto_a_cancelar is null or monto_a_cancelar between 0 and monto_atencion));

alter table salud add constraint ck_salud_costo_pago
    check (costo_pago between 0 and 100);

alter table porc_descto_3ra_edad add constraint ck_porc_descto
    check (porcentaje_descto between 0 and 100 and anno_ter >= anno_ini);

alter table info_medico add constraint ck_info_medico_mes
    check (mes_proceso between 1 and 12);

select constraint_type, count(*)
  from user_constraints
 where generated = 'USER NAME'
 group by constraint_type
 order by 1;
