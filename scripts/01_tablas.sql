-- Propósito: crear las tablas del caso Clínica.
-- Ejecutar con el usuario CLINICA después de 00_usuario.sql.
-- Este script es re-ejecutable: elimina las tablas existentes de la lista antes de crearlas.

declare
    v_tablas sys.odcivarchar2list := sys.odcivarchar2list(
        'INFO_MEDICO',
        'PAGO_ATENCION',
        'ATENCION',
        'ESPECIALIDAD_MEDICO',
        'PACIENTE',
        'MEDICO',
        'PORC_DESCTO_3RA_EDAD',
        'SALUD',
        'TIPO_SALUD',
        'ESPECIALIDAD',
        'CARGO',
        'UNIDAD'
    );
    v_existe number;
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

create table tipo_salud (
    tipo_sal_id varchar2(3) not null,
    descripcion varchar2(50) not null,
    constraint pk_tipo_salud primary key (tipo_sal_id)
);
comment on table tipo_salud is 'Tipos de sistema de salud.';

create table salud (
    sal_id number(3) not null,
    descripcion varchar2(60) not null,
    costo_pago number(3) not null,
    tipo_sal_id varchar2(3) not null,
    constraint pk_salud primary key (sal_id)
);
comment on table salud is 'Sistemas de salud y su porcentaje de descuento.';
comment on column salud.costo_pago is 'Porcentaje de descuento según el sistema de salud del paciente';

create table unidad (
    uni_id number(4) not null,
    nombre varchar2(40) not null,
    jefe_unidad number(8),
    constraint pk_unidad primary key (uni_id)
);
comment on table unidad is 'Unidades de atención de la clínica.';
comment on column unidad.jefe_unidad is 'RUN del médico jefe; se asigna después de cargar los médicos';

create table cargo (
    car_id number(3) not null,
    nombre varchar2(40) not null,
    constraint pk_cargo primary key (car_id)
);
comment on table cargo is 'Cargos del personal médico.';

create table especialidad (
    esp_id number(4) not null,
    nombre varchar2(40) not null,
    constraint pk_especialidad primary key (esp_id)
);
comment on table especialidad is 'Especialidades médicas.';

create table medico (
    med_run number(8) not null,
    dv_run varchar2(1) not null,
    pnombre varchar2(20) not null,
    snombre varchar2(20),
    apaterno varchar2(20) not null,
    amaterno varchar2(20),
    telefono number(9),
    sueldo_base number(8),
    fecha_contrato date,
    uni_id number(4),
    car_id number(3),
    constraint pk_medico primary key (med_run)
);
comment on table medico is 'Médicos que trabajan en la clínica.';

create table especialidad_medico (
    med_run number(8) not null,
    esp_id number(4) not null,
    fec_ini_espec date not null,
    constraint pk_especialidad_medico primary key (med_run, esp_id)
);
comment on table especialidad_medico is 'Especialidades asociadas a cada médico.';

create table paciente (
    pac_run number(8) not null,
    dv_run varchar2(1) not null,
    pnombre varchar2(20) not null,
    snombre varchar2(20),
    apaterno varchar2(20) not null,
    amaterno varchar2(20),
    fecha_nacimiento date not null,
    telefono number(9),
    sal_id number(3),
    constraint pk_paciente primary key (pac_run)
);
comment on table paciente is 'Pacientes registrados en la clínica.';

create table atencion (
    ate_id number(8) not null,
    fecha_atencion date not null,
    hr_atencion varchar2(5) not null,
    costo number(8) not null,
    med_run number(8) not null,
    esp_id number(4) not null,
    pac_run number(8) not null,
    constraint pk_atencion primary key (ate_id)
);
comment on table atencion is 'Atenciones médicas realizadas a pacientes.';

create table pago_atencion (
    ate_id number(8) not null,
    fecha_venc_pago date not null,
    fecha_pago date,
    monto_atencion number(8) not null,
    monto_a_cancelar number(8),
    obs_pago varchar2(100),
    constraint pk_pago_atencion primary key (ate_id)
);
comment on table pago_atencion is 'Pagos asociados a las atenciones.';

create table porc_descto_3ra_edad (
    anno_ini number(3) not null,
    anno_ter number(3) not null,
    porcentaje_descto number(3) not null,
    constraint pk_porc_descto_3ra_edad primary key (anno_ini)
);
comment on table porc_descto_3ra_edad is 'Porcentajes de descuento para la tercera edad.';

create table info_medico (
    anno_proceso number(4) not null,
    mes_proceso number(2) not null,
    numrun_medico varchar2(10) not null,
    nombre_completo varchar2(80) not null,
    sueldo_base number(8) not null,
    bonos number(8) not null,
    sueldo_final number(8) not null,
    constraint pk_info_medico primary key (anno_proceso, mes_proceso, numrun_medico)
);
comment on table info_medico is 'Resumen mensual de remuneraciones de médicos.';

select table_name from user_tables order by table_name;
