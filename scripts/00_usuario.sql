-- Propósito: crear el usuario propio CLINICA para el proyecto.
-- Ejecutar una sola vez conectado como SYSTEM en la PDB XEPDB1.
-- Advertencia: si el usuario ya existe, se elimina junto con todos sus objetos.

set serveroutput on
set verify off
set define on

accept v_clave char prompt 'Contraseña para el usuario CLINICA: ' hide

declare
    v_existe number;
begin
    select count(*)
      into v_existe
      from dba_users
     where username = 'CLINICA';

    if v_existe > 0 then
        execute immediate 'drop user clinica cascade';
        dbms_output.put_line('El usuario CLINICA existente y sus objetos fueron eliminados.');
    end if;
end;
/

create user clinica identified by "&v_clave"
    default tablespace users
    temporary tablespace temp
    quota unlimited on users;

grant create session, create table, create view, create procedure,
      create trigger, create sequence to clinica;

undefine v_clave

select username, account_status, default_tablespace
  from dba_users
 where username = 'CLINICA';
