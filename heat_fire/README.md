# Proyecto dbt

## Qué hace

Transforma en MotherDuck los datos crudos de NOAA CDO y NASA EONET para cruzar los días de calor extremo con los incendios, por estado de EE. UU. y mes.

## Archivos

| Archivo o carpeta | Contenido |
|---|---|
| [dbt_project.yml](dbt_project.yml) | Nombre del proyecto, perfil y rutas |
| [packages.yml](packages.yml) | Paquetes de dbt: `dbt_expectations` |
| [profiles.yml](profiles.yml) | Conexión a MotherDuck |
| `models/` | Modelos en las capas `staging`, `intermediate` y `marts`. Pendiente |
| `analyses/`, `macros/`, `seeds/`, `snapshots/`, `tests/` | Pendiente |

## Configuración

El perfil `heat_fire` usa el adaptador DuckDB contra `md:heat_fire`, con schema `main` y zona horaria UTC. El token se lee de `MOTHERDUCK_TOKEN`, definido en el `.env` de la raíz. La base `heat_fire` tiene que existir en MotherDuck.

## Ejecución

Pendiente.
