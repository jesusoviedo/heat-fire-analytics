# Calor extremo e incendios forestales
`heat-fire-analytics`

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

## Créditos

- Datos de clima: [NOAA NCEI](https://www.ncei.noaa.gov/).
- Datos de incendios: [NASA EONET](https://eonet.gsfc.nasa.gov/).
- Portada: ilustración original del repositorio ([docs/img/portada.svg](docs/img/portada.svg)).
