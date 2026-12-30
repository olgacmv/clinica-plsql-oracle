# Plan y resultados de pruebas

Este documento explica cómo se prueba el proyecto, qué cubre cada grupo de pruebas y cuáles fueron los resultados en Oracle.

## 1. Entorno

| Elemento | Valor |
|---|---|
| Base de datos | Oracle Database 21c Express Edition, PDB `XEPDB1` |
| Usuario | `CLINICA` (propio del proyecto, creado con `00_usuario.sql`; no se usa SYSTEM) |
| Herramienta | Oracle SQL Developer, codificación UTF-8 |
| Datos | Ficticios, cargados por `03_datos.sql` con fechas fijas |

Los scripts se abren en el editor y se ejecutan con **F5** (Run Script). Si se ejecutan con `@ruta`, SQL Developer puede leerlos con otra codificación y corromper las tildes.

## 2. Cómo ejecutar las pruebas

1. Instalar desde cero, en orden: `99_limpieza.sql` (si el esquema ya tiene objetos) y luego `01` → `06`.
2. Ejecutar `07_pruebas.sql`.
3. Revisar la última línea de la salida: debe decir `=== RESULTADO: 59 OK, 0 FALLA ===`.

Cada prueba muestra una línea con su identificador, el requisito que cubre y su descripción:

```
OK    P26 [RF-09] PA_Atenciones rechaza una especialidad que el médico no tiene (-20001)
```

Si una prueba falla, la línea muestra además el valor esperado y el obtenido:

```
FALLA P51 [RF-16] Atención 29: ... | esperado: 15000 | obtenido: 25000
```

## 3. Estrategia

- **Resultado esperado explícito.** Cada prueba compara un valor esperado con el obtenido. No hay que leer la salida y compararla a ojo.
- **Casos válidos y casos de error.** Cada procedimiento se prueba con datos correctos y con los datos que debe rechazar. En los errores se verifica el código exacto (−20001 a −20004, ORA-02290, ORA-02291).
- **Casos límite.** RUN o ID inexistentes, médico sin especialidad, especialidad sin médicos, dos especialidades con la misma fecha, paciente sin atenciones, médico sin fecha de contrato y los tres tramos de tercera edad.
- **Sin efectos permanentes.** Los cambios de datos se deshacen con `SAVEPOINT` / `ROLLBACK TO`. Los procedimientos que hacen `COMMIT` por dentro (`PA_Atenciones`, `PA_SueldoDoc` e `InsertarPagoAtencion`) no se pueden deshacer así, por lo que la prueba borra después lo que insertó. La última prueba (P59) confirma que el dataset quedó igual.
- **Independientes de la fecha.** Las pruebas de edad y antigüedad calculan el resultado esperado a partir de `SYSDATE`, o crean pacientes temporales con una edad exacta, para seguir siendo válidas con el paso del tiempo.
- **Aisladas entre sí.** Los objetos se llaman con SQL dinámico. Si falta uno o tiene un error, falla solo su prueba y no el script completo.

## 4. Cobertura

| Grupo | Pruebas | Qué verifica |
|---|---|---|
| BD: estructura y restricciones | P01–P09, P59 | 17 tablas, 16 objetos válidos, 0 inválidos, 10 FK; la FK compuesta y dos CHECK rechazan datos inválidos; conteos del dataset y estado final |
| RF-04 a RF-06: funciones | P10–P18 | Nombres de médico, paciente y especialidad (y NULL si no existen); cálculo de edad; búsqueda de un RUN en médicos y pacientes |
| RF-07 y RF-08: vistas | P19–P23 | Atenciones con su estado de pago (5 pendientes); médicos por especialidad, incluidas las que no tienen médicos |
| RF-09: `PA_Atenciones` | P24–P27 | Registro válido con la secuencia y rechazo con −20001 y −20002 |
| RF-10: `PA_SueldoDoc` | P28–P31 | Una fila por médico; bono de diciembre solo bajo $1.000.000; bono de antigüedad |
| RF-11 a RF-14: Evaluación 3 | P32–P40 | Última atención por médico, tabla de respaldo, última especialidad (incluido el empate de fechas) y conteos del reporte por año y mes |
| RF-15: `tr_deletePaciente` | P41–P43 | Al borrar un paciente se respaldan el paciente, sus atenciones y sus pagos; el ROLLBACK los devuelve |
| RF-16: descuentos y pago | P44–P55 | Descuento por sistema de salud y por tramo de edad; monto a cancelar en dos casos; rechazo con −20003 y −20004 |
| RF-17: `InicializaCont` | P56–P58 | Una fila de MEDICOCONT por médico; el trigger usa el año de contrato o el año actual |

**RF-01 a RF-03 (Evaluación 1)** no están en `07_pruebas.sql`, porque son bloques anónimos que piden el RUN por pantalla (`&run_medico`) y no se pueden llamar desde otro script. Se prueban al ejecutar `04_eval1_bloques.sql` con estos RUN:

| RUN | Caso | Resultado esperado |
|---|---|---|
| 90000001 | Sueldo bajo $1.000.000 | Bono $142.500, sueldo final $1.092.500 |
| 90000007 | Sueldo bajo $1.000.000 | Bono $114.000, sueldo final $874.000 |
| 90000002 | Sueldo sobre $1.000.000 | Sin bono |
| 1 | RUN inexistente | "El RUN no existe" |

El listado (RF-02) muestra 5 médicos con bono, y las estadísticas (RF-03) suman $675.000 en bonos.

## 5. Resultados

| Fecha | Ejecución | Resultado |
|---|---|---|
| 2026-12-30 | Instalación desde cero: `99` (dos veces) → `01` → `06` | Sin errores no controlados; 02 con C 9 / P 12 / R 10 / U 3 |
| 2026-12-30 | `07_pruebas.sql`, tres veces seguidas | 59 OK, 0 FALLA en las tres |
| 2026-12-30 | `04_eval1_bloques.sql` con RUN 90000001 | Bono $142.500; 5 médicos con bono; total $675.000 |

## 6. Limitaciones

- `07_pruebas.sql` usa los datos de `03_datos.sql`. Si se modifican esos datos, hay que actualizar los valores esperados.
- Cada vez que se ejecuta, P24 consume un número de `SEQ_ATENCION`. Es normal: la secuencia puede tener huecos, y `05_eval2_objetos.sql` la recrea en cada instalación.
- Las pruebas se ejecutan en una sola sesión. No prueban concurrencia (dos usuarios registrando atenciones al mismo tiempo), aunque esa es justamente la razón para usar una secuencia en lugar de `MAX + 1`.
