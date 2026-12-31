# heat-fire-analytics

Pipeline de datos que cruza los días de calor extremo con los incendios en EE. UU., por estado y mes. Es el proyecto final del curso Introducción a la Integración de Datos de la Maestría en Inteligencia Artificial y Análisis de Datos.

> **En construcción.** La entrega es el 10/01/2027. Hoy están la estructura del repositorio y la documentación de las fuentes; el pipeline todavía no funciona.

## La pregunta

**¿Los años y meses con más días de calor extremo traen más incendios?**

Se considera día de calor extremo el que alcanza una máxima de 32,2 °C (90 °F) o más. Para responder hacen falta dos fuentes, una de clima y otra de incendios, unidas por estado y mes.

## Fuentes

| Fuente | Qué aporta | Ficha |
|---|---|---|
| NOAA NCEI | Días de calor extremo por mes, medidos en estaciones meteorológicas | [NOAA](docs/fuentes/noaa_cdo.md) |
| NASA EONET | Incendios, con fecha y ubicación, desde junio de 2015 | [NASA EONET](docs/fuentes/nasa_eonet.md) |

La cantidad de incendios que registra EONET depende de las fuentes que cargaba en cada época, y eso limita la comparación entre años. El detalle está en [su ficha](docs/fuentes/nasa_eonet.md#límites-paginación-y-particularidades).

## Arquitectura

Es el diseño previsto:

```mermaid
flowchart LR
    noaa["NOAA NCEI<br/>clima"]
    eonet["NASA EONET<br/>incendios"]
    airbyte["Airbyte<br/>extracción y carga"]
    motherduck[("MotherDuck<br/>almacenamiento")]
    dbt["dbt<br/>transformación y tests"]
    metabase["Metabase<br/>dashboard"]
    prefect["Prefect<br/>orquestación"]

    noaa --> airbyte
    eonet --> airbyte
    airbyte --> motherduck
    motherduck <--> dbt
    motherduck --> metabase
    prefect -. "1. sincroniza" .-> airbyte
    prefect -. "2. transforma" .-> dbt

    classDef fuente fill:#ffcf87,stroke:#b8863f,color:#10204a
    classDef servicio fill:#1d2d63,stroke:#8fa3da,color:#ffffff
    classDef orquestador fill:#7a1f2b,stroke:#e08a94,color:#ffffff
    class noaa,eonet fuente
    class airbyte,motherduck,dbt,metabase servicio
    class prefect orquestador
```

Airbyte copia los datos de las dos fuentes a MotherDuck sin transformarlos. dbt los limpia, los une por estado y mes y los prueba, siempre dentro de MotherDuck. Prefect dispara primero la carga y después la transformación, y Metabase muestra el resultado.

## Estructura

| Carpeta | Contenido |
|---|---|
| [airbyte/](airbyte/README.md) | Conectores de las dos fuentes |
| [heat_fire/](heat_fire/README.md) | Proyecto dbt |
| [orchestration/](orchestration/README.md) | Flujo de Prefect |
| [metabase/](metabase/README.md) | Dashboard y sus consultas |
| [terraform/](terraform/README.md) | Infraestructura en GCP, todo menos MotherDuck |
| [docs/](docs/README.md) | Documentación, con las fichas de las fuentes |
| `tests/` | Tests de Python |
| `.github/workflows/` | Automatizaciones de GitHub Actions |

## Stack

| Tarea | Herramienta |
|---|---|
| Extracción y carga | Airbyte, con conectores propios de Connector Builder |
| Almacenamiento | MotherDuck |
| Transformación y tests de datos | dbt v2 |
| Orquestación | Prefect |
| Visualización | Metabase |
| Lenguaje y dependencias | Python 3.14 y uv |
| Tests de Python | pytest |
| Infraestructura | Terraform, en GCP |
| Integración continua | GitHub Actions |
| Comandos | Makefile |

## Estado

- [x] Estructura del repositorio
- [x] Primera versión de las fichas de las fuentes
- [ ] Elegir la API de NOAA
- [ ] Conectores de Airbyte
- [ ] Modelos y tests de dbt
- [ ] Flujo de Prefect
- [ ] Dashboard de Metabase
- [ ] Infraestructura en GCP
- [ ] GitHub Actions

## Cómo correrlo

Pendiente.

## Licencia

El código se distribuye con la [licencia MIT](LICENSE).

## Créditos de los datos

- Clima: [NOAA NCEI](https://www.ncei.noaa.gov/).
- Incendios: [NASA EONET](https://eonet.gsfc.nasa.gov/).
