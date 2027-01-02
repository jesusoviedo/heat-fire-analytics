---
name: conector-airbyte
description: Revisa el YAML de un conector de Airbyte exportado del Connector Builder (tokens, paginación, límites y parámetros según la ficha de la fuente). Usala cuando se agregue o cambie un archivo en airbyte/connectors/.
argument-hint: "[archivo]"
---

# Revisar un conector de Airbyte

Pedido: $ARGUMENTS

Los conectores se guardan en `airbyte/connectors/` como `noaa_cdo.yaml` y `nasa_eonet.yaml`. Leer el YAML y la ficha de su fuente: [noaa_cdo.md](../../../docs/fuentes/noaa_cdo.md) o [nasa_eonet.md](../../../docs/fuentes/nasa_eonet.md). Si el YAML y la ficha no coinciden, manda la ficha.

## Qué revisar

**Secretos, siempre primero**

- Ningún token, key ni contraseña escrito en el archivo, tampoco en valores de prueba o en `default`.
- El token se toma de la configuración (`{{ config['...'] }}`) y su propiedad en `spec` tiene `airbyte_secret: true`.
- Correr `python3 .claude/skills/preparar-pr/scripts/revisar_archivos.py`, que busca los valores de `.env` en los archivos cambiados.
- Si hay un secreto, informar la línea y el campo, **sin repetir su valor**, y avisar que hay que rotarlo si ya se subió.

**NOAA CDO**

- Base `https://www.ncei.noaa.gov/cdo-web/api/v2`, endpoint `/data`, y el token en el header `token`.
- `datasetid=GSOM`, `datatypeid=DX90` y `locationid=FIPS:<código>` por estado.
- Rango de fechas: como máximo 10 años por pedido de datos mensuales.
- Paginación: `limit` hasta 1000. En las respuestas reales `offset` arranca en 1; comprobar que no se repitan ni se salteen filas.
- Límite de 5 pedidos por segundo y 10.000 por día.

**NASA EONET**

- Base `https://eonet.gsfc.nasa.gov/api/v3/`, endpoint `/events?category=wildfires`, no `/categories/wildfires`.
- `status=all`: sin él solo llegan los eventos abiertos.
- `start` y `end` en `YYYY-MM-DD`, pidiendo mes por mes.
- No usa key.

**En los dos**

- Airbyte guarda las respuestas sin transformarlas: señalar cualquier transformación que cambie o descarte datos.
- El YAML pasa `uvx yamllint@1.38.0 -d relaxed <archivo>`, como en el CI.

## Qué devolver

Los hallazgos por gravedad, con el archivo y la línea, y qué pasaría si no se corrige. Lo que no se puede saber sin probar el conector se dice aparte. No modificar el YAML sin preguntar.
