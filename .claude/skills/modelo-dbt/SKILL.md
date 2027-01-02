---
name: modelo-dbt
description: Crea o modifica un modelo o un test de dbt en heat_fire (staging, intermediate o marts) con el estilo SQL, los tests y la documentación del proyecto. Usala cuando se pida un modelo, una transformación o un test de dbt en este repositorio.
argument-hint: "[qué modelo]"
---

# Modelo de dbt

Pedido: $ARGUMENTS

El proyecto usa dbt v2 (paquete `dbt`), nunca dbt Core 1.x.

## Antes de escribir

1. Leer las fichas [noaa_cdo.md](../../../docs/fuentes/noaa_cdo.md) y [nasa_eonet.md](../../../docs/fuentes/nasa_eonet.md), y los modelos que ya existan.
2. No inventar columnas ni reglas. Si el modelo depende de algo que una ficha marca como «Pendiente de confirmar», preguntar. Por ejemplo: los nombres de las columnas de staging, qué fecha define el mes de un incendio, cómo se resumen las estaciones de cada estado, si se excluyen las quemas prescritas o qué mapa de estados se usa.
3. En staging, confirmar los nombres reales de las tablas y columnas que cargó Airbyte.

## Capas

| Capa | Carpeta | Nombre |
|---|---|---|
| Staging | `heat_fire/models/staging/` | `stg_<fuente>__<entidad>`, con fuente `noaa_cdo` o `nasa_eonet` |
| Intermedia | `heat_fire/models/intermediate/` | `int_<qué hace>` |
| Marts | `heat_fire/models/marts/` | `dim_<entidad>` o `fct_<hecho>` |
| Tests singulares | `heat_fire/tests/` | `assert_<qué comprueba>` |

La pregunta del proyecto se responde por estado de EE. UU. y mes: ese es el grano del cruce.

## Estilo SQL

- Todo en minúsculas: palabras clave, funciones, tablas, columnas y alias (snake_case).
- Indentación de 4 espacios, comas al final de la línea y `as` explícito en los alias.
- Las tablas se leen con `{{ ref() }}`; `{{ source() }}` solo en staging o en tests sobre `raw`. Nunca con el nombre escrito a mano.
- CTE con nombres que digan qué hacen, con una línea en blanco después de abrir el paréntesis y otra antes de cerrarlo.
- Las decisiones importantes (grano, deduplicación, reglas de negocio) van en un bloque de comentarios `--` al principio.
- Los comentarios van en su propia línea, y solo si aclaran algo que el código no dice.
- La lógica que se repite en varios modelos va en una macro.

```sql
-- Grano: una fila por ...
-- Decisiones: ...

with origen as (

    select * from {{ source('raw', '<tabla>') }}

),

renombrado as (

    select
        <columna_original> as <columna>
    from origen

)

select * from renombrado
```

## Tests y documentación

Cada modelo lleva descripción y tests en un YAML de su carpeta, `_<carpeta>__models.yml`; las fuentes se declaran en `_<carpeta>__sources.yml`. Como mínimo, `not_null` en las claves y un test que compruebe el grano. Para rangos y valores esperados está `dbt_expectations`.

```yaml
models:
  - name: stg_<fuente>__<entidad>
    description: Una fila por ...
    columns:
      - name: <entidad>_id
        description: Id de ...
        data_tests:
          - unique
          - not_null
      - name: <columna>
        data_tests:
          - dbt_expectations.expect_column_values_to_be_between:
              arguments:
                min_value: 0
                max_value: 31
```

## Al terminar

1. Desde `heat_fire/`, correr `uv run dbt deps` (si falta `dbt_packages/`) y `uv run dbt parse`.
2. `dbt build` solo si se pide: crea tablas en MotherDuck (`md:heat_fire`). Necesita el token: `set -a; source ../.env; set +a`.
3. Actualizar [heat_fire/README.md](../../../heat_fire/README.md) si cambió lo que describe.
