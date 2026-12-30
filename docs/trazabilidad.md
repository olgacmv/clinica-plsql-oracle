# Matriz de trazabilidad

Une cada requisito con el objeto que lo implementa, el script donde está, las pruebas que lo verifican y los issues que lo modificaron. Sirve para responder tres preguntas: **¿dónde está implementado?**, **¿cómo sé que funciona?** y **¿qué cambió y por qué?**

Los requisitos están descritos con palabras propias. Los identificadores RF-01 a RF-17 son los que aparecen en los encabezados de los scripts.

## Matriz

| Requisito | Descripción | Objeto(s) | Script | Pruebas | Issues |
|---|---|---|---|---|---|
| BD | Modelo de 12 tablas con PK, FK, UNIQUE y CHECK, y datos ficticios | 12 tablas, 10 FK, 3 UK, 9 CK | `01`, `02`, `03` | P01–P09, P59 | #3, #4, #5, #20 |
| RF-01 | Bono de diciembre del 15 % para médicos con sueldo menor a $1.000.000, según el RUN ingresado | Bloque anónimo 1 | `04` | RUN 90000001, 90000007, 90000002 y 1 en `04` | #6, #17 |
| RF-02 | Listado de médicos con bono, con sus especialidades, ordenado por sueldo final | Consulta del bloque 2 (versiones A y B) | `04` | 5 filas en la versión A y 2 en la B, en `04` | #6, #11, #17 |
| RF-03 | Estadísticas de los médicos con bono, en total y por unidad | Consultas del bloque 3 | `04` | Total de bonos $675.000, en `04` | #6 |
| RF-04 | Nombre completo de un médico o paciente y nombre de una especialidad | `FN_Medico`, `FN_Paciente`, `FN_Especialidad` | `05` | P10–P14 | #7, #9, #12 |
| RF-05 | Edad en años a partir de una fecha | `FN_Edad` | `05` | P15 | #7, #9 |
| RF-06 | Saber si un RUN existe como médico o como paciente | `FN_Existe` | `05` | P16–P18 | #7, #9, #17 |
| RF-07 | Atenciones con paciente, médico, especialidad y estado del pago | `VW_ATENCIONES_PAGOS` | `05` | P19–P20 | #7, #9 |
| RF-08 | Cantidad de médicos por especialidad, incluidas las que no tienen médicos | `VW_MEDICOS_ESPECIALIDAD` | `05` | P21–P23 | #7, #9 |
| RF-09 | Registrar una atención validando la especialidad del médico y la existencia del paciente | `PA_Atenciones`, `SEQ_ATENCION` | `05` | P24–P27 | #7, #9, #15, #16 |
| RF-10 | Calcular las remuneraciones mensuales con bonos de diciembre, septiembre y antigüedad | `PA_SueldoDoc`, tabla `INFO_MEDICO` | `05` | P28–P31 | #7, #9, #17 |
| RF-11 | Última atención de cada médico | `VW_UltAtencion` | `06` | P32–P33 | #8, #9 |
| RF-12 | Respaldo de médicos con sus atenciones, especialidades y pacientes | Tabla `RESPALDO_ATENCIONES` | `06` | P34–P35 | #8, #10 |
| RF-13 | Especialidad más reciente de un médico | `FN_UltEspecialidad` | `06` | P36–P38 | #8, #9, #13 |
| RF-14 | Reporte de atenciones por año y mes | Consulta matricial | `06` | P39–P40 | #8 |
| RF-15 | Respaldar al paciente, sus atenciones y sus pagos antes de borrarlo | `tr_deletePaciente`, tablas `_AUX` | `06` | P41–P43 | #8, #9, #10 |
| RF-16 | Descuentos por sistema de salud y tercera edad, y registro del pago con descuento | `FN_DesctoSalud`, `FN_DesctoEdad`, `InsertarPagoAtencion` | `06` | P44–P55 | #8, #9, #15 |
| RF-17 | Inicializar el contador mensual de cada médico nuevo | Tabla `MEDICOCONT`, `InicializaCont` | `06` | P56–P58 | #8, #9, #10, #14 |

Las pruebas P01–P59 están en `scripts/07_pruebas.sql`. El plan y los resultados están en [pruebas.md](pruebas.md).

## Resumen

- **17 de 17 requisitos tienen al menos una prueba.** RF-04 a RF-17 y la estructura (BD) se prueban automáticamente en `07_pruebas.sql`. RF-01 a RF-03 se prueban en `04`, porque piden el RUN por pantalla.
- **Los 16 objetos PL/SQL y vistas** están cubiertos por al menos una prueba.
- **Todos los cambios después de la v1.0** tienen un issue con criterios de aceptación y un commit con `Closes #N`. Por eso, desde cada requisito se llega a la razón de cada cambio.

## Issues citados

| Issue | Versión | Cambio |
|---|---|---|
| #3, #4, #5 | v1.0.0 | Tablas, restricciones y datos ficticios propios |
| #6, #7, #8 | v1.0.0 | Código entregado en las Evaluaciones 1, 2 y 3 |
| #9 | v1.1.0 | Quitar los DROP previos a CREATE OR REPLACE |
| #10 | v1.1.0 | Hacer re-ejecutables las tablas de la Evaluación 3 |
| #11 | v1.1.0 | Una fila por médico en el listado de bonos (LISTAGG) |
| #12 | v1.1.0 | RUN e ID inexistentes en las funciones de nombre |
| #13 | v1.1.0 | Especialidades con la misma fecha en FN_UltEspecialidad |
| #14 | v1.1.0 | Cargar MEDICOCONT sin desactivar FK ni borrar médicos |
| #15 | v1.2.0 | Errores con RAISE_APPLICATION_ERROR |
| #16 | v1.2.0 | Secuencia para `ate_id` en lugar de MAX+1 |
| #17 | v1.2.0 | Limpieza de código |
| #20 | v1.3.0 | Script de limpieza `99_limpieza.sql` |
