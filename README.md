# Calor extremo e incendios forestales
`heat-fire-analytics`

[![CI Python](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-python.yml/badge.svg?branch=develop)](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-python.yml) [![CI dbt](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-dbt.yml/badge.svg?branch=develop)](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-dbt.yml) [![CI Terraform](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-terraform.yml/badge.svg?branch=develop)](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-terraform.yml) [![CI lint](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-lint.yml/badge.svg?branch=develop)](https://github.com/jesusoviedo/heat-fire-analytics/actions/workflows/ci-lint.yml)

![Python >=3.14](https://img.shields.io/badge/Python-%3E%3D3.14-3776AB?style=flat&logo=python&logoColor=white) [![Licencia MIT](https://img.shields.io/badge/Licencia-MIT-green?style=flat)](LICENSE) ![Airbyte](https://img.shields.io/badge/Airbyte-615EFF?style=flat&logo=airbyte&logoColor=white) ![MotherDuck](https://img.shields.io/badge/MotherDuck-FFDE00?style=flat) ![dbt](https://img.shields.io/badge/dbt-FF694B?style=flat) ![Prefect](https://img.shields.io/badge/Prefect-070E10?style=flat&logo=prefect&logoColor=white) ![Metabase](https://img.shields.io/badge/Metabase-509EE3?style=flat&logo=metabase&logoColor=white) ![Google Cloud](https://img.shields.io/badge/Google%20Cloud-4285F4?style=flat&logo=googlecloud&logoColor=white) ![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=flat&logo=terraform&logoColor=white)

![Atardecer de calor extremo sobre cerros, con una línea de fuego y humo en el horizonte](docs/img/portada.svg)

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

![Arquitectura: Airbyte trae NOAA NCEI y NASA EONET a la capa raw de MotherDuck; dbt transforma los datos en staging, intermediate y marts y los prueba; Metabase lee los marts. Prefect dispara primero el sync y después dbt build. Airbyte, Prefect, dbt y Metabase se despliegan en GCP con Terraform.](docs/img/arquitectura.svg)

Airbyte copia los datos de las dos fuentes a MotherDuck sin transformarlos. dbt los limpia, los une por estado y mes y los prueba, siempre dentro de MotherDuck. Prefect dispara primero la carga y después la transformación, y Metabase muestra el resultado. Todo menos MotherDuck se va a desplegar en GCP con Terraform.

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
| `.claude/skills/` | Skills de Claude Code del proyecto |

Para aportar, leé [CONTRIBUTING.md](CONTRIBUTING.md).

En el proyecto se usan herramientas de IA; cuáles y para qué está en [docs/uso-de-ia.md](docs/uso-de-ia.md).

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
- [x] Elegir la API de NOAA
- [ ] Conectores de Airbyte
- [ ] Modelos y tests de dbt
- [ ] Flujo de Prefect
- [ ] Dashboard de Metabase
- [ ] Infraestructura en GCP
- [ ] GitHub Actions

## Cómo correrlo

Pendiente.

Para preparar GCP y desplegar Airbyte, seguir la [guía de despliegue](docs/despliegue-gcp.md).

## Autores

| Nombre | GitHub |
|---|---|
| Jesus Oviedo Riquelme | [@jesusoviedo](https://github.com/jesusoviedo) |
| Gabriela Velázquez | [@VSGA17](https://github.com/VSGA17) |
| Miguel Angel Vera | [@Miguev83](https://github.com/Miguev83) |
| Sofía Rivas Gaona | [@Hopiitas](https://github.com/Hopiitas) |

Falta Liz Torres.

## Licencia

El código se distribuye con la [licencia MIT](LICENSE).

## Créditos

- Datos de clima: [NOAA NCEI](https://www.ncei.noaa.gov/).
- Datos de incendios: [NASA EONET](https://eonet.gsfc.nasa.gov/).
- Portada: ilustración original del repositorio ([docs/img/portada.svg](docs/img/portada.svg)).
