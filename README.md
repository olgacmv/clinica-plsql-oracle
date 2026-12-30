# Clínica — SQL y PL/SQL en Oracle

Portafolio con el caso de una clínica (médicos, pacientes, atenciones y pagos), desarrollado en las tres evaluaciones del ramo Programación de Base de Datos (IPSS, 2026). Incluye consultas SQL, bloques anónimos, funciones, procedimientos almacenados, vistas y triggers en PL/SQL, con plan de pruebas y trazabilidad.

## Modelo de datos

El modelo tiene 12 tablas. El diagrama se generó con Oracle SQL Developer Data Modeler por ingeniería inversa desde el usuario CLINICA, a partir de las tablas que crean `01_tablas.sql` y `02_restricciones.sql`.

![Modelo relacional](docs/modelo_relacional.svg)

| Grupo | Tablas |
|---|---|
| Médicos | `medico`, `especialidad`, `especialidad_medico`, `cargo`, `unidad` |
| Pacientes | `paciente`, `salud`, `tipo_salud` |
| Atenciones y pagos | `atencion`, `pago_atencion` |
| Parámetros y resultados | `porc_descto_3ra_edad`, `info_medico` |

Notas del modelo:
- `atencion` referencia a `especialidad_medico` con una FK compuesta (`med_run`, `esp_id`): solo se puede registrar una atención en una especialidad que el médico tiene.
- `unidad` y `medico` se referencian entre sí: cada médico puede pertenecer a una unidad y cada unidad tiene un médico jefe (`jefe_unidad`, opcional para poder cargar los datos).
- Las tablas auxiliares que crea `06_eval3_objetos.sql` (respaldo, tablas `_aux` y `medicocont`) no aparecen en el diagrama.

El análisis del modelo, sus decisiones de diseño y sus limitaciones están en [docs/modelo.md](docs/modelo.md).

## Cómo ejecutarlo

Pendiente (se completa en versiones siguientes).

## Documentación técnica

Pendiente (se completa en versiones siguientes).

## Pruebas

`scripts/07_pruebas.sql` ejecuta 59 pruebas automáticas sobre la estructura, las restricciones y los requisitos RF-04 a RF-17. Cada prueba compara el resultado esperado con el obtenido y muestra OK o FALLA. Al final muestra el total. Las pruebas no dejan cambios en los datos.

Resultado en Oracle 21c XE: **59 OK, 0 FALLA**. RF-01 a RF-03 se prueban al ejecutar `scripts/04_eval1_bloques.sql` con los RUN indicados en el plan.

El plan, la cobertura por requisito y los resultados están en [docs/pruebas.md](docs/pruebas.md). La matriz que une cada requisito con su objeto, su script, sus pruebas y sus issues está en [docs/trazabilidad.md](docs/trazabilidad.md).

## Versiones

Pendiente (se completa en versiones siguientes).

## Autoría

Olga Méndez — trabajo individual.

## Uso de IA

Se usó IA como apoyo para planificar, revisar el código y redactar documentación. El código se ejecutó y probó en Oracle SQL Developer.

## Créditos

El modelo de datos se basa en el caso Clínica entregado en el curso Programación de Base de Datos del Instituto Profesional San Sebastián. El DDL de este repositorio fue reescrito y todos los datos son ficticios.

## Licencia

Proyecto de portafolio. Todos los derechos reservados.
