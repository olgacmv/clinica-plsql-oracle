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

**Requisitos:** Oracle Database 21c Express Edition (probado en esta versión) y Oracle SQL Developer.

1. **Configurar SQL Developer en UTF-8.** En *Tools → Preferences → Environment → Encoding*, elegir `UTF-8`. Así se leen bien las tildes de los scripts.
2. **Crear el usuario del proyecto.** Conectarse como SYSTEM a la base `XEPDB1` (service name `XEPDB1`, no `XE`: en el contenedor raíz no se pueden crear usuarios locales). Abrir `scripts/00_usuario.sql` y ejecutarlo con **F5**. El script pide la contraseña del usuario `CLINICA`; la contraseña no queda guardada en ningún archivo.
3. **Crear una conexión** con el usuario `CLINICA`, el mismo host y puerto, y el service name `XEPDB1`.
4. **Ejecutar los scripts con esa conexión, en orden.** Cada uno se abre en el editor y se ejecuta con **F5**:

| Script | Qué hace |
|---|---|
| `01_tablas.sql` | Crea las 12 tablas del modelo |
| `02_restricciones.sql` | Agrega las FK, UNIQUE y CHECK |
| `03_datos.sql` | Carga los datos ficticios |
| `04_eval1_bloques.sql` | Evaluación 1. Pide un RUN: por ejemplo, `90000001` |
| `05_eval2_objetos.sql` | Evaluación 2: funciones, vistas, procedimientos y la secuencia |
| `06_eval3_objetos.sql` | Evaluación 3: vista, respaldo, triggers, descuentos y pago |
| `07_pruebas.sql` | Pruebas automáticas. Debe terminar con `59 OK, 0 FALLA` |

Para reinstalar desde cero, ejecutar `99_limpieza.sql` (deja vacío el esquema `CLINICA`) y repetir desde `01`. Todos los scripts se pueden ejecutar más de una vez.

> **Importante:** abrir cada script y ejecutarlo con F5, no con `@ruta`. Con `@`, SQL Developer puede leer el archivo con la codificación de Windows y corromper las tildes de los datos (por ejemplo, `Muñoz` queda como `MuÃ±oz`).

## Documentación técnica

| Documento | Contenido |
|---|---|
| [docs/modelo.md](docs/modelo.md) | Organización del modelo, reglas que protege la base de datos, decisiones de diseño y limitaciones |
| [docs/pruebas.md](docs/pruebas.md) | Entorno, estrategia, cobertura y resultados de las pruebas |
| [docs/trazabilidad.md](docs/trazabilidad.md) | Matriz requisito → objeto → script → prueba → issue |
| [docs/modelo_relacional.svg](docs/modelo_relacional.svg) | Diagrama relacional |

Estructura del repositorio:

```
clinica-plsql-oracle/
├── docs/       documentación y diagrama
└── scripts/    00 a 07 y 99, en orden de ejecución
```

Cada cambio posterior a la entrega se registró como un issue con criterios de aceptación, se cerró con un commit con `Closes #N` y se agrupó en una versión con su etiqueta y su release.

## Pruebas

`scripts/07_pruebas.sql` ejecuta 59 pruebas automáticas sobre la estructura, las restricciones y los requisitos RF-04 a RF-17. Cada prueba compara el resultado esperado con el obtenido y muestra OK o FALLA. Al final muestra el total. Las pruebas no dejan cambios en los datos.

Resultado en Oracle 21c XE: **59 OK, 0 FALLA**. RF-01 a RF-03 se prueban al ejecutar `scripts/04_eval1_bloques.sql` con los RUN indicados en el plan.

El plan, la cobertura por requisito y los resultados están en [docs/pruebas.md](docs/pruebas.md). La matriz que une cada requisito con su objeto, su script, sus pruebas y sus issues está en [docs/trazabilidad.md](docs/trazabilidad.md).

## Versiones

| Versión | Contenido |
|---|---|
| v1.0.0 — Entrega | El código de las tres evaluaciones tal como se entregó, con un modelo propio, datos ficticios y un usuario de Oracle propio |
| v1.1.0 — Correcciones | Scripts re-ejecutables, listado sin médicos duplicados, manejo de RUN inexistentes y de especialidades con la misma fecha, y carga de MEDICOCONT sin desactivar FK |
| v1.2.0 — Mejoras | Errores con RAISE_APPLICATION_ERROR, secuencia en lugar de MAX+1, limpieza de código, diagrama y análisis del modelo |
| v1.3.0 — Pruebas | Script de limpieza, 59 pruebas automáticas, plan de pruebas y matriz de trazabilidad |
| v1.4.0 — Publicación | README final y revisión antes de hacer público el repositorio |

El detalle de cada versión está en las [releases](https://github.com/olgacmv/clinica-plsql-oracle/releases) del repositorio.

## Autoría

Olga Méndez — trabajo individual.

## Uso de IA

- **El código de las evaluaciones (`04` a `06` en la v1.0.0) es de la autora.** Solo se hicieron los ajustes necesarios para ejecutarlo con el modelo propio: RUN de prueba ficticios, orden de creación por dependencias y conteos esperados.
- **Claude (Anthropic)** se usó para planificar los issues y sus criterios de aceptación, revisar el código, redactar la documentación y verificar los cambios. Armó `06_eval3_objetos.sql` a partir del documento de entrega de la autora y escribió `07_pruebas.sql`. Con autorización de la autora, ejecutó y verificó los scripts en Oracle SQL Developer en su computador.
- **GitHub Copilot**, en Visual Studio Code, escribió los scripts `00` a `03` y `99`, y los cambios de código de las versiones 1.1 y 1.2, a partir de instrucciones detalladas.
- **La autora** definió el alcance, revisó y aprobó cada cambio e hizo todos los commits, las etiquetas y las releases.

## Créditos

El modelo de datos se basa en el caso Clínica entregado en el curso Programación de Base de Datos del Instituto Profesional San Sebastián. El DDL de este repositorio fue reescrito y todos los datos son ficticios.

## Licencia

Proyecto de portafolio. Todos los derechos reservados.
