# Modelo de datos: análisis y conclusiones

Este documento complementa el diagrama [`modelo_relacional.svg`](modelo_relacional.svg). Explica cómo está organizado el modelo, qué reglas protege la propia base de datos y qué limitaciones tiene el diseño.

## 1. Cómo está organizado

El centro del modelo es **`atencion`**. Cada atención une a un paciente con un médico en una de sus especialidades, y puede tener un pago asociado.

| Área | Tablas | Rol |
|---|---|---|
| Médicos | `medico`, `especialidad`, `especialidad_medico`, `cargo`, `unidad` | Quién atiende, en qué especialidades, con qué cargo y en qué unidad |
| Pacientes | `paciente`, `salud`, `tipo_salud` | A quién se atiende y qué sistema de salud tiene |
| Operación | `atencion`, `pago_atencion` | Atenciones realizadas y su pago |
| Parámetros | `porc_descto_3ra_edad`, `salud.costo_pago` | Porcentajes de descuento que usan los procedimientos |
| Resultados | `info_medico` | Remuneraciones mensuales calculadas por `PA_SueldoDoc` |

## 2. Reglas que protege la base de datos

- **Solo se atiende en especialidades que el médico tiene.** `atencion` referencia a `especialidad_medico` con una FK compuesta (`med_run`, `esp_id`). Un INSERT con una especialidad que el médico no tiene falla con ORA-02291 aunque no haya PL/SQL de por medio.
- **Médicos y especialidades son una relación N:M.** `especialidad_medico` permite que un médico tenga varias especialidades (con su fecha de inicio) y que una especialidad tenga varios médicos.
- **Una atención tiene como máximo un pago.** La PK de `pago_atencion` es la misma `ate_id` de la atención (relación 1:1 opcional).
- **Valores válidos con CHECK:** dígito verificador (`0-9` o `K`), sueldo y costo de atención mayores que 0, monto a cancelar entre 0 y el monto de la atención, hora con formato `HH:MI` (00:00 a 23:59), porcentajes entre 0 y 100 y mes entre 1 y 12.
- **Nombres únicos** de especialidad, cargo y unidad (UNIQUE).

## 3. Decisiones de diseño y sus consecuencias

- **Referencia circular `unidad` ↔ `medico`.** Cada médico puede pertenecer a una unidad, y cada unidad tiene un médico jefe. Para poder cargar los datos, `jefe_unidad` es opcional: primero se insertan las unidades, luego los médicos, y al final se asigna el jefe con un UPDATE.
- **Descuentos parametrizados.** Los porcentajes por sistema de salud (`salud.costo_pago`) y por tramo de edad (`porc_descto_3ra_edad`) viven en tablas. Si cambian, se actualiza un dato y no el código.
- **`info_medico` es una foto del cálculo.** Guarda el RUN con su DV como texto y el nombre completo ya armado, y no tiene FK a `medico`. Es intencional: el informe de un mes no debe cambiar si después se modifica el médico.

## 4. Limitaciones y posibles mejoras

| Observación | Consecuencia | Mejora posible |
|---|---|---|
| Los bonos de `PA_SueldoDoc` (10 %, 5 %, 2 %) y del bloque de la Evaluación 1 (15 %, tope $1.000.000) están escritos en el código | Para cambiar un porcentaje hay que modificar y recompilar el procedimiento | Una tabla de parámetros de remuneraciones, igual que la de descuentos |
| `hr_atencion` es `VARCHAR2(5)` y no forma parte de `fecha_atencion` | Ordenar o comparar por fecha y hora requiere convertir el texto | Guardar fecha y hora en una sola columna `DATE` |
| `medicocont` (Evaluación 3) tiene las columnas `mes_01` a `mes_12` | Es un grupo repetido: no cumple estrictamente la 1FN, y sumar meses exige nombrar 12 columnas | Una fila por médico, año y mes: (`med_run`, `anio`, `mes`, `cantidad`) |
| `respaldo_atenciones` se crea con CREATE TABLE AS SELECT | Es una copia estática: no refleja los cambios posteriores | Volver a generarla cuando se necesite, o usar una vista si se requieren datos al día |
| Un médico que también es paciente tiene sus datos personales en dos tablas | Si cambia su teléfono, hay que actualizarlo en ambas | Una tabla `persona` común, referenciada por `medico` y `paciente` |
| `uni_id` y `car_id` son opcionales en `medico` | Puede existir un médico sin unidad o sin cargo | Hacerlas obligatorias si el negocio lo exige, después de resolver la carga inicial |

## 5. Lo que muestran los datos de prueba

Los datos de `03_datos.sql` son ficticios y se diseñaron para cubrir los casos que prueban los scripts:

- 10 médicos y 11 pacientes. Uno de los médicos también es paciente, para probar `FN_Existe`.
- Un médico sin especialidad y dos especialidades sin médicos, para probar las funciones y las vistas con casos vacíos.
- 30 atenciones entre 2024 y 2026 (8, 9 y 13 por año), para el reporte matricial por mes.
- 27 atenciones con registro de pago (2 de ellas todavía sin fecha de pago) y 3 sin registro, para probar la vista de pagos pendientes e `InsertarPagoAtencion`.
- Pacientes en los tres tramos de tercera edad y en los cinco sistemas de salud, para probar todos los descuentos.
